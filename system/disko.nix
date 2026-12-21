# Disk layout, applied by nixos-anywhere at install time.
# CHECK the device before installing: boot the installer, run `lsblk`, and
# prefer a stable /dev/disk/by-id/... path over /dev/nvme0n1.
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-ADATA_LEGEND_800_GOLD_2N392L225AYE";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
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
}
