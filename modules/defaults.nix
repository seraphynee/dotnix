{
  __findFile,
  den,
  inputs,
  lib,
  ...
}:
{
  den.default = {
    includes = [
      <den/define-user>
      <den/hostname>
    ];

    darwin = { host, ... }: {
      networking = {
        localHostName = host.hostName;
        computerName = host.hostName;
      };

      system.stateVersion = 6;

      home-manager.backupFileExtension = "backup";
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };

    nixos =
      { pkgs, ... }:
      {
        system.stateVersion = "25.11";

        # The SOPS CLI is required both for day-to-day secret management and by
        # the repository's bootstrap workflow. Keep it in the base NixOS
        # profile so every NixOS host, including installer variants, gets it.
        environment.systemPackages = [ pkgs.sops ];

        imports = [
          inputs.nix-index-database.nixosModules.nix-index
          inputs.disko.nixosModules.disko
        ];

        nixpkgs.config.allowUnfree = true;
        programs.nix-index-database.comma.enable = true;
        programs.nix-ld.enable = true;

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
        };

        nix = {
          settings = {
            warn-dirty = false;
            extra-system-features = [ "recursive-nix" ];
            experimental-features = [
              "nix-command"
              "flakes"
              "pipe-operators"
              "recursive-nix"
            ];
            trusted-users = [
              "root"
              "@wheel"
            ];
            substituters = [
              "https://cache.nixos.org/"
              "https://nix-community.cachix.org"
              "https://cache.numtide.com"
              "https://handy-computer.cachix.org"
            ];
            trusted-public-keys = [
              "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
              "handy-computer.cachix.org-1:Sihzctn6DC0CJM5QeL+9nBEL3CL8c33m777C+eIv748="
            ];
          };
        };
      };

    homeManager =
      { config, pkgs, ... }:
      {
        home.stateVersion = "26.11";
        imports = [ inputs.nix-index-database.homeModules.nix-index ];
        systemd.user.startServices = "sd-switch";

        # Development diagnostics and formatting tools shared by every host.
        home.packages = with pkgs; [
          # LSPs, formatters, and linters
          # dprint # Language-agnostic formatter
          harper
          lychee
          treefmt

          # Text
          codespell
          typos # The Nix package for the typos-cli command.

          # JavaScript and TypeScript
          biome
          eslint
          prettier

          # Go
          gopls

          # Python
          ruff

          # Lua
          lua-language-server
          luarocks
          stylua

          # Shell
          shellcheck
          shfmt

          # Nix
          nixfmt

          # Markdown
          markdownlint-cli2
          markdown-oxide
          pandoc

          # TOML
          taplo
          # tombi # TOML formatter and linter

          # YAML
          yamlfmt
          yamllint
        ];

        # Keep pre-26.05 behavior and silence the Home Manager transition warning.
        programs.zsh.dotDir = config.home.homeDirectory;
      };
  };

  # Hosts accept system modules from their users, and users accept
  # Home Manager modules from their host.
  den.schema.host.includes = [ den.batteries.user-aspects ];
  den.schema.user = {
    classes = lib.mkDefault [ "homeManager" ];
    includes = [ den.batteries.host-aspects ];
  };
}
