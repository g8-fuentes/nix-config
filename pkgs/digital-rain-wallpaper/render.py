#!/usr/bin/env python3
"""Render a seamlessly looping digital rain animation as PNG frames (ffmpeg
turns them into the GIF).

The scene is drawn as pixel art: every frame is composed on a grid of
--width/--pixel-scale by --height/--pixel-scale, flattened to a single
--colors palette shared by the whole loop, then blown up with nearest
neighbour so each art pixel becomes a hard square block.

The loop has no seam because every drop repeats with period exactly --frames:
a drop's local time is (frame - phase) % N, and make_drops refuses any
speed/tail pair that would still be on screen when the period comes back
around, so no drop is ever cut mid fall.  That rule is what buys the glyphs
their freedom: what a cell shows is a pure function of its drop's local time,
so a lit cell may mutate as fast as it likes and still line up at the wrap.
The dim background glyphs are the only thing that outlives a period, so they
mutate on a tick that divides --frames instead.

Glyphs are generated, not loaded: a small stroke grammar (top bar, spine,
cross bars, a leg, a foot) draws a 5x7 bitmap alphabet that reads as half
width katakana without pulling a CJK font into the closure -- and, being
bitmaps, it lands on whole art pixels by construction instead of being a
smooth render with a pixelate filter laid over it.
"""

import argparse
import json
import os

import numpy as np
from PIL import Image

# ---------------------------------------------------------------- scene setup

CELL_W, CELL_H = 6, 9  # glyph cell on the art grid
INK_W, INK_H = 5, 7  # ink box inside the cell
INK_X, INK_Y = 0, 1  # where the ink box sits (leaves a gap right and below)

ALPHABET = 56  # distinct glyphs generated
VARIANTS = 29  # glyph choices a single cell cycles through while mutating
MUTATE = 5  # frames a lit cell keeps one glyph
GHOST_MUTATE = 30  # ditto for the background glyphs; must divide --frames
GHOST_DENSITY = 0.09  # share of cells holding a dim always-there glyph
BLOOM = 0.55  # weight of the blurred copy added back as glow
BLOOM_RADIUS = 2  # in art pixels

# green like the film, with a few columns pulled to the colder end of the
# palette so the wallpaper sits with the rest of the desktop
HUE_KEYS = ("base0B", "base0C", "base0D", "base0A")
HUE_WEIGHTS = (0.78, 0.11, 0.07, 0.04)
TRAIL_FADE = 0.22  # share of the ramp the tail spends fading out to nothing


def hex2rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def deepen(c, pull=0.80, level=0.42):
    """Dark and saturated: the colour a trail ends on.

    Scaling a colour straight down to black drains the hue out of it and a dim
    trail ends up grey; dropping the shared floor first keeps the hue, which is
    what makes the faint end of a trail still read as green.
    """
    floor = min(c) * pull
    lift = [max(0.0, ch - floor) for ch in c]
    return tuple(l / (max(lift) or 1.0) * max(c) * level for l in lift)


# ------------------------------------------------------------------- alphabet


def _diag(g, x0, y0, x1, y1):
    n = max(abs(x1 - x0), abs(y1 - y0))
    for i in range(n + 1):
        t = i / n
        g[round(y0 + (y1 - y0) * t), round(x0 + (x1 - x0) * t)] = True


