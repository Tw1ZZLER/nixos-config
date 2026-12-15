# Enable sound service with PipeWire
{
  flake.nixosModules.pipewire = {
    security.rtkit.enable = true;
    services = {
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        pulse.enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        # jack.enable = true; # introduces global impurity
        wireplumber.enable = true;
      };
    };
  };
}
