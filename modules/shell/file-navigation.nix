{ paths, ... }:
{
  # Lla
  den.aspects.shell.lla.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.lla ];
      xdg.configFile."lla/config.toml".source = paths.dots + "/config/lla/config.toml";
    };
  # Pet
  den.aspects.shell.pet.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.pet ];
      xdg.configFile."pet" = {
        source = paths.dots + "/config/pet";
        recursive = true;
      };
    };
  # Superfile
  den.aspects.shell.superfile.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.superfile ];
      xdg.configFile."superfile/config.toml".source = paths.dots + "/config/superfile/config.toml";
    };
  # Television
  den.aspects.shell.television.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        # Cargo 1.100 splits the crate name and hash in OUT_DIR, so Television
        # 0.15.9's build.rs writes the man page one directory deeper.
        (pkgs.television.overrideAttrs (old: {
          postInstall =
            builtins.replaceStrings
              [ "${pkgs.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1" ]
              [ "${pkgs.stdenv.hostPlatform.rust.cargoShortTarget}/release/assets/tv.1" ]
              old.postInstall;
        }))
      ];
      xdg.configFile."television" = {
        source = paths.dots + "/config/television";
        recursive = true;
      };
    };
  # Yazi
  den.aspects.shell.yazi = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          yazi
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        xdg.configFile."yazi" = {
          source = paths.dots + "/config/yazi";
          recursive = true;
        };
      };
  };
}
