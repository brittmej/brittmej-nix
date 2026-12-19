## Selecting a previous generation
To select a previous generation, hold the spacebar during the boot process. The nix generation selector will appear, and you can use the up and down arrow keys to change your selection. Press enter on the previous generation that you want to load.

## Installation
1. Boot the PC from a NixOS installer USB. Run passwd to set a temporary root password, then get its IP address with ip a.
2. Generate the hardware report first, so it's tracked in git before the build: ssh root@<ip> 'nix --extra-experimental-features "nix-command flakes" run nixpkgs#nixos-facter' > facter.json
git add facter.json
3. Check the disk name with ssh root@<ip> lsblk. Then fix device in system/disko.nix; a /dev/disk/by-id/... path is safest.
4. Install: nix run github:nix-community/nixos-anywhere -- --flake .#brittmej --target-host root@<ip>
5. After it reboots, run ssh root@<ip> tailscale up and log in. From then on you can update it from anywhere with: nixos-rebuild switch --flake  #brittmej --target-host root@brittmej