{ __findFile, ... }:
{
  den.aspects.profile.workstation = {
    description = "Shared workstation system, desktop, application, and service capabilities";

    nixos =
      { config, ... }:
      {
        services.openssh = {
          openFirewall = false;
          settings.AllowAgentForwarding = "no";
        };
        networking.firewall.interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts =
          config.services.openssh.ports;
      };

    includes = [
      <system/audio>
      <system/fonts>
      <system/locale>
      <system/networking>
      <system/settings>
      <system/ssh>
      <system/sshd>
      <system/xdg>

      <desktop/wm/mango>
      <desktop/qs/noctalia>

      <apps/capacities>
      <apps/chromium>
      <apps/discord>
      <apps/firefox>
      <apps/ghostty>
      <apps/handy>
      <apps/wezterm>
      <apps/zed>
      <apps/zen>

      <services/kanata>
      <services/tailscale>
    ];
  };
}
