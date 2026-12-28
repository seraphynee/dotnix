{
  __findFile,
  constants,
  inputs,
  ...
}:
{
  den.hosts.aarch64-darwin.mbp.users.${constants.user.chianyung.username} = { };

  den.aspects.mbp = {
    includes = [
      # <shell/homebrew>
      # <shell/aerospace>
      <shell/rex>

      <system/settings>
      <secrets/sops/mbp>
    ];

    homeManager =
      { pkgs, ... }:
      let
        llmPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        home.packages = [
          pkgs.nil
          pkgs.nh
          llmPackages.antigravity-cli
          llmPackages.antigravity-hub
          llmPackages.herdr-app
        ];
      };

    darwin = {
      # Casks are inactive until <shell/homebrew> is enabled above.
      homebrew.casks = [ "aside" ];
    };
  };
}
