# Shared Cloudflare DNS-01 ACME defaults for Tailscale-only hosts.
# Import this module, list domains, and define nginx locations as usual —
# SSL/ACME flags are applied automatically.
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.acme-cloudflare = {
    config,
    lib,
    ...
  }: let
    cfg = config.tw1zzler.acme;
  in {
    options.tw1zzler.acme = {
      enable = lib.mkEnableOption "Cloudflare DNS-01 ACME for nginx virtual hosts";

      domains = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        example = ["cloud.tw1zzler.net" "vault.tw1zzler.net"];
        description = ''
          Hostnames that should get Let's Encrypt certs via Cloudflare DNS-01.
          Matching nginx virtualHosts automatically get forceSSL / enableACME.
        '';
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.domains != [];
          message = "tw1zzler.acme.enable requires at least one domain in tw1zzler.acme.domains";
        }
      ];

      sops.secrets.cloudflare-dns-api-token = {};

      security.acme = {
        acceptTerms = true;
        defaults = {
          email = inputs.nix-secrets.emails.personal;
          dnsProvider = "cloudflare";
          # Pi-hole on 127.0.0.1 returns empty SOA answers; use public DNS.
          dnsResolver = "1.1.1.1:53";
          environmentFile = config.sops.secrets.cloudflare-dns-api-token.path;
          group = "nginx";
        };
      };

      services.nginx = {
        enable = true;
        virtualHosts = lib.genAttrs cfg.domains (_: {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null; # DNS-01: no HTTP challenge webroot
        });
      };

      users.users.nginx.extraGroups = ["acme"];
      networking.firewall.allowedTCPPorts = [80 443];
    };
  };
}
