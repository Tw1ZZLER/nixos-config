{
  flake.homeModules.generic-linux.targets.genericLinux = {
    # Enable settings that make Home Manager work better on GNU/Linux distributions other than NixOS.
    enable = true;

    # Enable GPU driver integration for non-NixOS systems
    # Requires root access
    gpu.enable = true;
  };
}
