{ pkgs, ... }:
{

  imports = [
    ./vscode.nix
    ./xdg.nix
  ];
  programs = {
    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-shaderfilter
        wlrobs
      ];
    };
  };
  home.packages = with pkgs; [
    claude-code
    onlyoffice-desktopeditors

    # Discord: vesktop embrulha o web app oficial com login normal -- nada de
    # user token, que e o que da ban. Escolhido no lugar do webcord porque
    # este esta preso no electron 41 (EOL, marcado insecure no nixpkgs).
    vesktop

    # mixer de audio em TUI, no lugar do pavucontrol
    pulsemixer
  ];

}
