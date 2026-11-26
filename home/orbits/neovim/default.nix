{ ... }:
{
  imports = [ ./nixvim.nix ];

  programs = {
    ripgrep.enable = true;
    tmux.enable = true;
  };
}
