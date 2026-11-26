{
  pkgs,
  lib,
  config,
  ...
}:

{
  programs.rofi = {
    enable = true;
    terminal = "kitty";
    theme = (import ./theme.nix { inherit config lib; });
    # plugins de verdade (modi .so, carregados pelo wrapper do rofi)
    plugins = with pkgs; [
      rofi-calc
      rofi-emoji
    ];
  };

  # estes sao scripts chamados direto pelos keybinds -> precisam estar no PATH
  home.packages = with pkgs; [
    rofi-bluetooth
    rofi-power-menu
    rofi-pulse-select
    rofi-systemd
  ];

  programs.rbw = {
    enable = true;
    package = pkgs.rbw;
    settings = {
      pinentry = pkgs.pinentry-gnome3;
      base_url = "https://vaultwarden.g8-space.com.br";
      email = "guifuentes8@gmail.com";
    };
  };

}
