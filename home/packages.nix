{ pkgs, ... }:

{
  home.packages = with pkgs; [

    # gaming
    modrinth-app # minecraft modding launcher
    jdk25 # java lib for minecraft on nix
    eden # switch emulator
    moonlight-qt # play games streamed from fred's PC (add host: nixos)
    feishin # music player
    nicotine-plus # p2p files
    kdePackages.kate # text editor (KDE)
    localsend # file share

    # adobe clones
    photocraft # photoshop
    vectorcraft # illustrator
    filmcraft # premiere pro
    lightcraft
    # texturecraft
    wordcraft # miscrosoft word
  ];

  programs.chromium = {
    enable = true;
    extensions = [
      { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # uBlock Origin
      { id = "nngceckbapebfimnlniiiahkandclblb"; } # Bitwarden
    ];
  };

  programs.git = {
    enable = true;
    settings = {
      # Software Update commits flake.lock as her (system/updates.nix).
      user.name = "brittmej";
      user.email = "brittmej@users.noreply.github.com";
      merge.conflictstyle = "diff3";
      diff.colorMoved = "default";
      pull.ff = "only";
      push.autoSetupRemote = true;
      init.defaultBranch = "main";
    };
  };
}
