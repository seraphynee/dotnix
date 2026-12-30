{ __findFile, ... }:
{
  den.aspects.profile.server = {
    description = "Shared server system capabilities";

    nixos.services.openssh.settings.AllowAgentForwarding = "yes";

    includes = [
      <system/locale>
      <system/sshd>
    ];
  };
}
