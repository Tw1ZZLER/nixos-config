# Enable GNOME Keyring for managing secrets (SSH agent is handled by rbw)
{
  flake.homeModules.gnome-keyring.services.gnome-keyring = {
    enable = true;
    components = [
      "secrets"
    ];
  };
}
