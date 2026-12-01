# root user
{inputs, ...}: {
  flake.nixosModules.user-root.users = {
    mutableUsers = false;
    users.root.hashedPassword = inputs.nix-secrets.passwords.root;
  };
}
