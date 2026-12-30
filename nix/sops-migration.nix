_: {
  perSystem =
    { pkgs, ... }:
    let
      python = pkgs.python3.withPackages (p: [ p.pyyaml ]);
      migration = pkgs.writeShellApplication {
        name = "prepare-sops-migration";
        runtimeInputs = [ pkgs.sops ];
        text = ''
          exec ${python}/bin/python3 ${../scripts/prepare-sops-migration.py} "$@"
        '';
      };
    in
    {
      packages.prepare-sops-migration = migration;
      checks.sops-migration =
        pkgs.runCommand "sops-migration"
          {
            nativeBuildInputs = [
              python
              pkgs.age
              pkgs.sops
              migration
            ];
          }
          ''
            python3 ${../tests/sops-migration.py}
            touch "$out"
          '';
    };
}
