{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.ghostty = {
    enable = true;
    settings = {
      # Layout & window
      window-padding-x = 15;
      window-padding-y = 8;
      window-decoration = "none";
      window-inherit-working-directory = true;
      gtk-single-instance = true;
      quit-after-last-window-closed = false;
      resize-overlay = "never";

      # Colors: written by Noctalia's ghostty template from the penumbra
      # theme, reloaded live on theme changes.
      theme = "noctalia";

      # Font
      font-family = "JetBrainsMono Nerd Font Mono"; # was set by stylix
      font-size = 11;

      # Cursor
      cursor-style = "bar";
      cursor-style-blink = true;

      # Misc
      scrollback-limit = 10000;
      desktop-notifications = true;
      confirm-close-surface = false;
      bell-features = "audio";
      "keybind" = [
        "alt+v=new_split:right"
        "alt+s=new_split:down"
        "alt+h=goto_split:left"
        "alt+l=goto_split:right"
        "alt+j=goto_split:bottom"
        "alt+k=goto_split:top"
        "alt+n=new_tab"
        "ctrl+shift+r=reload_config"
      ];
    };
  };

  # Home Manager validates the config on change, which fails until Noctalia
  # has written themes/noctalia (e.g. in a niri session, or on first boot).
  # Create an empty placeholder first; Noctalia overwrites it with the colors.
  xdg.configFile."ghostty/config".onChange = lib.mkForce ''
    theme="${config.xdg.configHome}/ghostty/themes/noctalia"
    [ -e "$theme" ] || { mkdir -p "$(dirname "$theme")"; : > "$theme"; }
    ${lib.getExe config.programs.ghostty.package} +validate-config --config-file=${config.xdg.configHome}/ghostty/config
  '';
}
