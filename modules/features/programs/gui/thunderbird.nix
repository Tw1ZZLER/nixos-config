# Email /calendar
{
  flake.homeModules.thunderbird = {pkgs, ...}: {
    home.packages = [pkgs.thunderbird-bin];
  };
}
