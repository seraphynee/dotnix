{ __findFile, ... }:
{
  den.aspects.feature.development = {
    description = "Shared interactive development environment";

    includes = [
      <shell/packages/dev>
      <shell/nix-tools>

      <shell/ai>
      <shell/bash>
      <shell/env>
      <shell/fish>
      <shell/lazygit>
      <shell/neovim>
      <shell/nh>
      <shell/starship>
      <shell/tmux>
      <shell/utils>

      <system/virt>
    ];
  };
}
