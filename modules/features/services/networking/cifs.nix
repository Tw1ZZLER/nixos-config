# Enable CIFS utilities for mounting SMB/CIFS shares
{
  flake.nixosModules.cifs = {pkgs, ...}: {
    environment.systemPackages = [pkgs.cifs-utils];
  };
}
