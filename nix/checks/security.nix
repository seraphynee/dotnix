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
        let
          users = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
          excludedGroup =
            group:
            lib.all (user: user.group != group && !(lib.elem group user.extraGroups)) (lib.attrValues users)
            && lib.intersectLists (lib.attrNames users) (config.users.groups.${group}.members or [ ]) == [ ];
        in
        assert excludedGroup "incus-admin";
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
