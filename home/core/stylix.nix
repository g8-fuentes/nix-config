{
  pkgs,
  lib,
  config,
  options,
  outputs,
  ...
}:
let
  theme = import ../../theme.nix { inherit pkgs; };
in
{
  _module.args.theme = theme;

  stylix = {
    enable = true;
    autoEnable = true;
    polarity = theme.polarity;
    base16Scheme = theme.base16Scheme;
    imageScalingMode = "fill";
    fonts.monospace = theme.monospace;
    cursor = {
      name = "phinger-cursors-dark";
      package = pkgs.phinger-cursors;
      size = 24;
    };
    opacity = {
      applications = 1.0;
      terminal = lib.mkDefault 1.0;
      desktop = 1.0;
    };
    targets = outputs.lib.existing options.stylix.targets {
      alacritty.enable = true;
      bat.enable = true;
      dunst.enable = true;
      feh.enable = true;
      firefox.enable = true;
      firefox.profileNames = [ "${config.home.username}" ];
      foot.enable = true;
      ghostty.enable = true;
      gnome.enable = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux) true;
      gtk.enable = true;
      hyprland.enable = true;
      hyprland.hyprpaper.enable = true;
      hyprpaper.enable = true;
      kde.enable = true;
      kitty.enable = true;
      mpv.enable = true;
      ncspot.enable = true;
      qutebrowser.enable = true;
      rofi.enable = true;
      starship.enable = true;
      tmux.enable = true;
      wezterm.enable = true;
      wpaperd.enable = true;
      yazi.enable = true;
      zathura.enable = true;

      # tematizados à mão (nixvim.nix / vscode.nix / waybar.nix)
      nixvim.enable = false;
      vscode.enable = false;
      waybar.enable = false;
    };
  };

  home.activation.setDarwinWallpaper =
    lib.mkIf (pkgs.stdenv.hostPlatform.isDarwin && config.stylix.image != null)
      (
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run /usr/bin/osascript -e 'tell application "System Events" to tell every desktop to set picture to "${config.stylix.image}"'
        ''
      );

  gtk = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  };
}
