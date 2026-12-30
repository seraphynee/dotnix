{ paths, lib, ... }:
{
  flake.bootstrapRecipients =
    let
      manifest = paths.secrets + "/machines.json";
    in
    if builtins.pathExists manifest then lib.importJSON manifest else { };

  perSystem =
    { inputs', pkgs, ... }:
    # Keep stale generated flakes evaluable until flake-file regenerates the
    # declared input; do not force a missing input attribute here.
    lib.mkIf
      (
        builtins.hasAttr "nixos-anywhere" inputs'
        && builtins.hasAttr "packages" inputs'.nixos-anywhere
        && inputs'.nixos-anywhere.packages ? nixos-anywhere
      )
      (
        let
          # OpenSSH uses the first value. Remove the pinned release's permissive
          # defaults before adding our options, including for NIX_SSHOPTS.
          pinnedInstaller = inputs'.nixos-anywhere.packages.nixos-anywhere.overrideAttrs (old: {
            postPatch = (old.postPatch or "") + ''
              substituteInPlace src/nixos-anywhere.sh \
                --replace-fail '"-o" "UserKnownHostsFile=/dev/null" "-o" "StrictHostKeyChecking=no"' \
                               '"-F" "/dev/null" "-o" "StrictHostKeyChecking=yes"'
            '';
            installPhase = old.installPhase + ''
              mv "$out/bin/nixos-anywhere" "$out/bin/nixos-anywhere-pinned"
            '';
          });
          bootstrap = pkgs.writeShellApplication {
            name = "bootstrap";
            runtimeInputs = [
              pkgs.age
              pkgs.coreutils
              pkgs.gum
              pkgs.jq
              pkgs.nix
              pkgs.openssh
              pkgs.sops
              pinnedInstaller
            ];
            text = builtins.readFile (paths.scripts + "/nixos-installer.sh");
          };
        in
        {
          packages.bootstrap = bootstrap;
          apps.bootstrap = {
            type = "app";
            program = lib.getExe bootstrap;
          };
          checks.bootstrap-shell =
            pkgs.runCommand "bootstrap-shell-tests"
              {
                nativeBuildInputs = [
                  pkgs.bash
                  pkgs.age
                  pkgs.coreutils
                  pkgs.gnugrep
                  pkgs.openssh
                  pkgs.just
                  pkgs.jq
                ];
              }
              ''
                bash ${../tests/nixos-installer.sh} ${(paths.scripts + "/nixos-installer.sh")} ${../.}
                touch "$out"
              '';
        }
      );
}
