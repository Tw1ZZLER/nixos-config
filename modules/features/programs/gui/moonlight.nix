# Enable Moonlight, a game streaming client
{
  flake.homeModules.moonlight = {pkgs, ...}: {
    home.packages = [pkgs.moonlight-qt];
  };
}
