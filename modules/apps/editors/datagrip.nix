_: {
  den.aspects.apps.datagrip = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          jetbrains.datagrip
        ];
      };
  };
}
