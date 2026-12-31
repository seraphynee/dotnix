{
  flake-file.inputs = {
    # Keep devenv's Nix fork paired with its own pinned dependencies.
    devenv.url = "github:cachix/devenv";

    # Package unavailable in nixpkgs.
    momoi-say.url = "github:haruki-nikaidou/momoisay-rs";

    # Newer package than nixpkgs.
    worktrunk = {
      url = "github:max-sixty/worktrunk";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Post-release and newer source than nixpkgs.
    herdr = {
      url = "github:ogulcancelik/herdr";
      inputs.rust-overlay.follows = "worktrunk/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Source-only inputs for Herdr plugins.
    herdr-automatic-rename = {
      url = "github:qu8n/herdr-automatic-rename";
      flake = false;
    };

    herdr-hunk-diff = {
      url = "github:jhochenbaum/herdr-hunk-diff";
      flake = false;
    };

    herdr-plus = {
      url = "github:cloudmanic/herdr-plus";
      flake = false;
    };

    herdr-worktree-setup = {
      url = "github:tdi/herdr-worktree-setup";
      flake = false;
    };

    herdr-flash = {
      url = "github:youguanxinqing/herdr-flash";
      flake = false;
    };

    herdr-last = {
      url = "github:lmilojevicc/herdr-last";
      flake = false;
    };

    # Newer package than nixpkgs.
    hunk = {
      url = "github:modem-dev/hunk";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.bun2nix.inputs.systems.follows = "systems-linux";
    };

    # Version-pinned packages via nixpkgs-multiverse index.
    # No `inputs.nixpkgs.follows`: multiverse declares `inputs = { }`.
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";

    # Rust (Cargo.lock, no flake.nix): built in modules/shell/vcs.nix.
    jj-waltz = {
      url = "github:EzraCerpac/jj-waltz";
      flake = false;
    };

    # Dedicated package set unavailable in nixpkgs.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Official Linux binary distribution for Delta by Zed (proprietary).
    delta-nix = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Linux graphical client for Rex servers.
    rex-rune.url = "gitlab:frankper/rex-rune";

    # Public agent skills, linked into ~/.agents/skills in modules/shell/ai/instructions.nix.
    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };

    # Package unavailable in nixpkgs.
    workmux = {
      url = "github:raine/workmux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
