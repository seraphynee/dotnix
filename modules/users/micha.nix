{
  __findFile,
  constants,
  ...
}:
let
  inherit (constants.user.micha) username;
in
{
  den.aspects.${username} = {
    includes = [
      (<den/user-shell> "zsh")
      <shell/zsh>
      <feature/development>
    ];

    nixos =
      { config, ... }:
      {
        users.users.${username} = {
          extraGroups = [
            "incus-admin"
            "uinput"
          ];

          hashedPasswordFile = config.sops.secrets."passwords/${username}".path;
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDRu2lSAzPbNC4T1ztmHLNPw81tqyoVTCBg1+uv3PGG5"
          ];
        };
      };
  };
}
