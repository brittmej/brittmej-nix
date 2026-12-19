{ config, pkgs, inputs, ... }:

{
  home.packages = with pkgs; [    
    
    # gaming
    modrinth-app # minecraft modding launcher
    jdk25 # java lib for minecraft on nix
    feishin # music player
    nicotine-plus # p2p files