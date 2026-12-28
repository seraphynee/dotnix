{
  den.aspects.services.tailscale.nixos =
    {
      pkgs,
      config,
      ...
    }:
    {
      environment.systemPackages = [ pkgs.tailscale ];

      services.tailscale = {
        enable = true;
        package = pkgs.tailscale;
        useRoutingFeatures = "both";
      };

      networking.firewall.allowedUDPPorts = [ config.services.tailscale.port ];
      networking.firewall.trustedInterfaces = [ "tailscale0" ];
    };
}
