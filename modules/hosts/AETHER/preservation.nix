# Preservation configuration for AETHER
# Explode root on every boot!
# credit: https://www.youtube.com/watch?v=ZKBSWS7OOb4
# credit: https://www.vimjoyer.com/vid89-impermanent
{inputs, ...}: {
  flake.nixosModules.AETHER = {
    imports = [
      inputs.preservation.nixosModules.default
    ];

    # preservation bind-mounts /etc/machine-id in the initrd. That makes
    # ConditionPathIsMountPoint= true, so systemd-machine-id-commit.service
    # runs `systemd-machine-id-setup --commit`. --commit only accepts a
    # tmpfs mount and exits 1 on this btrfs bind ("not on a temporary file
    # system"), which fails switch-to-configuration. The id is already on
    # disk; there is nothing to commit.
    systemd.suppressedSystemUnits = ["systemd-machine-id-commit.service"];

    # guarantee /persist is mounted in stage-1 initrd
    fileSystems."/persist".neededForBoot = true;

    preservation = {
      enable = true;

      # persistent files and directories
      preserveAt."/persist" = {
        directories = [
          "/var/log"
          {
            directory = "/var/lib/nixos";
            inInitrd = true;
          }
          "/var/lib/systemd/coredump"
          "/var/lib/systemd/timers"
          "/var/lib/displaymanager"
          {
            directory = "/var/lib/colord";
            user = "colord";
            group = "colord";
            mode = "u=rwx,g=rx,o=";
          }

          # sound system configurations
          "/var/lib/pipewire"
          "/var/lib/alsa"

          # printing and printers and stuff
          "/var/lib/cups"

          # wifi / bluetooth credentials
          "/etc/NetworkManager/system-connections"
          "/var/lib/bluetooth"

          # containers / vms
          "/var/lib/docker"
          "/var/lib/containers"
          "/var/lib/libvirt"

          # tailscale authentication stuff
          "/var/lib/tailscale"
          "/var/lib/wireguard"

          # flatpak
          "/var/lib/flatpak"
        ];
        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
            how = "symlink";
            createLinkTarget = true;
          }
          {
            file = "/etc/nix/id_rsa";
            parent = {
              mode = "u=rwx,g=,o=";
            };
          }
          {
            file = "/var/lib/systemd/random-seed";
            # create a symlink on the volatile volume
            how = "symlink";
            # prepare the preservation early during startup
            inInitrd = true;
          }
          {
            file = "/etc/ssh/ssh_host_rsa_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_rsa_key.pub";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ed25519_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ed25519_key.pub";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ecdsa_nistp384_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ecdsa_nistp384_key.pub";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub";
            how = "symlink";
            configureParent = true;
          }
        ];
      };
    };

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
