{ pkgs, ... }: {
  imports = [
    ./default.nix
    ./waybar.nix
  ];

  home.packages = with pkgs; [
    grim
    hyprpicker
    slurp
    wdisplays
    wf-recorder
    wl-clipboard
    wtype
    rofi-rbw-wayland
  ];

  programs.mpv.config.gpu-context = "wayland";
  programs.zsh.sessionVariables = {
    KITTY_ENABLE_WAYLAND = 1;
  };

}
