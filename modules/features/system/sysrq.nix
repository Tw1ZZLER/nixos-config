# Re-enable Magic Alt + SysRq key
{
  flake.nixosModules.sysrq.boot.kernel.sysctl."kernel.sysrq" = 1;
}
