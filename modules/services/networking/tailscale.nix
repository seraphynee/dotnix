{
  den.aspects.services.tailscale.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.tailscale ];

      services.tailscale = {
        enable = true;
        package = pkgs.tailscale;
        useRoutingFeatures = "client";
        # Open the UDP transport. The workstation profile allows SSH on the tunnel.
        openFirewall = true;
      };
    };
}
