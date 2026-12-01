# Enable and configure SSH server
# This setups a SSH server. Very important if you're setting up a headless system.
{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.ssh = {...}: {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
      };
    };
  };
}
