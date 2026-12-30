_: {
  den.aspects.apps.capacities.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        # Remove when nixpkgs moves past the rate-limited 1.74.9 archive.
        (
          if pkgs.capacities.version == "1.74.9" then
            pkgs.capacities.overrideAttrs (
              final: _: {
                version = "1.75.3";
                src = pkgs.fetchurl {
                  url = "https://2vks4.upcloudobjects.com/capacities-desktop-app/Capacities-${final.version}.AppImage";
                  # AppImage checksum from upstream's latest-linux.yml.
                  hash = "sha512-zpabcgcO7gB/b9TfvGnbdRfwHaBHBFW9H92vjPldHtRpcta9hNW/qtjQCvI78SJEVdMeuhMjibFi5tpM/7UV8Q==";
                };
              }
            )
          else
            pkgs.capacities
        )
      ];
    };
}
