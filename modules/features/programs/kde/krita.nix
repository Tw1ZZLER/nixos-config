# Enable Krita, a professional digital painting application
{
  flake.homeModules.krita = {pkgs, ...}: {
    home.packages = [pkgs.krita];
  };
}
