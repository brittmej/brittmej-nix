{ pkgs, ... }:

# Noctalia shell (bar, dock, launcher, notifications, lock screen, wallpaper
# and desktop widgets) and penumbra, which switches themes at runtime.
#
# The shared base settings come from the brittfred flake. Palette, bar, dock
# layout, desktop widgets, wallpaper, font and the Umbriel window look come
# from the current theme (github.com/alfredricker/brittfred-themes, pulled
# hourly into ~/.local/share/penumbra, so new themes need no rebuild):
#   penumbra list                 themes (or Mod+Shift+T for the picker)
#   penumbra apply cupertino      switch
#   penumbra set frame mac        change one piece
#   penumbra current              what is applied
# Settings-GUI changes (Mod+Comma) go to ~/.local/state/noctalia/settings.toml
# and win over everything until the next theme change.
# Reference: https://docs.noctalia.dev/noctalia/
{
  programs.penumbra = {
    enable = true;
    defaultTheme = "cupertino"; # menu bar + dock, traffic-light title bars
    # ghostty.nix sets `theme = noctalia`, which this template writes.
    extraTemplates = [ "ghostty" ];
  };

  programs.noctalia.settings = {
    weather.unit = "imperial"; # metric | imperial
    location.auto_locate = true; # NYC <-> LA: weather and sunrise follow her

    # The theme owns the dock's look; the pinned apps are hers.
    dock.pinned = [
      "chromium-browser"
      "dev.noctalia.luciole"
      "feishin"
      "sandhouse"
      "software-update"
    ];

    # Chromium's toolbar color: the BrowserThemeColor policy, set to the
    # theme's surface color (the file is made writable in
    # system/desktop.nix). A running Chromium is told to re-read its policies.
    theme.templates.user.chromium = {
      input_path = "${pkgs.writeText "chromium-color.json" ''
        { "BrowserThemeColor": "{{ colors.surface.default.hex }}" }
      ''}";
      output_path = "/etc/chromium/policies/managed/penumbra-color.json";
      post_hook = "pgrep -x -u \"$USER\" chromium >/dev/null && timeout -k 1 5 chromium --refresh-platform-policy --no-startup-window >/dev/null 2>&1 || true";
    };

    # The monitor's brightness is set over DDC (Mod+F2 / Mod+F3; i2c is
    # enabled in system/desktop.nix).
    brightness.enable_ddcutil = true;

    # Control center tiles (Home shows up to 6): the defaults, with the
    # screen recorder in place of the power profile.
    control_center.shortcuts = map (type: { inherit type; }) [
      "wifi"
      "bluetooth"
      "caffeine"
      "nightlight"
      "notification"
      "screen_recorder"
    ];

    # Plugins install themselves from their catalog when enabled. Merged
    # with penumbra's own entry (penumbra/picker). Once she toggles plugins
    # in the Settings GUI, its list in ~/.local/state/noctalia/settings.toml
    # wins over this one: then also run `noctalia msg plugins enable <id>`.
    #   noctalia/bitwarden: `/bw` in the launcher searches the vault.
    #   noctalia/screen_recorder: control-center tile or Mod+Shift+5.
    #   dmopp/nixos-updates: Software Update (below).
    plugins.enabled = [
      "noctalia/bitwarden"
      "noctalia/screen_recorder"
      "dmopp/nixos-updates"
    ];

    # Software Update: lists what an update would bring (package versions,
    # flake inputs), checked every 6 hours without touching flake.lock. Its
    # Update button runs `nixos-update` (system/updates.nix) in a terminal.
    plugin_settings."dmopp/nixos-updates" = {
      flake_dir = "/etc/nixos";
      nixos_configuration = "brittmej";
      update_command = "nixos-update";
      terminal = "ghostty --class=dev.brittmej.update -e"; # floats (umbriel.nix)
      check_flatpak = false;
    };
  };

  # Dock / launcher icon that opens the full update list.
  xdg.desktopEntries.software-update = {
    name = "Software Update";
    genericName = "Update the system";
    exec = "noctalia msg panel-toggle dmopp/nixos-updates:details";
    icon = "system-software-update";
    categories = [
      "System"
      "Settings"
    ];
  };

  # Calendar: events come from Google (account added once in Noctalia
  # Settings -> Calendar -> Accounts; Noctalia only reads them). Right-clicking
  # a day in the control center's calendar opens this app (the text/calendar
  # handler, system/desktop.nix) to add or edit events.
  xdg.desktopEntries.google-calendar = {
    name = "Google Calendar";
    genericName = "Calendar";
    exec = "chromium --app=https://calendar.google.com/calendar/r";
    icon = "x-office-calendar";
    categories = [
      "Office"
      "Calendar"
    ];
    mimeType = [ "text/calendar" ];
  };

  # Bitwarden plugin: the CLI it drives, and wtype for its Autotype button.
  home.packages = with pkgs; [
    bitwarden-cli
    wtype
  ];
}
