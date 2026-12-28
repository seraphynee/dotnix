{
  __findFile,
  constants,
  inputs,
  lib,
  ...
}:
let
  inherit (constants.user.seraphynee) username gitUser email;
in
{
  den.homes.x86_64-linux.${username}.pkgs = import inputs.nixpkgs {
    system = "x86_64-linux";
    config.allowUnfree = true;
  };

  # Standalone homes have no host aspect to supply the shared SOPS templates.
  den.schema.home.includes = [
    ({ home, ... }: lib.optionalAttrs (home.userName == username) { includes = [ <secrets/sops> ]; })
  ];

  den.aspects.${username} = {
    includes = [
      <den/primary-user>
      (<den/user-shell> "fish")

      <feature/development>
      <feature/personal>
    ];

    homeManager.dotnix.repositories = {
      enable = true;
      entries = import ../../data/repositories/seraphynee.nix;
    };

    homeManager.dotnix.vcs = {
      identity = {
        name = gitUser;
        inherit email;
      };
      github = {
        username = gitUser;
        patSecret = "keys/pat/ghspy-pat";
      };
      signing.keySecret = "keys/ssh/github/signing/ghspy-pub";
      git.enable = true;
      jujutsu = {
        enable = true;
        workstation = true;
      };
    };

    nixos =
      { config, ... }:
      {
        users.users.${username} = {
          extraGroups = [
            "incus-admin"
            "input"
            "uinput"
            "kvm" # Docker Sandboxes microVMs
          ];

          hashedPasswordFile = config.sops.secrets."passwords/${username}".path;
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICspqdai1ehCDaPlUvuhCfS8/mTGNc87NkwMlta0Jzg/"
          ];
        };
      };
  };
}
