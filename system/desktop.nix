{ pkgs, username, ... }:
{
  # Umbriel + Noctalia desktop from the penumbra flake: tiled windows, the
  # Noctalia login screen (it follows her theme), Luciole file manager,
  # fonts, icons and the noctalia.cachix.org binary cache.
  programs.penumbra = {
    enable = true;
    users = [ username ];
  };

  # She logs in at the greeter with her password (no autologin), which also
  # unlocks her keyring for saved passwords.

  programs.firefox.enable = true;

  # Phone pairing (was GSConnect under GNOME); opens ports 1714-1764.
  programs.kdeconnect.enable = true;

  # Desktop apps GNOME used to bring.
  environment.systemPackages = with pkgs; [
    ghostty # terminal (Mod+Return)
    loupe # images
    papers # PDFs
    gnome-calculator
    gnome-text-editor
  ];
}
