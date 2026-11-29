{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.CHIRON = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.CHIRON # this is defined right -----> |
    ]; #                                                      ↓
  }; #      |  <-----------------------------------------------
  #         ↓  here (as well as hardware-configuration.nix)
  flake.nixosModules.CHIRON = {pkgs, ...}: {
    imports = with self.nixosModules; [
      # Nixpkgs
      nixpkgs-config

      # CLI Programs
      bash
      fish
      sops
      trashy

      # Services
      ssh
      tailscale

      # System
      user-tw1zzler
      user-root
      nix-wrapper
      pipewire
      locale
      sshGitHosts

      # Virtualisation
      build-system-aarch64
    ];

    # Timezone
    time.timeZone = "America/Detroit";

    # Home-manager configuration
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs;};
      users.tw1zzler.imports = [
        self.homeModules."tw1zzler@CHIRON"
      ];
    };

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

    # Networking
    networking = {
      hostName = "CHIRON";
      networkmanager.enable = true;
    };

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    system.stateVersion = "24.11";
  };
}
