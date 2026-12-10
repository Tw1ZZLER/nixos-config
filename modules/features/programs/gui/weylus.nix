# Enable Weylus screen sharing application
{
  flake.nixosModules.weylus.programs.weylus = {
    enable = true;
    openFirewall = true;
    users = ["tw1zzler"];
  };
}
