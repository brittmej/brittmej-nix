{ lib, pkgs, username, ... }:
{
  # Umbriel + Noctalia desktop from the penumbra flake: the Noctalia login
  # screen (it follows her theme) and the noctalia.cachix.org binary cache.
  # Fonts, icons and Luciole come from the brittfred flake. Her settings are
  # in home/programs/{umbriel,noctalia}.nix.
  programs.penumbra = {
    enable = true;
    users = [ username ];
  };

  # She logs in at the greeter with her password (no autologin), which also
  # unlocks her keyring for saved passwords.

  programs.fish.enable = true; # her login shell (adds it to /etc/shells)
  programs.firefox.enable = true; # a second browser; Chromium is the main one

  programs.sandhouse.enable = true; # sandhouse flake

  # Phone pairing (was GSConnect under GNOME); opens ports 1714-1764.
  programs.kdeconnect.enable = true;

  # Screen recording for Noctalia's screen_recorder plugin (Mod+Shift+5).
  programs.gpu-screen-recorder.enable = true;

  # Monitor brightness over DDC/CI (Noctalia's ddcutil backend, Mod+F2/F3).
  # Creates the i2c group she is in.
  hardware.i2c.enable = true;

  # Calendar files open Google Calendar (a Chromium app window, defined in
  # home/programs/noctalia.nix). Right-clicking a day in Noctalia's calendar
  # launches this, which is how events get added.
  # Videos open in Celluloid (hardware decoding: home/programs/celluloid.nix).
  xdg.mime.defaultApplications = {
    "text/calendar" = "google-calendar.desktop";
  }
  // lib.genAttrs [
    "video/mp4"
    "video/x-matroska"
    "video/webm"
    "video/quicktime"
    "video/x-msvideo"
    "video/mpeg"
    "video/ogg"
    "video/x-flv"
    "video/x-ms-wmv"
    "video/3gpp"
    "video/mp2t"
  ] (_: "io.github.celluloid_player.Celluloid.desktop");

  # Chromium's toolbar color follows the penumbra theme: Noctalia renders the
  # BrowserThemeColor policy into this file (home/programs/noctalia.nix), so
  # it must exist and be writable by her. `f` never overwrites the color
  # Noctalia wrote. Chromium shows "managed by your organization" for it.
  systemd.tmpfiles.settings."10-penumbra-chromium" = {
    "/etc/chromium/policies/managed".d = {
      mode = "0755";
      user = "root";
      group = "root";
    };
    "/etc/chromium/policies/managed/penumbra-color.json".f = {
      mode = "0644";
      user = username;
      group = "users";
      argument = "{}";
    };
  };

  # Chromium and Electron apps (Feishin, Modrinth) run natively on Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Desktop apps GNOME used to bring.
  environment.systemPackages = with pkgs; [
    ghostty # terminal (Mod+Return)
    loupe # images
    papers # PDFs
    celluloid # videos (mpv inside)
    gnome-calculator
    gnome-text-editor
  ];
}
