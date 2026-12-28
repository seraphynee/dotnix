_: {
  den.aspects.apps.capacities.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.capacities ];
    };
}
