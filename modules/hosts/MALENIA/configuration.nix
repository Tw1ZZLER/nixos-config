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

  flake.nixosModules.MALENIA = {pkgs, ...}: {
    imports = with self.nixosModules; [
      # Nixpkgs
      nixpkgs-config

      # CLI Programs
      sops

      # Services
      acme-cloudflare
      nextcloud
      pi-hole
      ssh
      syncthing
      tailscale
      vaultwarden
      # step-ca

      # System
      malenia-disko
      nix-wrapper
      server-networking
      user-tw1zzler
      user-root
    ];

    tw1zzler.acme.enable = true;

    # dix >= 3 is required on the remote for `nh os switch --target-host` diffs
    environment.systemPackages = with pkgs; [dig dix];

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

    # nvmd/nixos-raspberrypi#293 / NixOS/nixpkgs#581990: glibc arm64 UAPI uses
    # __u128 (linux-headers >= 7.3), but vendor 6.18 tools/ lacks the typedef.
    # pkgs.kernelPatches.tools_128bit_types is missing from this nixpkgs, so
    # inline the same patch. Drop when vendor kernels include it or main applies #296.
    boot.kernelPatches = [
      (pkgs.kernelPatches.tools_128bit_types
        or {
        name = "tools-add-128-bit-integer-types-for-aarch64";
        patch = pkgs.fetchpatch {
          name = "tools-add-128-bit-integer-types-for-aarch64.patch";
          url = "https://github.com/torvalds/linux/commit/10a47fb67340bca274276faf855d7d460afd9a7a.patch";
          hash = "sha256-w6ZnvodW2kS3bqtZVvVN5qDt1Zc7fJvnywki3MBsER0=";
        };
      })
    ];

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    system.stateVersion = "25.11";
  };
}
