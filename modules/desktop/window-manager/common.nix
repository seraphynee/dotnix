{ constants, ... }: {
  den.aspects.desktop.wm = {
    homeManager =
      { pkgs, lib, ... }:
      {
        home.sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          XCURSOR_THEME = constants.cursor.theme;
          XCURSOR_SIZE = constants.cursor.size;
        };
      };

    nixos =
      { pkgs, ... }:
      {
        security.polkit.enable = true;
        services.gnome.gnome-keyring.enable = true;
        services.gvfs.enable = true; # Trash and remote folders in Luciole
        services.libinput.enable = true;

        environment.systemPackages = with pkgs; [
          adwaita-icon-theme # Luciole fallback for folder and file type icons
          luciole
          (constants.cursor.package pkgs)
        ];
      };
  };
}
