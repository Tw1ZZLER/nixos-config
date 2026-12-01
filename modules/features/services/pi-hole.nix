# Enable Pi-hole service
# credit: https://nixos.wiki/wiki/Pi-hole
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.pi-hole = {...}: let
    malenia-ip = inputs.nix-secrets.ip-address.vpn.malenia;
    # Local DNS names served by Pi-hole /etc/hosts for Tailscale clients
    localHosts = [
      "cloud.tw1zzler.net"
      "cloud"
      "pihole.tw1zzler.net"
      "pihole"
      "vault.tw1zzler.net"
      "vault"
    ];
  in {
    networking = {
      nameservers = ["127.0.0.1" "::1"];
      firewall = {
        enable = true;
        trustedInterfaces = ["tailscale0"];
        allowedUDPPorts = [53];
        allowedTCPPorts = [53];
      };
      hosts.${malenia-ip} = localHosts;
    };

    services = {
      dnsmasq = {
        enable = false;
        settings = {
          address = [];
          dhcp-name-match = [
            "set:hostname-ignore,wpad"
            "set:hostname-ignore,localhost"
          ];
          dhcp-option = [
            "vendor:MSFT,2,1i"
            "6,${malenia-ip}"
          ];
          domain = [
            "tw1zzler.net,${malenia-ip}/32,local"
          ];
        };
      };

      pihole-ftl = {
        enable = true;
        lists = [];
        openFirewallDNS = true;
        openFirewallDHCP = true;
        openFirewallWebserver = true;
        queryLogDeleter.enable = true;
        settings = {
          dns = {
            domain = "tw1zzler.net";
            domainNeeded = true;
            expandHosts = true;
            listeningMode = "ALL";
            hosts = [
              "${malenia-ip} cloud"
              "${malenia-ip} pihole"
              "${malenia-ip} vault"
            ];
            upstreams = ["1.1.1.1" "8.8.8.8"];
          };
        };
        useDnsmasqConfig = true;
      };

      pihole-web = {
        enable = true;
        ports = [8081];
        hostName = "pihole.tw1zzler.net";
      };

      resolved.enable = false;

      nginx.virtualHosts."pihole.tw1zzler.net".locations."/" = {
        proxyPass = "http://127.0.0.1:8081/";
        proxyWebsockets = true;
      };

      # DNS for the Tailnet lives here; don't let Tailscale rewrite resolv.conf.
      tailscale.extraSetFlags = ["--accept-dns=false"];
    };

    # Silence benign FTL.log warning:
    # WARNING API: Failed to read /etc/pihole/versions (key: internal_error)
    systemd.tmpfiles.rules = [
      "f /etc/pihole/versions 0644 pihole pihole - -"
    ];
  };
}
