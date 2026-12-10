# Not the best text editor, but necessary in many cases
{
  flake.homeModules.vscode = {pkgs, ...}: {
    home.packages = [pkgs.vscode.fhs];
  };
}
