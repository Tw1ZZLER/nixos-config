# Enable Nextcloud service
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.nextcloud = {
    config,
    pkgs,
    ...
  }: let
    hostName = "cloud.tw1zzler.net";
  in {
    environment.etc."nextcloud-admin-pass".text = "PWD";

    services.nextcloud = {
      enable = true;
      package = pkgs.nextcloud34;

      inherit hostName;
      https = true;

      config = {
        dbtype = "sqlite";
      };

      extraApps = {
        inherit (config.services.nextcloud.package.packages.apps) news contacts calendar tasks;
        # https://apps.nextcloud.com/apps/integration_google
        integration_google = pkgs.fetchNextcloudApp {
          url = "https://github.com/nextcloud-releases/integration_google/releases/download/v4.4.0/integration_google-v4.4.0.tar.gz";
          hash = "sha256-TUz/scI3xuMSBTYvI2g7X8h3FAXv3IcadCpKPr29UHc=";
          license = "agpl3Plus";
        };
      };
      extraAppsEnable = true;

      settings = {
        maintenance_window_start = 1;
        default_phone_region = "DE";
        log_type = "systemd";
        serverid = 0;

        trusted_domains = [
          hostName
        ];
      };
    };

    # Let's Encrypt via Cloudflare DNS-01 (works with Tailscale-only A records).
    # Expects sops secret `cloudflare-dns-api-token` as an environment file:
    #   CLOUDFLARE_DNS_API_TOKEN=...
    #   CLOUDFLARE_ZONE_API_TOKEN=...   # same token is fine
    security.acme = {
      acceptTerms = true;
      defaults.email = inputs.nix-secrets.emails.personal;

      certs.${hostName} = {
        dnsProvider = "cloudflare";
        environmentFile = config.sops.secrets.cloudflare-dns-api-token.path;
        group = "nginx";
      };
    };

    services.nginx = {
      enable = true;
      virtualHosts.${hostName} = {
        forceSSL = true;
        enableACME = true;
        # Required for DNS-01 (skip HTTP challenge webroot).
        acmeRoot = null;
      };
    };

    users.users.nginx.extraGroups = ["acme"];

    networking.firewall.allowedTCPPorts = [80 443];
  };
}
