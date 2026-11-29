{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.MALENIA = inputs.nixos-raspberrypi.lib.nixosSystem {
    specialArgs = {inherit inputs;};
    modules = [
      self.nixosModules.MALENIA
      inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.base
    ];
  };

  flake.nixosModules.MALENIA = {
    pkgs,
    lib,
    ...
  }: {
    imports = with self.nixosModules; [
      # Nixpkgs
      nixpkgs-config

      # CLI Programs
      sops

      # Services
      ssh
      tailscale
      nextcloud
      pi-hole
      vaultwarden
      # step-ca

      # System
      malenia-disko
      malenia-wifi
      nix-wrapper
      server-networking
      syncthing
      user-tw1zzler
      user-root
    ];

    environment.systemPackages = [pkgs.dig];

    # Tailscale settings for subnetting etc
    services.tailscale.useRoutingFeatures = "server";
    networking = {
      hostName = "MALENIA";
      firewall.checkReversePath = "loose";
      nftables.enable = true;
    };

    boot.loader.raspberry-pi = {
      bootloader = "kernel";
      firmwarePath = "/boot";
    };

    # nvmd/nixos-raspberrypi#293: nixpkgs linux-headers >= 7.3 use __u128 in
    # arm64 UAPI, but vendor kernels < 7.3 lack the tools/ typedef. PR #296
    # fixed this on `develop`; `main` (stable) does not have it yet.
    # Remove once main applies tools_128bit_types to vendor kernels.
    boot.kernelPatches = lib.optionals (pkgs.kernelPatches ? tools_128bit_types) [
      pkgs.kernelPatches.tools_128bit_types
    ];

    sops = {
      age.keyFile = lib.mkForce "/etc/sops/age/key.txt";
      secrets = {
        malenia-wifi-superbad-psk = {};
        malenia-pihole-admin-password = {};
        # cloudflare-dns-api-token = {};
      };
    };

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    system.stateVersion = "25.11";
  };
}
