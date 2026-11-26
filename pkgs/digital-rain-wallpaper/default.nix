{
  lib,
  runCommand,
  python3,
  ffmpeg,

  # base16 palette used to tint the scene (defaults to tokyo-night-moon).
  # not named `palette`: callPackage would fill that from nixpkgs
  base16Palette ? {
    base00 = "#222436";
    base01 = "#1e2030";
    base02 = "#2d3f76";
    base03 = "#3b4261";
    base04 = "#636da6";
    base05 = "#828bb8";
    base06 = "#aeb4d1";
    base07 = "#c8d3f5";
    base08 = "#ff757f";
    base09 = "#ffc777";
    base0A = "#ffdf77";
    base0B = "#c3e88d";
    base0C = "#86e1fc";
    base0D = "#82aaff";
    base0E = "#fca7ea";
    base0F = "#c53b53";
  },
  width ? 1920,
  height ? 1080,
  # GHOST_MUTATE in render.py must divide `frames`
  frames ? 360,
  fps ? 24,
  # pixel art: each art pixel becomes a pixelScale x pixelScale block
  pixelScale ? 3,
  colors ? 64,
}:

let
  python = python3.withPackages (ps: with ps; [
    pillow
    numpy
  ]);
in
runCommand "digital-rain-wallpaper.gif"
  {
    nativeBuildInputs = [
      python
      ffmpeg
    ];
    meta = {
      description = "Seamlessly looping pixel art digital rain, tinted by a base16 palette";
      license = lib.licenses.mit;
    };
  }
  ''
    mkdir -p $out frames
    python3 ${./render.py} \
      --width ${toString width} \
      --height ${toString height} \
      --frames ${toString frames} \
      --pixel-scale ${toString pixelScale} \
      --colors ${toString colors} \
      --out frames \
      --palette ${lib.escapeShellArg (builtins.toJSON base16Palette)}

    # two pass GIF: the frames already share one flat palette, so collect it
    # across the whole loop and map with no dithering at all -- dithering would
    # break the flat pixel blocks apart
    ffmpeg -v error -framerate ${toString fps} -i frames/frame%04d.png \
      -vf "palettegen=max_colors=${toString colors}:stats_mode=full" gifpalette.png
    ffmpeg -v error -framerate ${toString fps} -i frames/frame%04d.png -i gifpalette.png \
      -lavfi "paletteuse=dither=none:diff_mode=rectangle" \
      -loop 0 $out/rain.gif
  ''
