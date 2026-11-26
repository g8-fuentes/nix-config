{ config, ... }:
let
  inherit (config.lib.stylix) colors;
  # gradiente tokyo night moon, de baixo (azul) para cima (magenta)
  gradient = [
    colors.base0D # azul
    colors.base0C # ciano
    colors.base0B # verde
    colors.base0A # amarelo
    colors.base09 # laranja
    colors.base08 # vermelho
    colors.base0E # magenta
  ];
in
{
  programs.cava = {
    enable = true;
    settings = {
      general = {
        framerate = 60;
        bar_width = 2;
        bar_spacing = 1;
      };
      input.method = "pulse";
      output.method = "ncurses";
      color = {
        background = "'#${colors.base00}'";
        foreground = "'#${colors.base0D}'";
        gradient = 1;
        gradient_count = builtins.length gradient;
      }
      // builtins.listToAttrs (
        builtins.genList (i: {
          name = "gradient_color_${toString (i + 1)}";
          value = "'#${builtins.elemAt gradient i}'";
        }) (builtins.length gradient)
      );
      smoothing = {
        monstercat = 1;
        waves = 0;
        noise_reduction = 77;
      };
    };
  };
}
