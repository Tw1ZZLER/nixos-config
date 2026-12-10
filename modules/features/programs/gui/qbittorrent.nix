# Torrenting client
{
  flake.homeModules.qbittorrent = {pkgs, ...}: {
    home.packages = [pkgs.qbittorrent];
  };
}
