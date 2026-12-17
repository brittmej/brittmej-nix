{ config, ... }:
{
  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      # Menu is hidden; hold Space during boot to show it (and roll back).
      timeout = 0;
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
        editor = false;
      };
    };

    # (systemd initrd is the default and only option since 26.11.)
    initrd = {
      # Fallback storage/USB drivers in case facter.json is missing.
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      # Load NVIDIA early so the splash isn't interrupted by a framebuffer
      # handoff (flicker / black gap) partway through boot.
      kernelModules = [
        "nvidia"
        "nvidia_modeset"
        "nvidia_uvm"
        "nvidia_drm"
      ];
    };

    # Motherboard vendor logo + spinner, like Windows/macOS.
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    # Silent boot
    consoleLogLevel = 0;
    kernelParams = [
      "quiet"
      "splash"
      "loglevel=3"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "rd.systemd.show_status=false"
      "systemd.show_status=false"
      "vt.global_cursor_default=0"
    ];
  };

  # --- GPU: RTX 4060 Ti (Ada) ---
  # Monitor must be plugged into the 4060 Ti, not the motherboard: the
  # Ryzen 7 7700 has an iGPU and plymouth would show up on it instead.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    nvidiaSettings = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # --- CPU: Ryzen 7 7700 ---
  hardware.cpu.amd.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  # Firmware updates (BIOS, peripherals) via `fwupdmgr`, also from GNOME Software.
  services.fwupd.enable = true;
}
