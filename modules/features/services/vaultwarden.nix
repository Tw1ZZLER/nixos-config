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
    tw1zzler.acme.domains = [hostName];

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

    services.nginx = {
      recommendedProxySettings = true;
      recommendedGzipSettings = true;
      virtualHosts.${hostName}.locations."/" = {
        proxyPass = "http://127.0.0.1:${toString port}";
        proxyWebsockets = true;
      };
    };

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
