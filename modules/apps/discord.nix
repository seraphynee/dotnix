{ __findFile, ... }:
{
  den.aspects.apps.discord = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          equibop
        ];
      };

    homeManager = {
      programs.discord.enable = false;
    };
  };
}
