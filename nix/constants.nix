{
  _module.args.constants = {
    cursor = {
      package = pkgs: pkgs.capitaine-cursors;
      theme = "capitaine-cursors";
      size = 24;
    };

    user = {
      chianyung = {
        username = "chianyung";
        gitUser = "chianyungcode";
        email = "cnytechcode@gmail.com";
      };
      seraphynee = {
        username = "seraphynee";
        gitUser = "seraphynee";
        email = "seraphyne31@gmail.com";
      };
      micha = {
        username = "micha";
        gitUser = null;
        email = null;
      };
      admin = {
        username = "admin";
        gitUser = null;
        email = null;
      };
    };
    hosts = {
      acerus.systemDisk = "/dev/disk/by-id/nvme-eui.e8238fa6bf530001001b448b47e55428";
      esquire.systemDisk = "/dev/disk/by-id/nvme-eui.002538ba11b6cb55";
    };
  };
}
