{
  __findFile,
  constants,
  mkWorkstation,
  ...
}:
{
  den = mkWorkstation {
    name = "esquire";
    includes = [
      <system/nvidia>
      <system/podman>
      <secrets/sops/esquire>
    ];

    nixos =
      { lib, ... }:
      {
        boot.initrd.availableKernelModules = [
          "nvme"
          "ahci"
          "xhci_pci"
          "usbhid"
          "usb_storage"
          "sd_mod"
          "sr_mod"
        ];

        disko.devices.disk.btrfs.device = lib.mkForce constants.hosts.esquire.systemDisk;
      };
  };
}
