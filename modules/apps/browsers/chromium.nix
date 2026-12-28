_: {
  den.aspects.apps.chromium = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          pkgs.brave
        ];
      };
  };
}
