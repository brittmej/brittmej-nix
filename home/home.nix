{ username, ... }:
{
  imports = [
    ./packages.nix
    ./programs/umbriel.nix # compositor: binds, window rules
    ./programs/noctalia.nix # shell, theme, plugins, Software Update
    ./programs/luciole.nix
    ./programs/ghostty.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/bottom.nix
    ./programs/celluloid.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
