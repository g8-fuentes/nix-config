{
  pkgs,
  lib,
  theme,
  ...
}:
let
  # GIF em loop infinito: chuva digital em pixel art, tingida pela paleta do tema
  wallpaper = "${theme.animatedWallpaper}/rain.gif";
in
{
  home.packages = [ pkgs.mpvpaper ];

  # o stylix liga o hyprpaper junto com stylix.image, mas ele só desenha
  # imagem estática; aqui quem pinta o fundo é o mpvpaper
  stylix.targets.hyprland.hyprpaper.enable = lib.mkForce false;
  stylix.targets.hyprpaper.enable = lib.mkForce false;

  systemd.user.services.mpvpaper = {
    Unit = {
      Description = "Wallpaper animado (mpvpaper)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      # -p pausa o vídeo quando alguma janela cobre o fundo (poupa bateria)
      ExecStart = "${pkgs.mpvpaper}/bin/mpvpaper -p -l background -o \"--no-config --no-audio --loop-file=inf --panscan=1.0 --scale=nearest --dscale=nearest --hwdec=auto --really-quiet\" '*' ${wallpaper}";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
