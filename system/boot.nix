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
    open = true; # Ada supports (and NVIDIA recommends) the open kernel module
    modesetting.enable = true;
    # Save VRAM to disk across suspend, so the desktop comes back intact
    # instead of garbled or black on Wayland.
    powerManagement.enable = true;
    nvidiaSettings = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # --- CPU: Ryzen 7 7700 / board: Gigabyte A620I AX ---
  # Everything else on the board (Realtek 2.5GbE, AMD RZ616 = MediaTek
  # MT7922 Wi-Fi 6E + Bluetooth, Realtek audio, USB) uses in-kernel drivers
  # and redistributable firmware, picked up by facter.json. The MT7922 had a
  # Wi-Fi TX regression on fred's machine after a kernel bump (see fred's
  # NOTES.md); if Wi-Fi connects but passes no traffic after an update, boot
  # the previous generation.
  hardware.cpu.amd.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  # Firmware updates (peripherals; Gigabyte BIOS updates go through Q-Flash) via `fwupdmgr`.
  services.fwupd.enable = true;
}
