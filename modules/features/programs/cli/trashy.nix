# Enable Trashy application for managing the trash bin
{
  flake.nixosModules.trashy = {pkgs, ...}: {
    environment.systemPackages = [pkgs.trashy];
  };
}
