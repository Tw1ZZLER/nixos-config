# Enable Vaultwarden service
{
  flake.nixosModules.vaultwarden = {
    config,
    pkgs,
    ...
  }: let
    hostName = "vault.tw1zzler.net";
    port = 8222;
  in {
    tw1zzler.acme.domains = [hostName];

    environment.systemPackages = with pkgs; [restic sqlite];

    # Restic encrypts the repo with this password (not auth — encryption at rest).
    sops.secrets.vaultwarden-restic-password = {};

    services = {
      vaultwarden = {
        enable = true;
        dbBackend = "sqlite";
        config = {
          DOMAIN = "https://${hostName}";
          ROCKET_ADDRESS = "127.0.0.1";
          ROCKET_PORT = port;
          SIGNUPS_ALLOWED = true;
        };
      };

      nginx = {
        recommendedProxySettings = true;
        recommendedGzipSettings = true;
        virtualHosts.${hostName}.locations."/" = {
          proxyPass = "http://127.0.0.1:${toString port}";
          proxyWebsockets = true;
        };
      };

      restic.backups.vaultwarden = {
        initialize = true;
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
        };
        repository = "/var/backups/vaultwarden";
        passwordFile = config.sops.secrets.vaultwarden-restic-password.path;
        paths = ["/var/lib/vaultwarden"];
        backupPrepareCommand = ''
          ${pkgs.sqlite}/bin/sqlite3 /var/lib/vaultwarden/db.sqlite3 \
            ".backup '/var/lib/vaultwarden/db.sqlite3.bak'"
        '';
        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 12"
        ];
      };
    };
  };
}
