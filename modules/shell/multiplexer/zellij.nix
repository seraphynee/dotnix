{ paths, ... }:
{
  den.aspects.shell.zellij = {
    homeManager = {
      xdg.configFile."zellij" = {
        source = paths.dots + "/config/zellij";
        recursive = true;
      };
    };

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [ zellij ];
      };
  };
}
