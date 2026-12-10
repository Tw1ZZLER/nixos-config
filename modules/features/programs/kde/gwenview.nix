# Enable Gwenview, an image viewer for KDE
{
  flake.homeModules.gwenview = {pkgs, ...}: {
    home.packages = [pkgs.kdePackages.gwenview];
  };
}
