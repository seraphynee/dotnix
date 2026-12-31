{ inputs, paths, ... }:
let
  mkMcpServers = import (paths.root + "/lib/shell/ai/mcp.nix");
  inherit (import (paths.root + "/lib/shell/ai/codex.nix") { inherit mkMcpServers; }) mkCodexConfig;
  inherit (import (paths.root + "/lib/shell/ai/grok.nix") { inherit mkMcpServers; }) mkGrokConfig;
  inherit (import (paths.root + "/lib/shell/ai/opencode.nix") { inherit mkMcpServers; })
    mkOpencodeConfig
    ;
  inherit (import (paths.root + "/lib/shell/ai/pi.nix") { inherit mkMcpServers; })
    mkPiConfig
    mkPiMcpConfig
    ;
  inherit (import (paths.root + "/lib/shell/ai/cursor.nix") { inherit mkMcpServers; })
    mkCursorCliConfig
    mkCursorMcpConfig
    ;
  # OpenCode v2 ships its binary as `opencode2`; expose it as `opencode` too so
  # existing callers (oct alias, sesh, nvim plugins) keep working.
  mkOpencode2 =
    pkgs: llmPackages:
    pkgs.symlinkJoin {
      name = "opencode2-with-opencode-alias";
      paths = [ llmPackages.opencode2 ];
      postBuild = "ln -s opencode2 $out/bin/opencode";
    };
  # git-delta already claims `delta` on PATH (used as Git's pager), so expose
  # Zed's Delta CLI as `zed-delta` while keeping its desktop entry and icons
  # (whose Exec line references the original store path).
  mkZedDelta =
    pkgs: deltaPkg:
    pkgs.runCommand "zed-delta-${deltaPkg.version}"
      {
        meta = deltaPkg.meta // {
          mainProgram = "zed-delta";
        };
      }
      ''
        mkdir -p "$out/bin" "$out/share"
        ln -s "${deltaPkg}/bin/delta" "$out/bin/zed-delta"
        if [ -e "${deltaPkg}/bin/delta-app" ]; then
          ln -s "${deltaPkg}/bin/delta-app" "$out/bin/delta-app"
        fi
        for dir in "${deltaPkg}"/share/*; do
          ln -s "$dir" "$out/share/$(basename "$dir")"
        done
      '';
in
{
  den.aspects.shell."llm-agents" =
    { user, ... }:
    {
      homeManager =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;

          privateTemplate = file: content: {
            inherit content;
            path = "${config.home.homeDirectory}/${file}";
            mode = "0600";
          };

          codexConfig = mkCodexConfig {
            inherit config isDarwin isLinux;
            username = user.userName;
          };

          opencodeConfig = mkOpencodeConfig config;
          grokConfig = mkGrokConfig config;
          piConfig = mkPiConfig;
          cursorCliConfig = mkCursorCliConfig;
          cursorMcpConfig = mkCursorMcpConfig config;
          piMcpConfig = mkPiMcpConfig config;
          octFishCommand = "env OPENCODE_CONFIG_DIR=$HOME/.config/opencode-thinking opencode";
          octZshCommand = "OPENCODE_CONFIG_DIR=$HOME/.config/opencode-thinking opencode";
        in
        {
          sops.templates = {
            "codex-config.toml" = privateTemplate ".codex/config.toml" codexConfig;
            "grok-config.toml" = privateTemplate ".grok/config.toml" grokConfig;
            "opencode-config.json" = privateTemplate ".config/opencode/opencode.json" opencodeConfig;
            "opencode-thinking-config.json" =
              privateTemplate ".config/opencode-thinking/opencode.json" opencodeConfig;
            "cursor-mcp.json" = privateTemplate ".cursor/mcp.json" cursorMcpConfig;
            "pi-mcp.json" = privateTemplate ".config/pi/mcp.json" piMcpConfig;
          };

          home.file.".cursor/cli-config.json".text = cursorCliConfig;

          # On Darwin only the desktop apps come from Nix until mbp migrates off Homebrew.
          home.packages =
            let
              llmPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
            in
            lib.optionals isDarwin [
              llmPackages.antigravity-cli
              llmPackages.antigravity-hub
              llmPackages.chatgpt
              llmPackages.herdr-app
              llmPackages.opencode2-desktop
              llmPackages.orca
            ];

          xdg.configFile."opencode-thinking" = {
            source = paths.dots + "/config/opencode-thinking";
            recursive = true;
          };

          # PI_CODING_AGENT_DIR relocates global agent config from ~/.pi/agent.
          home.sessionVariables.PI_CODING_AGENT_DIR = "${config.xdg.configHome}/pi";

          xdg.configFile."pi/settings.json".text = piConfig;

          programs = {
            fish.shellAliases = {
              oct = octFishCommand;
            };

            zsh.shellAliases = {
              oct = octZshCommand;
            };
          };
        };

      nixos =
        { pkgs, ... }:
        let
          llmPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
          zedDelta = mkZedDelta pkgs inputs.delta-nix.packages.${pkgs.stdenv.hostPlatform.system}.delta;
          # Seed Zig's cache from Ghostty's mirror to avoid Codeberg Git negotiation
          # in translate_c. Keep rex-rune's hash for the complete dependency set.
          aro = pkgs.fetchzip {
            name = "aro";
            url = "https://deps.files.ghostty.org/aro-d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz";
            hash = "sha256-hGxCOwFcqc+1V55j/4rmvMlwvISRHFwA5eK5CHrLaA8=";
          };
          rexRune = inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default.override (
            { pkgs, ... }:
            {
              pkgs = pkgs // {
                zig.fetchDeps.override =
                  compiler: args:
                  (pkgs.zig.fetchDeps.override compiler args).overrideAttrs {
                    postUnpack = "zig fetch ${aro}";
                  };
              };
            }
          );
        in
        {
          environment.systemPackages = [
            zedDelta
            llmPackages.antigravity-cli
            llmPackages.antigravity-hub
            llmPackages.herdr-app
            rexRune
            # Avoid XWayland upscaling on fractionally scaled displays.
            (llmPackages.chatgpt.override {
              commandLineArgs = "--ozone-platform=wayland";
            })
            llmPackages.codex
            # Also provides the cursor-agent launcher.
            llmPackages.grok
            (mkOpencode2 pkgs llmPackages)
            llmPackages.opencode2-desktop
            llmPackages.orca
            llmPackages.pi
            pkgs.bubblewrap
          ];

          # Codex currently probes for a system bubblewrap at /usr/bin/bwrap.
          # NixOS exposes it in the system profile instead, so provide the path
          # Codex expects to avoid the vendored bubblewrap fallback warning.
          systemd.tmpfiles.rules = [
            "L+ /usr/bin/bwrap - - - - ${pkgs.bubblewrap}/bin/bwrap"
          ];
        };
    };
}
