{ theme, ... }:
{

  imports = [

    ../astronauts/g8.nix

    ../orbits/interfaces/WM/hyprland.nix

    ../orbits/browsers/qutebrowser.nix
    ../orbits/browsers/firefox.nix
    ../orbits/terminals/kitty.nix
    ../orbits/cli
    ../orbits/neovim
    ../orbits/programs
    ../orbits/services
    ../orbits/dev

  ];

  wayland.windowManager.hyprland.settings.input = {
    kb_layout = "br";
    kb_variant = "abnt2";
  };

  # terminal translúcido para deixar o wallpaper animado aparecer
  stylix.opacity.terminal = 0.78;

  stylix.image = theme.wallpaper "uranus";
}
