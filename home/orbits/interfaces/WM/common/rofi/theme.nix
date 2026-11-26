{ config, lib, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
  c = config.lib.stylix.colors;

  accent = mkLiteral "#${c.base0D}";
  bg = mkLiteral "#${c.base00}";
  surface = mkLiteral "#${c.base01}";
  surfaceAlt = mkLiteral "#${c.base02}";
  fg = mkLiteral "#${c.base05}";
  muted = mkLiteral "#${c.base04}";
  transparent = mkLiteral "transparent";
in
{
  "*" = {
    border-radius = mkLiteral "0px";
  };

  "configuration" = {
    modi = "drun,run,window";
    show-icons = true;
    # o icone vem do element-icon, o texto fica só com o nome
    drun-display-format = "{name}";
    drun-match-fields = "name,generic,exec,categories,keywords";
    location = 0;
    disable-history = false;
    hide-scrollbar = true;
    display-drun = "  Apps";
    display-run = "  Run";
    display-window = "  Windows";
    sidebar-mode = true;
  };

  "window" = {
    width = mkLiteral "1100px";
    border = mkLiteral "2px";
    border-radius = mkLiteral "18px";
    border-color = accent;
  };

  "mainbox" = {
    children = map mkLiteral [
      "inputbar"
      "message"
      "listview"
      "mode-switcher"
    ];
    padding = mkLiteral "24px";
    spacing = mkLiteral "20px";
    background-color = transparent;
  };

  # ---- busca -------------------------------------------------------------
  "inputbar" = {
    children = map mkLiteral [
      "prompt"
      "entry"
    ];
    padding = mkLiteral "14px 18px";
    spacing = mkLiteral "14px";
    border-radius = mkLiteral "14px";
    background-color = surface;
  };

  "prompt" = {
    enabled = true;
    padding = mkLiteral "0px";
    margin = mkLiteral "0px";
    text-color = lib.mkForce accent;
    vertical-align = mkLiteral "0.5";
  };

  "entry" = {
    padding = mkLiteral "0px";
    margin = mkLiteral "0px";
    text-color = lib.mkForce fg;
    vertical-align = mkLiteral "0.5";
    placeholder = "Buscar...";
    placeholder-color = muted;
    background-color = transparent;
  };

  "textbox-prompt-colon" = {
    expand = false;
    str = "";
  };

  # ---- grid de icones ----------------------------------------------------
  "listview" = {
    columns = 5;
    lines = 3;
    fixed-height = true;
    cycle = false;
    dynamic = true;
    spacing = mkLiteral "12px";
    padding = mkLiteral "0px";
    margin = mkLiteral "0px";
    border = mkLiteral "0px";
    background-color = transparent;
  };

  # orientation vertical = icone grande em cima, nome embaixo (tipo launcher)
  "element" = {
    orientation = mkLiteral "vertical";
    padding = mkLiteral "18px 10px";
    spacing = mkLiteral "10px";
    border-radius = mkLiteral "14px";
    cursor = mkLiteral "pointer";
  };

  "element selected.normal" = {
    background-color = lib.mkForce surfaceAlt;
    text-color = lib.mkForce fg;
  };

  "element-icon" = {
    size = mkLiteral "52px";
    horizontal-align = mkLiteral "0.5";
  };

  "element-text" = {
    horizontal-align = mkLiteral "0.5";
    vertical-align = mkLiteral "0.5";
  };

  # ---- abas de modo ------------------------------------------------------
  "mode-switcher" = {
    spacing = mkLiteral "10px";
    background-color = transparent;
  };

  "button" = {
    padding = mkLiteral "10px 18px";
    border-radius = mkLiteral "12px";
    background-color = surface;
    text-color = lib.mkForce muted;
    cursor = mkLiteral "pointer";
    vertical-align = mkLiteral "0.5";
    horizontal-align = mkLiteral "0.5";
  };

  "button selected" = {
    background-color = lib.mkForce accent;
    text-color = lib.mkForce bg;
  };

  "message" = {
    padding = mkLiteral "12px";
    border-radius = mkLiteral "12px";
    background-color = surface;
  };

  "textbox" = {
    padding = mkLiteral "0px";
    margin = mkLiteral "0px";
    text-color = lib.mkForce fg;
  };

  "scrollbar" = {
    width = mkLiteral "0px";
  };
}
