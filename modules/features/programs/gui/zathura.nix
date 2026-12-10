# Enable Zathura PDF viewer
# genAttrs usage: https://noogle.dev/f/lib/genAttrs/
{
  flake.homeModules.zathura = {
    # xdg.mimeApps = {
    #   enable = true;
    #   defaultApplications = lib.genAttrs [
    #     "application/pdf"
    #     "application/epub"
    #   ] (_: "zathura.desktop");
    # };
    programs.zathura.enable = true;
  };
}
