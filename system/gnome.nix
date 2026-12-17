{ pkgs, username, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Boot straight to her desktop.
  services.displayManager.autoLogin = {
    enable = true;
    user = username;
  };
  # Known GNOME autologin race: GDM and getty both grab tty1.
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    epiphany # Firefox instead
  ];

  programs.firefox.enable = true;

  # GSConnect (phone pairing): installs the extension and opens ports 1714-1764.
  programs.kdeconnect = {
    enable = true;
    package = pkgs.gnomeExtensions.gsconnect;
  };

  fonts.packages = with pkgs; [
    inter
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];
}
