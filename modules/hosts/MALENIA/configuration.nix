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

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    system.stateVersion = "25.11";
  };
}
