{ __findFile, ... }:
{
  den.aspects.profile.server = {
    description = "Shared server system capabilities";

    includes = [
      <system/locale>
      <system/sshd>
    ];
  };
}
