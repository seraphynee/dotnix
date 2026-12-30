{
  __findFile,
  constants,
  lib,
  inputs,
  paths,
  ...
}:
let
  inherit (import (paths.root + "/lib/secrets/sops/builders.nix") { inherit lib inputs paths; })
    mkHomeManagerSops
    mkNixosSops
    sharedSopsFile
    systemSopsFile
    hostSopsFile
    ;
in
{
  den.aspects.secrets.sops = {
    acerus = {
      includes = [ <secrets/sops> ];

      homeManager = mkHomeManagerSops {
        secrets = {
          "keys/ssh/github/signing/ghspy-pub" = {
            sopsFile = hostSopsFile.acerus;
          };
        };
      };

      nixos = mkNixosSops {
        defaultSopsFile = systemSopsFile "acerus" hostSopsFile.acerus;
        secrets = {
          "keys/ssh/github/auth/ghspy-pub" = {
            name = "ghspy-auth.pub";
            path = "/home/${constants.user.seraphynee.username}/.ssh_keys/ghspy-auth.pub";
            owner = "${constants.user.seraphynee.username}";
            mode = "0600";
          };
          "passwords/${constants.user.seraphynee.username}" = {
            sopsFile = systemSopsFile "acerus" sharedSopsFile;
            neededForUsers = true;
          };
          "passwords/${constants.user.micha.username}" = {
            sopsFile = systemSopsFile "acerus" sharedSopsFile;
            neededForUsers = true;
          };
          "keys/ssh/workstation/users/${constants.user.seraphynee.username}" = {
            sopsFile = systemSopsFile "acerus" sharedSopsFile;
          };
          "keys/ssh/workstation/users/${constants.user.micha.username}" = {
            sopsFile = systemSopsFile "acerus" sharedSopsFile;
          };
        };
      };
    };

  };
}
