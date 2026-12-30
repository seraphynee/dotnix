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
      permitsSsh =
        rules:
        lib.elem 22 rules.allowedTCPPorts
        || lib.any (range: range.from <= 22 && range.to >= 22) rules.allowedTCPPortRanges;
      secureWorkstation =
        config:
        let
          ssh = config.services.openssh;
          firewall = config.networking.firewall;
          tailnet = config.services.tailscale.interfaceName;
          users = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
          excludedGroup =
            group:
            lib.all (user: user.group != group && !(lib.elem group user.extraGroups)) (lib.attrValues users)
            && lib.intersectLists (lib.attrNames users) (config.users.groups.${group}.members or [ ]) == [ ];
        in
        assert ssh.enable && !ssh.openFirewall && ssh.ports == [ 22 ];
        assert !ssh.settings.PasswordAuthentication && !ssh.settings.KbdInteractiveAuthentication;
        assert ssh.settings.PermitRootLogin == "no" && ssh.settings.AllowAgentForwarding == "no";
        assert firewall.enable && !permitsSsh firewall;
        assert config.services.tailscale.enable && config.services.tailscale.useRoutingFeatures == "client";
        assert !(lib.elem tailnet firewall.trustedInterfaces);
        assert lib.elem config.services.tailscale.port firewall.allowedUDPPorts;
        assert permitsSsh firewall.interfaces.${tailnet};
        assert lib.all (name: name == tailnet || !(permitsSsh firewall.interfaces.${name})) (
          lib.attrNames firewall.interfaces
        );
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
        assert permitsSsh self.nixosConfigurations.vps.config.networking.firewall;
        assert lib.all secureWorkstation workstations;
        pkgs.runCommand "workstation-security" { } ''
          touch "$out"
        '';
    };
}
