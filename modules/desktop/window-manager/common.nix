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
        services.libinput.enable = true;

        environment.systemPackages = with pkgs; [
          nautilus # File Manager
          (constants.cursor.package pkgs)
        ];
      };
  };
}
