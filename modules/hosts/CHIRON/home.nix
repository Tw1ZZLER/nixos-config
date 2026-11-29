{
  self,
  inputs,
  ...
}: {
  flake.homeModules."tw1zzler@CHIRON" = {...}: {
    imports = with self.homeModules; [
      # standard shell
      shell

      # Services
      xdg-user-dirs
    ];

    programs.home-manager.enable = true;

    home.username = "tw1zzler";
    home.homeDirectory = "/home/tw1zzler";

    # Nicely reload system units when changing configs
    systemd.user.startServices = "sd-switch";

    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    home.stateVersion = "25.05";
  };
}
