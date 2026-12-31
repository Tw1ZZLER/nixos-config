{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.AETHER = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.AETHER
    ];
  };

  flake.nixosModules.AETHER = {pkgs, ...}: {
    imports = with self.nixosModules; [
      # Nixpkgs
      nixpkgs-config

      # CLI Programs
      sops

      # Services
      ssh
      tailscale

      # System
      nix-wrapper
      locale
      preservation
      user-tw1zzler
      user-root
      wipe-root

      # Virtualisation
      build-system-aarch64
    ];

    # Networking
    networking = {
      hostName = "AETHER";
      networkmanager.enable = true;
      # interfaces.eno1.wakeOnLan = {
      #   enable = true;
      #   policy = ["magic"];
      # };
    };

    # Timezone
    time.timeZone = "America/Detroit";

    boot = {
      # Boot loader
      loader = {
        grub = {
          enable = true;
          device = "nodev"; # "nodev" is used for UEFI
          efiSupport = true;
        };
        efi.canTouchEfiVariables = true;
      };

      # Kernel
      kernelPackages = pkgs.linuxPackages_latest;
    };

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    system.stateVersion = "26.06";
  };
}