def make_alphabet(rng, count):
    """A stroke grammar that lands somewhere near half width katakana."""
    out, seen = [], set()
    while len(out) < count:
        g = np.zeros((INK_H, INK_W), bool)
        if rng.random() < 0.60:  # a bar across the top, the commonest feature
            g[int(rng.integers(0, 2)), :] = True
        spine = str(rng.choice(("center", "center", "left", "right", "double", "none")))
        if spine == "center":
            g[int(rng.integers(0, 3)) :, 2] = True
        elif spine == "left":
            g[int(rng.integers(0, 3)) : INK_H - int(rng.integers(0, 2)), 1] = True
        elif spine == "right":
            g[int(rng.integers(0, 3)) : INK_H - int(rng.integers(0, 2)), 3] = True
        elif spine == "double":
            g[2:, 1] = True
            g[2:, 3] = True
        for _ in range(int(rng.integers(0, 3))):  # cross bars
            y = int(rng.integers(2, INK_H - 1))
            span = str(rng.choice(("full", "left", "right")))
            if span == "full":
                g[y, :] = True
            elif span == "left":
                g[y, :3] = True
            else:
                g[y, 2:] = True
        if rng.random() < 0.35:  # a leg dropping off the middle
            _diag(g, 2, 2, 0 if rng.random() < 0.5 else INK_W - 1, INK_H - 1)
        if rng.random() < 0.28:  # foot
            g[INK_H - 1, int(rng.integers(0, 2)) : INK_W - int(rng.integers(0, 2))] = True
        if rng.random() < 0.22:  # stray tick
            g[int(rng.integers(0, INK_H)), int(rng.integers(0, INK_W))] = True

        if not 8 <= int(g.sum()) <= 19:
            continue  # too sparse to read, or a solid blob
        key = g.tobytes()
        if key in seen:
            continue
        seen.add(key)
        out.append(g)
    return np.stack(out)


def glyph_atlas(rng, count):
    """The alphabet, each glyph padded out to a full cell."""
    atlas = np.zeros((count, CELL_H, CELL_W), np.float32)
    atlas[:, INK_Y : INK_Y + INK_H, INK_X : INK_X + INK_W] = make_alphabet(rng, count)
    return atlas


# ---------------------------------------------------------------------- drops


def tail_profile(tail):
    """Brightness and whiteness along a drop, head first."""
    k = np.arange(tail + 1, dtype=np.float32)
    inten = np.where(k < 1, 1.0, 0.72 * (1.0 - k / (tail + 1.0)) ** 1.5)
    white = np.clip(1.0 - k / 2.5, 0.0, 1.0) ** 1.2 * 0.85
    return inten.astype(np.float32), white.astype(np.float32)


