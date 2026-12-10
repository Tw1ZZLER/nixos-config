# Ghidra, reverse engineering toolkit
{
  flake.homeModules.ghidra = {pkgs, ...}: {
    home.packages = [pkgs.ghidra];
  };
}
