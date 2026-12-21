{ ... }:

# Luciole file manager (Mod+E). Colours, corners and font follow the penumbra
# theme; these preferences are merged on top. Penumbra owns
# ~/.config/luciole/config.toml, so set them here, not in programs.luciole.
# Window width is in umbriel.nix. Keys: Luciole's docs/user/configuration.md.
{
  programs.penumbra.luciole.settings.browser = {
    # Only the background is see-through; text and icons stay solid.
    background_opacity = 0.88;
  };
}