def make_drops(cols, rows, N, rng):
    """Drops as (column, phase, frames per row, tail, hue, glyph seed).

    A drop crosses `rows + tail` rows; at `step` frames per row that has to fit
    in the N frames of the loop with room to spare, otherwise the period would
    restart while the drop was still on screen and it would blink out midway.
    """
    steps = [s for s in (1, 2, 2, 3, 3, 3, 4, 4, 5, 6) if N // s - 1 - rows >= 5]
    assert steps, f"{N} frames is too short for {rows} rows; raise --frames"
    drops = []
    for col in range(cols):
        for _ in range(int(rng.integers(1, 4))):  # 1-3 passes per column per loop
            step = int(rng.choice(steps))
            tail = int(min(int(rng.integers(5, 19)), N // step - 1 - rows))
            drops.append(
                (
                    col,
                    int(rng.integers(0, N)),
                    step,
                    tail,
                    int(rng.choice(len(HUE_KEYS), p=HUE_WEIGHTS)),
                    int(rng.integers(0, VARIANTS)),
                )
            )
    return drops


# ------------------------------------------------------------------- backdrop


def make_backdrop(W, H, P, steps=7):
    """Near black with a soft centre glow, posterised into flat bands.

    Banding is the point: a smooth gradient would eat the palette that the
    glyph ramp needs, and flat bands are what the rest of the scene looks like.
    """
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    gx = (xx / (W - 1) - 0.5) * 1.1
    gy = yy / (H - 1) - 0.5
    glow = np.exp(-(gx * gx + gy * gy) / 0.22)
    f = np.round(np.clip(0.10 + 0.50 * glow, 0, 1) * (steps - 1)) / (steps - 1)

    dark = np.array(mix(hex2rgb(P["base00"]), (0, 0, 0), 0.88), np.float32)
    lit = np.array(mix(hex2rgb(P["base00"]), hex2rgb(P["base02"]), 0.35), np.float32) * 0.45
    return dark + (lit - dark) * f[..., None]


def box_blur(a, r):
    """Separable box blur over the first two axes, via summed area."""
    out = a
    for axis in (0, 1):
        n = out.shape[axis]
        c = np.cumsum(out, axis=axis, dtype=np.float32)
        c = np.concatenate((np.zeros_like(np.take(c, [0], axis=axis)), c), axis=axis)
        hi = np.minimum(np.arange(n) + r + 1, n)
        lo = np.maximum(np.arange(n) - r, 0)
        shape = [1] * out.ndim
        shape[axis] = n
        width = (hi - lo).astype(np.float32).reshape(shape)
        out = (np.take(c, hi, axis=axis) - np.take(c, lo, axis=axis)) / width
    return out


# ------------------------------------------------------------------ pixel pass


def ramp_swatch(hue_rgb, deep_rgb, steps=24):
    """Every colour a glyph can take, as a flat list.

    The rain covers a small share of a mostly dark frame, so median cut over
    the frames alone would spend the budget on the backdrop and leave the trail
    in three or four steps; feeding it the ramp outright fixes the shading.
    """
    cols = []
    for bright, deep in zip(hue_rgb, deep_rgb):
        for t in np.linspace(0.0, 1.0, steps):  # the trail
            c = deep + (bright - deep) * t
            cols.append(c * min(1.0, t / TRAIL_FADE))
        for w in np.linspace(0.0, 0.85, 8):  # the head burning out
            cols.append(bright + (255.0 - bright) * w)
    return np.array(cols, np.float32)


def learn_palette(samples, swatch, colors):
    """One palette shared by the whole loop, or the flat areas would shimmer."""
    px = [np.asarray(s, np.uint8).reshape(-1, 3) for s in samples]
    total = sum(len(p) for p in px)
    sw = np.clip(swatch, 0, 255).astype(np.uint8)
    px.append(np.repeat(sw, max(1, total // (2 * len(sw))), axis=0))
    a = np.concatenate(px)
    a = a[: len(a) // 64 * 64].reshape(-1, 64, 3)
    return Image.fromarray(a, "RGB").quantize(
        colors=colors, method=Image.MEDIANCUT, kmeans=1
    )


# ----------------------------------------------------------------------- main


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--width", type=int, default=1920)
    ap.add_argument("--height", type=int, default=1080)
    ap.add_argument("--frames", type=int, default=360)
    ap.add_argument("--pixel-scale", type=int, default=3, help="output px per art px")
    ap.add_argument("--colors", type=int, default=64, help="palette size")
    ap.add_argument("--palette", required=True, help="JSON base16 palette")
    ap.add_argument("--out", required=True, help="directory for the PNG frames")
    args = ap.parse_args()

    P = json.loads(args.palette)
    N = args.frames
    S = max(1, args.pixel_scale)
    assert N % GHOST_MUTATE == 0, f"GHOST_MUTATE {GHOST_MUTATE} must divide {N}"

    # the scene is drawn on a small grid and blown up with nearest neighbour,
    # so every glyph lands on whole pixels -- that is where the pixel art comes
    # from, rather than from a filter laid over a smooth render
    W, H = args.width // S, args.height // S
    out_size = (W * S, H * S)
    cols, rows = -(-W // CELL_W), -(-H // CELL_H)  # cover the frame, crop later

    rng = np.random.default_rng(0x4D41545258)
    atlas = glyph_atlas(rng, ALPHABET)
    hue_rgb = np.array([hex2rgb(P[k]) for k in HUE_KEYS], np.float32)
    deep_rgb = np.array([deepen(hex2rgb(P[k])) for k in HUE_KEYS], np.float32)
    backdrop = make_backdrop(W, H, P)
    drops = make_drops(cols, rows, N, rng)
    profile = {tail: tail_profile(tail) for _, _, _, tail, _, _ in drops}

    # which glyph a cell shows is a lookup, not a hash: GT holds VARIANTS
    # choices per cell, and a cell walks along them as it mutates
    GT = rng.integers(0, ALPHABET, (rows, cols, VARIANTS))
    phase = rng.integers(0, MUTATE, (rows, cols))  # so cells mutate out of step

    ghost_lit = rng.random((rows, cols)) < GHOST_DENSITY
    ghost_inten = np.where(
        ghost_lit, rng.uniform(0.08, 0.17, (rows, cols)), 0.0
    ).astype(np.float32)
    ghost_hue = rng.choice(len(HUE_KEYS), (rows, cols), p=HUE_WEIGHTS)
    ghost_var = rng.integers(0, VARIANTS, (rows, cols))
    ghost_beat = rng.integers(0, GHOST_MUTATE, (rows, cols))

    os.makedirs(args.out, exist_ok=True)

    def cells(i):
        """Per cell intensity, glyph, hue and how white it burns."""
        inten = ghost_inten.copy()
        hue = ghost_hue.copy()
        white = np.zeros((rows, cols), np.float32)
        # each ghost turns over on its own beat; all of them at once reads as
        # the whole backdrop blinking.  Offsetting i keeps the period:
        # GHOST_MUTATE divides N, so i and i + N land on the same tick
        tick = ((i + ghost_beat) // GHOST_MUTATE) % (N // GHOST_MUTATE)
        glyph = np.take_along_axis(
            GT, ((ghost_var + tick) % VARIANTS)[:, :, None], axis=2
        )[:, :, 0]

        for col, ph, step, tail, hu, seed in drops:
            p = (i - ph) % N
            head = p // step
            if head - tail >= rows:
                continue  # already past the bottom edge
            inten_k, white_k = profile[tail]
            r = head - np.arange(tail + 1)
            on = (r >= 0) & (r < rows)
            if not on.any():
                continue
            r = r[on]
            # drops can overlap in a column; the brighter one wins the cell
            keep = inten_k[on] > inten[r, col]
            if not keep.any():
                continue
            r = r[keep]
            inten[r, col] = inten_k[on][keep]
            white[r, col] = white_k[on][keep]
            hue[r, col] = hu
            glyph[r, col] = GT[r, col, (seed + (p + phase[r, col]) // MUTATE) % VARIANTS]
        return inten, glyph, hue, white

    def render(i):
        inten, glyph, hue, white = cells(i)
        # deep saturated tail -> palette hue -> white hot head, then the last
        # stretch of the ramp fades out so a trail ends instead of stopping
        t = inten[..., None]
        value = deep_rgb[hue] + (hue_rgb[hue] - deep_rgb[hue]) * t
        value = value + (255.0 - value) * white[..., None]
        value = value * np.clip(t / TRAIL_FADE, 0.0, 1.0)

        # (rows, cols, CELL_H, CELL_W) of ink, each cell scaled by its colour,
        # then interleaved back into one image
        light = atlas[glyph][..., None] * value[:, :, None, None, :]
        light = light.transpose(0, 2, 1, 3, 4).reshape(rows * CELL_H, cols * CELL_W, 3)
        light = light[:H, :W]

        img = backdrop + light + BLOOM * box_blur(light, BLOOM_RADIUS)
        return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB")

    step = max(1, N // 8)  # sample across the loop, favouring no drop position
    pal = learn_palette(
        [render(i) for i in range(0, N, step)],
        ramp_swatch(hue_rgb, deep_rgb),
        args.colors,
    )
    print(
        f"palette: {args.colors} colors, grid {W}x{H} "
        f"({cols}x{rows} cells) -> {out_size[0]}x{out_size[1]}, {len(drops)} drops"
    )

    for i in range(N):
        flat = render(i).quantize(palette=pal, dither=Image.Dither.NONE)
        flat.convert("RGB").resize(out_size, Image.NEAREST).save(
            os.path.join(args.out, f"frame{i:04d}.png"), compress_level=1
        )
        if i % 30 == 0:
            print(f"frame {i}/{N}", flush=True)


if __name__ == "__main__":
    main()
