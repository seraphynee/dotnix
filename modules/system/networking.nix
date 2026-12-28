{
  den.aspects.system.networking = {
    nixos = {
      networking = {
        networkmanager.enable = true;
        nameservers = [
          "1.1.1.1" # Cloudflare
          "8.8.8.8" # Google
        ];
      };
    };
  };

  den.aspects.system.ssh = {
    nixos = { };
    homeManager = import ../../lib/shell/ssh-bookmarks.nix;
  };

  den.aspects.system.sshd = {
    nixos = {
      services.sshd.enable = true;
      services.openssh = {
        enable = true;
        settings = {
          AllowAgentForwarding = "yes";
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };
    };

    forward-ports.nixos = {
      virtualisation.vmVariant.virtualisation.forwardPorts = [
        {
          host.port = 2222;
          guest.port = 22;
        }
      ];
    };
  };
}
