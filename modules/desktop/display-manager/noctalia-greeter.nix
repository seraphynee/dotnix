{ inputs, constants, ... }:
{
  den.aspects.desktop.noctalia-greeter.nixos =
    { pkgs, ... }:
    {
      imports = [ inputs.noctalia-greeter.nixosModules.default ];

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          cursor = {
            inherit (constants.cursor) theme size;
            path = "${constants.cursor.package pkgs}/share/icons";
          };
          keyboard.layout = "us";
        };
      };

      security.pam.services.greetd.enableGnomeKeyring = true;
    };
}
