{
  __findFile,
  constants,
  lib,
  paths,
  ...
}:
{
  # Map explicitly selected paths under dots/config to the same XDG paths.
  _module.args.xdgSources =
    files:
    lib.genAttrs files (file: {
      source = paths.dots + "/config/${file}";
    });

  # Keep the installation and daily systems identical except for the bootloader.
  _module.args.mkWorkstation =
    {
      name,
      includes,
      nixos,
    }:
    let
      host.users.${constants.user.seraphynee.username} = { };
      aspect = bootloader: {
        inherit nixos;
        includes = [
          <disko/btrfs-luks>
          bootloader
          <system/impermanence>
          <profile/workstation>
        ]
        ++ includes;
      };
    in
    {
      hosts.x86_64-linux = {
        ${name} = host;
        "${name}-installer" = host;
      };
      aspects = {
        ${name} = aspect <system/bootloader/lanzaboote>;
        "${name}-installer" = aspect <system/bootloader/systemd-boot>;
      };
    };
}
