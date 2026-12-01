# Enable direnv, an environment switcher for the shell
{
  flake.homeModules.direnv.programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
