{
  __findFile,
  constants,
  ...
}:
let
  inherit (constants.user.chianyung) username gitUser email;
in
{
  den.aspects.${username} = {
    includes = [
      <den/primary-user>

      <shell/formatters>
      <shell/vcs>
      <shell/nix-tools>
    ];

    homeManager.dotnix.vcs = {
      identity = {
        name = gitUser;
        inherit email;
      };
      github.username = gitUser;
      signing.keySecret = "keys/ssh/github/signing/ghcny-pub";
      git.enable = true;
    };

    darwin = {
      nix.settings.trusted-users = [
        "root"
        "@wheel"
        username
      ];
    };

    nixos =
      { config, ... }:
      {
        users.users.${username} = {
          extraGroups = [
            "uinput"
          ];

          hashedPasswordFile = config.sops.secrets."passwords/${username}".path;
          openssh.authorizedKeys.keyFiles = [
            config.sops.secrets."keys/ssh/workstation/users/${username}".path
          ];
        };
      };
  };
}
