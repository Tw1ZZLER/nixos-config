# Enable Ark, a file archiver and compressor for KDE.
{
  flake.homeModules.ark = {pkgs, ...}: {
    home.packages = [pkgs.kdePackages.ark];
  };
}
