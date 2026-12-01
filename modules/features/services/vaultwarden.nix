# Enable Vaultwarden service
{...}: {
  flake.nixosModules.vaultwarden = {
    config,
    pkgs,
    ...
  }: let
    hostName = "vault.tw1zzler.net";
    port = 8222;
  in {
    services.vaultwarden = {
      enable = true;
      dbBackend = "sqlite";
      config = {
        DOMAIN = "https://${hostName}";
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = port;
        SIGNUPS_ALLOWED = true;
      };
    };

    # Let's Encrypt via Cloudflare DNS-01 (same token as Nextcloud).
    security.acme = {
      acceptTerms = true;
      defaults = {
        email = inputs.nix-secrets.emails.personal;
        dnsResolver = "1.1.1.1:53";
      };

      certs."vault.tw1zzler.net" = {
        dnsProvider = "cloudflare";
        environmentFile = config.sops.secrets.cloudflare-dns-api-token.path;
        group = "nginx";
      };
    };

    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      recommendedGzipSettings = true;
      virtualHosts.${hostName}.locations."/" = {
        proxyPass = "http://127.0.0.1:${toString port}";
        proxyWebsockets = true;
      };
    };

    users.users.nginx.extraGroups = ["acme"];

    networking.firewall.allowedTCPPorts = [80 443];

    environment.systemPackages = with pkgs; [restic sqlite];

    services.restic.backups.vaultwarden = {
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
      repository = "/var/backups/vaultwarden";
      passwordFile = "/var/lib/secrets/restic-password";

      # Paths to back up: Vaultwarden database, attachments, and secrets
      paths = [
        "/var/lib/vaultwarden"
      ];

      # Safely freeze/dump SQLite database right before restic runs
      backupPrepareCommand = ''
        ${pkgs.sqlite}/bin/sqlite3 /var/lib/vaultwarden/db.sqlite3 \
          ".backup '/var/lib/vaultwarden/db.sqlite3.bak'"
      '';

      # Prune old backups automatically (Keep last 7 daily, 4 weekly, 12 monthly)
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 12"
      ];
    };
  };
}
