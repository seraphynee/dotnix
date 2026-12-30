{ lib, self, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      workstations = map (name: self.nixosConfigurations.${name}.config) [
        "acerus"
        "acerus-installer"
        "esquire"
        "esquire-installer"
      ];
      secureWorkstation =
        config:
        assert lib.unique config.nix.settings.trusted-users == [ "root" ];
        true;
    in
    {
      checks.workstation-security =
        assert lib.all secureWorkstation workstations;
        pkgs.runCommand "workstation-security" { } ''
          touch "$out"
        '';
    };
}
