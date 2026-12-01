# Enable Docker containerization platform
{
  flake.nixosModules.docker = {
    virtualisation.docker.enable = true;
    users.users.tw1zzler.extraGroups = ["docker"];
  };
}
