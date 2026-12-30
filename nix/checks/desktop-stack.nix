{ self, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      acerusConfig = self.nixosConfigurations.acerus.config;
      acerusHome = acerusConfig.home-manager.users.seraphynee;
      mangoPackage = acerusConfig.programs.mango.package;
      noctaliaPackage = acerusHome.programs.noctalia.package;
      noctaliaConfig = acerusHome.xdg.configFile."noctalia/config.toml".source;
      mangoSessionEnabled = acerusHome.wayland.windowManager.mango.enable or false;
    in
    {
      checks.desktop-stack =
        pkgs.runCommand "desktop-stack-check"
          {
            nativeBuildInputs = [
              mangoPackage
              noctaliaPackage
              pkgs.bash
              pkgs.gnugrep
            ]
            ++ acerusHome.programs.noctalia.extraPackages;
          }
          ''
            export MANGO_CONFIG_DIR="$PWD/mango"
            mkdir "$MANGO_CONFIG_DIR"
            cp -R ${acerusHome.xdg.configFile."mango".source}/. "$MANGO_CONFIG_DIR/"
            chmod u+w "$MANGO_CONFIG_DIR"
            cp ${acerusHome.xdg.configFile."mango/cursor.conf".source} "$MANGO_CONFIG_DIR/cursor.conf"
            export MANGO_BIN=${mangoPackage}/bin/mango
            export NOCTALIA_BIN=${noctaliaPackage}/bin/noctalia
            export NOCTALIA_CONFIG=${noctaliaConfig}
            export NOCTALIA_PLUGIN_SOURCE=${(builtins.head acerusHome.programs.noctalia.settings.plugins.source).location}
            export MANGO_SESSION_ENABLED=${if mangoSessionEnabled then "true" else "false"}
            bash ${../../tests/desktop-stack.sh}
            touch "$out"
          '';
    };
}
