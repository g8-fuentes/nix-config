{
  pkgs,
  config,
  outputs,
  ...
}:
{

  imports = [
    ./aerc.nix
    ./cava.nix
    ./ncspot.nix
  ];
  programs = {
    bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batman
        batgrep
        batwatch
      ];
    };
    bottom = {
      enable = true;
      package = pkgs.bottom;
      settings = {
        flags = {
          temperature_type = "c";
          rate = 500;
        };
      };
    };
    feh.enable = true;
    jq.enable = true;
    lsd.enable = true;
    rtorrent.enable = true;
    translate-shell.enable = true;
    yazi = {
      enable = true;
      package = pkgs.yazi;
      enableZshIntegration = true;
      keymap = { };
      settings = { };
      theme = { };
    };
  };

  home.packages = outputs.lib.available pkgs [
    "clock-rs"
    "cmatrix"
    "dipc"
    "devour"
    "epr"
    "girouette"
    "pastel"
    "pfetch-rs"
    "nix-search-cli"
    "speedtest-rs"
    "tuifeed"
  ];

}
