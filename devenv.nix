{
  pkgs,
  ...
}:

{
  packages = with pkgs; [
    git
    nh
    gitleaks
  ];

  scripts = {
    rb = {
      exec = ''
        host="''${1:?Usage: rb <host> [extra-args...]}"
        shift
        if [ "$(uname -s)" = "Darwin" ]; then
          nh darwin switch . -H "$host" -- --accept-flake-config "$@"
        else
          nh os switch . -H "$host" -- --accept-flake-config "$@"
        fi
      '';
      description = "Rebuild and switch to a host configuration";
    };
    rbb = {
      exec = ''
        host="''${1:?Usage: rbb <host> [extra-args...]}"
        shift
        nh os boot . -H "$host" -- --accept-flake-config "$@"
      '';
      description = "Build a NixOS configuration for the next boot";
    };
    up = {
      exec = ''
        target="''${1:?Usage: up <input> [inputs...]}"
        shift
        nix flake update "$target" "$@"
      '';
      description = "Update a selected flake input";
    };
    upp = {
      exec = ''
        nix flake update
      '';
      description = "Update all flake inputs";
    };
    fmt-fix = {
      exec = ''
        nix fmt
      '';
      description = "Format repository files";
    };
    fmt-check = {
      exec = ''
        nix fmt -- --ci
      '';
      description = "Check repository formatting";
    };
    flake-check = {
      exec = ''
        nix flake check --accept-flake-config --print-build-logs
      '';
      description = "Evaluate and test the flake";
    };
    secrets-scan = {
      exec = ''
        gitleaks detect --source . --verbose
      '';
      description = "Scan the repository for leaked secrets";
    };
    ci-check = {
      exec = ''
        fmt-check && flake-check
      '';
      description = "Run formatting and flake checks";
    };
    write-flake = {
      exec = ''
        nix run .#write-flake
      '';
      description = "Regenerate the generated flake";
    };
    repl = {
      exec = ''
        nh os repl
      '';
      description = "Open an interactive NixOS REPL";
    };
    clean = {
      exec = ''
        sudo nix-collect-garbage -d
      '';
      description = "Delete old Nix generations and collect garbage";
    };
    bootstrap-preflight = {
      exec = ''
        host="''${1:?Usage: bootstrap-preflight <host> <target> [args...]}"
        target="''${2:?Usage: bootstrap-preflight <host> <target> [args...]}"
        shift 2
        nix run .#bootstrap -- --host "$host" --target "$target" --preflight "$@"
      '';
      description = "Validate a physical NixOS target without changing it";
    };
    bootstrap = {
      exec = ''
        host="''${1:?Usage: bootstrap <host> <target> [args...]}"
        target="''${2:?Usage: bootstrap <host> <target> [args...]}"
        shift 2
        nix run .#bootstrap -- --host "$host" --target "$target" "$@"
      '';
      description = "Install a physical NixOS target over SSH after preflight and confirmation";
    };
  };

  git-hooks.hooks = {
    format-code = {
      enable = true;
      name = "format code";
      entry = "nix fmt";
      pass_filenames = false;
      stages = [ "pre-commit" ];
    };
    flake-check = {
      enable = true;
      name = "flake check";
      entry = "nix flake check --accept-flake-config --print-build-logs";
      pass_filenames = false;
      stages = [ "pre-push" ];
    };
  };

  enterTest = ''
    echo "Running devenv smoke tests"
    git --version | grep --color=auto "${pkgs.git.version}"
    for cmd in rb rbb up upp fmt-fix fmt-check flake-check secrets-scan ci-check write-flake repl clean bootstrap-preflight bootstrap; do
      command -v "$cmd" >/dev/null
    done
  '';
}
