# root user
{inputs, ...}: {
  flake.nixosModules.user-root.users = {
    mutableUsers = false;
    users.root = {
      openssh.authorizedKeys.keys = with inputs.nix-secrets.keys; [tw1zzler];
      hashedPassword = inputs.nix-secrets.passwords.root;
    };
  };
}
