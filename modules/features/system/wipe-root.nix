{
  flake.nixosModules.wipe-root = {
    # stage-1 initrd script: Wipe @root subvolume before mounting
    boot.initrd.supportedFilesystems = ["btrfs"];
    boot.initrd.systemd.services.wipe-my-root = {
      description = "Wipe @root Btrfs subvolume on boot";
      wantedBy = ["initrd.target"];

      # Run before systemd attempts to mount /sysroot (the target root filesystem)
      before = ["sysroot.mount"];

      # Depend on device units becoming available
      requires = ["dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2droot.device"];
      after = ["dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2droot.device"];

      unitConfig.DefaultDependencies = "no";
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };

      script = ''
        mkdir -p /tmp/mnt
        # Mount top-level subvolume (subvolid=5) using persistent partition label
        mount /dev/disk/by-partlabel/disk-main-root /tmp/mnt -o subvolid=5

        if [ -e /tmp/mnt/@root ]; then
            mkdir -p /tmp/mnt/@root_old
            timestamp=$(date +%Y-%m-%d_%H:%M:%S)
            mv /tmp/mnt/@root "/tmp/mnt/@root_old/$timestamp"
        fi

        # Recursively delete a Btrfs subvolume and any nested subvolumes inside it
        delete_subvolume_recursively() {
            IFS=$'\n'
            for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                delete_subvolume_recursively "/tmp/mnt/$i"
            done
            btrfs subvolume delete "$1"
        }

        # Remove @root_old snapshots older than 30 days
        if [ -d /tmp/mnt/@root_old ]; then
          for old_root in $(find /tmp/mnt/@root_old -maxdepth 1 -mindepth 1 -mtime +30); do
            delete_subvolume_recursively "$old_root"
          done
        fi

        btrfs subvolume create /tmp/mnt/@root
        umount /tmp/mnt
      '';
    };
  };
}
