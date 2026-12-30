{
  lib,
  inputs,
  paths,
  ...
}:
let
  inherit (import (paths.root + "/lib/secrets/sops/builders.nix") { inherit lib inputs paths; })
    mkHomeManagerSops
    sharedSopsFile
    ;
in
{
  den.aspects.secrets.sops = {
    homeManager =
      { config, ... }:
      let
        wakatimeHome = "${config.xdg.configHome}/wakatime";
      in
      mkHomeManagerSops {
        defaultSopsFile = sharedSopsFile;
        secrets = {
          "espanso/email.yaml" = { };
          "llm/context7_apikey" = {
            key = "keys/api/context7";
          };
          "llm/openrouter_apikey" = {
            key = "keys/api/openrouter";
          };
          "productivity/wakatime_apikey" = {
            key = "keys/api/wakatime";
            mode = "0600";
          };
          "llm/ticktick_apikey" = {
            key = "keys/api/ticktick";
          };
          "llm/exa_apikey" = {
            key = "keys/api/exa";
          };
          "llm/linear_apikey" = {
            key = "keys/api/linear";
          };
          "llm/tavily_apikey" = {
            key = "keys/api/tavily";
          };
        };
        extraConfig = {
          home.sessionVariables = {
            SOPS_AGE_KEY_FILE = "$HOME/.local/share/ages/keys.txt";
            WAKATIME_HOME = wakatimeHome;
          };
          sops.templates."wakatime.cfg" = {
            path = "${wakatimeHome}/.wakatime.cfg";
            mode = "0600";
            content = ''
              [settings]
              api_key = ${config.sops.placeholder."productivity/wakatime_apikey"}
            '';
          };
        };
      } { inherit config; };

  };
}
