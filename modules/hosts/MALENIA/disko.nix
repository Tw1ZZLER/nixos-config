# Disk layout for MALENIA (microSD via nixos-anywhere + disko)
{inputs, ...}: {
  flake.nixosModules.malenia-disko = {
    imports = [
      inputs.disko.nixosModules.disko
    ];

    disko.devices.disk.main = {
      device = "/dev/mmcblk0";
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            size = "512M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
            };
          };
          root = {
            size = "100%";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
