{
  __findFile,
  constants,
  ...
}:
let
  inherit (constants.user.admin) username;
in
{
  den.homes.x86_64-linux.${username} = { };

  den.aspects.${username} = {
    includes = [
      <den/primary-user>
      (<den/user-shell> "zsh")
    ];

    nixos =
      { config, ... }:
      {
        users.users.${username} = {
          hashedPasswordFile = config.sops.secrets."passwords/${username}".path;
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEbgd1yxIEILCc2/92f8NEnE1FwJ6XqFJVR2CQ3aj92y"
          ];
        };
      };
  };
}
