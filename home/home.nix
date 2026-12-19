{ inputs, username, ... }:
{
  imports = [ ./desktop.nix ./nix-gui/home-manager.nix ]; # desktop.nix replaces gnome.nix

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  programs.nix-gui = {
    enable = true;
    displayName = "Britt";
    accent = "#6c2454";
    host = username;
    systemSource = inputs.self.outPath;
    updateInputs = [ "nixpkgs" "home-manager" ];
    # Enable after setting up Git identity, SSH access and the GitHub host key.
    # publish = { remote = "git@github.com:brittmej/brittmej-nix.git"; branch = "main"; };
  };

  programs.home-manager.enable = true;
}
