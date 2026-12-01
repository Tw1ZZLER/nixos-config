# Starship prompt
{
  flake.homeModules.starship.programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;

    # Fish only settings
    enableFishIntegration = true;
    enableTransience = true;
    enableInteractive = true;

    presets = [
      "nerd-font-symbols"
    ];
  };
}
