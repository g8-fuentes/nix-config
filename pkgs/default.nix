{ pkgs }:
{
  dbgate = pkgs.callPackage ./dbgate { };
  digital-rain-wallpaper = pkgs.callPackage ./digital-rain-wallpaper { };
}
