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
      scopedCredentials =
        home:
        let
          shellInit = lib.concatStringsSep "\n" [
            home.programs.fish.interactiveShellInit
            home.programs.zsh.initContent
            home.programs.bash.bashrcExtra
          ];
        in
        lib.all
          (
            name:
            !(builtins.hasAttr name home.home.sessionVariables)
            && !(lib.hasInfix name (builtins.replaceStrings [ "GITHUB_TOKEN_FILE" ] [ "" ] shellInit))
          )
          [
            "CONTEXT7_MCP_API_KEY"
            "OPENROUTER_API_KEY"
            "WAKATIME_API_KEY"
            "GITHUB_TOKEN"
            "GH_TOKEN"
          ]
        && home.sops.templates."wakatime.cfg".mode == "0600"
        && home.sops.templates."opencode-config.json".mode == "0600"
        &&
          lib.hasInfix home.sops.placeholder."llm/openrouter_apikey"
            home.sops.templates."opencode-config.json".content;
      secureWorkstation =
        config:
        let
          users = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
          excludedGroup =
            group:
            lib.all (user: user.group != group && !(lib.elem group user.extraGroups)) (lib.attrValues users)
            && lib.intersectLists (lib.attrNames users) (config.users.groups.${group}.members or [ ]) == [ ];
        in
        assert scopedCredentials config.home-manager.users.seraphynee;
        assert excludedGroup "incus-admin";
        assert excludedGroup "input" && excludedGroup "uinput";
        assert lib.all
          (group: lib.elem group config.systemd.services.kanata-default.serviceConfig.SupplementaryGroups)
          [
            "input"
            "uinput"
          ];
        assert config.services.espanso.enable && config.security.wrappers ? espanso;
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
