{ pkgs, ... }:

# Umbriel compositor: her binds, layout and window rules. The shared base
# comes from the brittfred flake (brittfred-themes/nix/home.nix): Noctalia
# binds, Mod+F maximize, Mod+E files, media keys, Mod+1..9 workspaces. The
# window look (borders, title bars, blur, animations) comes from the frame
# penumbra renders (programs.penumbra.frame in noctalia.nix), so neither is
# set here.
# Written to ~/.config/umbriel/config.toml; changes apply live on save.
# Reference: https://docs.noctalia.dev/umbriel/
# List windows (to find app ids for rules) with `umbriel windows`.
let
  noctalia = cmd: "spawn noctalia msg ${cmd}";

  # Mod+Shift+4: drag a rectangle; saved to ~/Pictures/Screenshots and copied.
  screenshot = pkgs.writeShellScriptBin "screenshot" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

    ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" "$file" || exit 0

    ${pkgs.wl-clipboard}/bin/wl-copy < "$file"
    ${pkgs.libnotify}/bin/notify-send "Screenshot saved" "$file"
  '';
in
{
  home.packages = [ screenshot ];

  programs.umbriel.settings = {
    # Free-floating, overlapping windows like macOS (the base tiles). Drag a
    # window to a screen edge or corner to snap it to that half or quarter.
    layout.mode = "stacking";

    # Top-left hot corner opens the workspace overview.
    hot_corners.top_left = {
      enabled = true;
      delay_ms = 500;
      action = "overview-open";
    };

    # Merged over the base binds; same key here wins.
    keybinds = {
      "Mod+B" = "spawn chromium";
      "Mod+M" = "spawn feishin";
      "Mod+T" = "spawn ghostty -e btm"; # task manager
      "Mod+Shift+4" = "spawn screenshot"; # select an area; saved + copied
      # Start/stop a screen recording (Noctalia's screen_recorder plugin)
      "Mod+Shift+5" = noctalia "plugin noctalia/screen_recorder:service all toggle";
      "Mod+U" = noctalia "panel-toggle dmopp/nixos-updates:details"; # Software Update

      # Monitor brightness over DDC (Noctalia's ddcutil backend)
      "Mod+F2" = noctalia "brightness-up 10";
      "Mod+F3" = noctalia "brightness-down 10";
    };

    # Added after the base and frame rules; later rules override earlier ones.
    window_rule = [
      # Every window: slightly see-through, frosted behind.
      {
        blur = true;
        opacity = 0.92;
      }
      {
        # Luciole fades only its own background (luciole.nix), keeping text
        # and icons solid.
        match.app_id = "^dev\\.noctalia\\.luciole$";
        opacity = 1.0;
      }
      {
        match.app_id = "^com\\.mitchellh\\.ghostty$";
        opacity = 0.88;
      }
      {
        # The terminal Software Update runs in (noctalia.nix) floats.
        match.app_id = "^dev\\.brittmej\\.update$";
        default_floating = true;
        default_floating_size_px = {
          width = 900;
          height = 560;
        };
      }
    ];
  };
}
