# Her Umbriel + Noctalia desktop. The shared base (binds, media keys,
# workspaces) comes from the brittfred flake; the look comes from the theme
# she picks:
#   penumbra list / penumbra apply <theme> / penumbra set <component> <id>
# Themes live in github.com/alfredricker/brittfred-themes and are pulled
# hourly into ~/.local/share/penumbra/themes, so new ones need no rebuild.
{ ... }:
{
  programs.penumbra = {
    enable = true;
    defaultTheme = "cupertino"; # menu bar + dock, traffic-light title bars
  };

  programs.umbriel.settings = {
    # Tiling: each new window splits the focused one. Mod+R flips the split,
    # Mod+V floats a window, Mod+F maximizes it.
    layout.mode = "dwindle";

    keybinds."Mod+B" = "spawn firefox";
  };

  programs.noctalia.settings = {
    dock.pinned = [
      "firefox"
      "dev.noctalia.luciole"
      "io.github.alfredricker.NixGui"
    ];
    location.auto_locate = true; # NYC <-> LA: weather and sunrise follow her
  };
}
