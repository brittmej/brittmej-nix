{
  lib,
  pkgs,
  username,
  ...
}:
{
  imports = [
    ./boot.nix
    ./disko.nix
    ./desktop.nix # Umbriel + Noctalia
    ./navidrome.nix
    ./updates.nix # Software Update / `nixos-update`
  ];

  # Hardware detection. Generated at install time by:
  #   nixos-anywhere --generate-hardware-config nixos-facter ./facter.json ...
  hardware.facter.reportPath = lib.mkIf (builtins.pathExists ../facter.json) ../facter.json;

  # --- NIX ---
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "root" ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nix.optimise.automatic = true;
  nixpkgs.config.allowUnfree = true;

  # --- REMOTE ADMIN ---
  # Updates are pushed from fred's machine over the tailnet:
  #   nixos-rebuild switch --flake .#brittmej --target-host root@brittmej
  services.tailscale.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIME9Bmh6fg68kew2hciqg+gKIqhw0/vBB76i7UQlkAIE fred" # fred
  ];

  # --- PROGRAMS ---
  # necessary for minecraft
  programs.nix-ld.enable = true;

  # --- NETWORKING ---
  networking.hostName = "brittmej";
  networking.networkmanager.enable = true;

  # --- LOCALE / TIME ---
  time.timeZone = lib.mkDefault "America/Los_Angeles";
  services.automatic-timezoned.enable = true;
  i18n.defaultLocale = "en_US.UTF-8";
  services.xserver.xkb.layout = "us";

  # --- HARDWARE / SERVICES ---
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };
  services.printing.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.fstrim.enable = true;
  zramSwap.enable = true;

  # --- USER ---
  users.users.${username} = {
    isNormalUser = true;
    description = username; # display name on the login/user menu
    extraGroups = [
      "networkmanager"
      "wheel" # sudo, needed to install updates
      "audio"
      "i2c" # monitor brightness (desktop.nix)
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIME9Bmh6fg68kew2hciqg+gKIqhw0/vBB76i7UQlkAIE fred"
    ];
    shell = pkgs.fish;
    # Only needed for admin prompts (e.g. adding a printer); she can change it
    # in Settings → System → Users.
    initialPassword = "changeme";
  };

  environment.systemPackages = with pkgs; [
    git
    pciutils
    usbutils
  ];

  # Version of NixOS first installed on this machine. Never change it.
  system.stateVersion = "26.11";
}
