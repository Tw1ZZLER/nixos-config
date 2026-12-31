# Enable Nextcloud service
{
  flake.nixosModules.nextcloud = {
    config,
    pkgs,
    ...
  }: let
    hostName = "cloud.tw1zzler.net";
  in {
    tw1zzler.acme.domains = [hostName];

    environment.etc."nextcloud-admin-pass".text = "PWD";

    services.nextcloud = {
      enable = true;
      package = pkgs.nextcloud34;

      inherit hostName;
      https = true;

      config = {
        dbtype = "sqlite";
        # nixos-26.05 defaults adminuser to "root" and requires a matching
        # adminpassFile. Leave both unset so initial admin creation stays
        # disabled; the live instance is already provisioned.
        adminuser = null;
        adminpassFile = null;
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
        trusted_domains = [hostName];
      };
    };
  };
}
