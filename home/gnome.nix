# macOS-feel GNOME, loosely based on github.com/fozzoi/gnome-dots:
# stock Adwaita (light) with a plum accent, bottom dock, blur.
{ pkgs, lib, ... }:
let
  inherit (lib.hm.gvariant) mkUint32;

  accent = "#6c2454"; # plum, from gnome-dots

  extensions = with pkgs.gnomeExtensions; [
    dash-to-dock
    blur-my-shell
    clipboard-indicator
    gsconnect
    medialine
    logo-menu # Apple-menu-style corner menu
    rounded-window-corners-reborn
  ];

  accentCss = ''
    @define-color accent_color ${accent};
    @define-color accent_bg_color ${accent};
    @define-color accent_fg_color #ffffff;
  '';
in
{
  programs.gnome-shell = {
    enable = true;
    extensions = map (package: { inherit package; }) extensions;
  };

  home.packages = [ pkgs.whitesur-icon-theme ];

  # Custom accent for GTK3 and GTK4/libadwaita apps (gnome-dots does this via
  # the ChromaLeon extension, which isn't in nixpkgs).
  xdg.configFile."gtk-4.0/gtk.css".text = accentCss;
  xdg.configFile."gtk-3.0/gtk.css".text = accentCss;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "default"; # light, like gnome-dots
      accent-color = "pink"; # nearest built-in accent, for the shell itself
      icon-theme = "WhiteSur";
      font-name = "Inter 11";
      document-font-name = "Inter 11";
      clock-format = "12h";
      clock-show-weekday = true;
      enable-hot-corners = false; # no surprise overview from bumping the corner
    };

    "org/gnome/desktop/background" = {
      picture-uri = "file://${./dawn.svg}";
      picture-uri-dark = "file://${./dawn.svg}";
      picture-options = "zoom";
    };

    # Mac-style window buttons on the left.
    "org/gnome/desktop/wm/preferences" = {
      button-layout = "close,minimize,maximize:";
      titlebar-font = "Inter Bold 11";
    };

    # She logs in automatically, so a lock screen would only ask for a
    # password she never otherwise types.
    "org/gnome/desktop/screensaver".lock-enabled = false;
    "org/gnome/desktop/session".idle-delay = mkUint32 900;

    "org/gnome/shell" = {
      favorite-apps = [
        "firefox.desktop"
        "org.gnome.Nautilus.desktop"
        "org.gnome.Calendar.desktop"
        "io.github.alfredricker.NixGui.desktop"
        "org.gnome.Settings.desktop"
      ];
    };

    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-position = "BOTTOM";
      dock-fixed = false;
      intellihide = true;
      intellihide-mode = "ALL_WINDOWS"; # hide only when a window overlaps
      extend-height = false;
      dash-max-icon-size = 48;
      show-apps-at-top = true; # "Launchpad" button on the left end
      show-trash = true;
      show-mounts = false;
      click-action = "minimize-or-previews";
      scroll-action = "cycle-windows";
      running-indicator-style = "DOTS";
      transparency-mode = "DYNAMIC";
      custom-theme-shrink = true;
      apply-custom-theme = false;
    };

    "org/gnome/shell/extensions/blur-my-shell/panel".blur = true;
    "org/gnome/shell/extensions/blur-my-shell/dash-to-dock".blur = true;
  };
}
