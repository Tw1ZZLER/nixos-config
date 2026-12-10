# Enable Filelight, a disk usage analyzer for KDE.
{
  flake.homeModules.filelight = {pkgs, ...}: {
    home.packages = [pkgs.kdePackages.filelight];
  };
}
