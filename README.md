## Selecting a previous generation
To select a previous generation, hold the spacebar during the boot process. The nix generation selector will appear, and you can use the up and down arrow keys to change your selection. Press enter on the previous generation that you want to load.

## Updating
Click **Software Update** in the dock (or press Mod+U) to see what an update would bring, then press **Update**. A terminal opens, asks for your password, and installs it. `update` in a terminal does the same; `rebuild` only rebuilds what's already in /etc/nixos.

Under the hood (`system/updates.nix`): /etc/nixos is a clone of this repo. An update pulls fred's latest changes from GitHub, runs `nix flake update`, rebuilds, and pushes the new `flake.lock` back to GitHub.

**fred:** GitHub is the source of truth. Push your changes before deploying (her next update rebuilds from GitHub, so unpushed changes would be reverted), and `git pull` before editing, because her updates push lock changes.

## Installation
0. BIOS (Del at boot): load optimized defaults, turn on EXPO for the RAM, and plug the monitor into the 4060 Ti, not the motherboard's HDMI.
1. Boot the PC from a NixOS installer USB. Run passwd to set a temporary root password, then get its IP address with ip a.
2. Generate the hardware report first, so it's tracked in git before the build: ssh root@<ip> 'nix --extra-experimental-features "nix-command flakes" run nixpkgs#nixos-facter' > facter.json
git add facter.json
3. Check the disk name with ssh root@<ip> lsblk. Then fix device in system/disko.nix; a /dev/disk/by-id/... path is safest.
4. Commit and push (her machine clones from GitHub on first boot). Install: nix run github:nix-community/nixos-anywhere -- --flake .#brittmej --target-host root@<ip>
5. After it reboots, run ssh root@<ip> tailscale up and log in. From then on you can update it from anywhere with: nixos-rebuild switch --flake .#brittmej --target-host root@brittmej

## After installing
- **Password:** her first password is `changeme`; change it with `passwd`.
- **GitHub (so her updates can push):** as her, `ssh-keygen -t ed25519` (Enter for no passphrase, so updates never prompt), then add `~/.ssh/id_ed25519.pub` at github.com/settings/keys on the brittmej account. Test with `ssh -T git@github.com`. Without this, updates still install; they just don't push the lock.
- **Commit email:** home/packages.nix commits as `brittmej@users.noreply.github.com`; replace it with her GitHub noreply address (github.com/settings/emails) if you want commits linked to her profile.
- **Music:** put her library in ~/Music. Navidrome is at http://localhost:4533 (http://brittmej:4533 over Tailscale); create the admin account on the first visit, then point Feishin (Mod+M) at it.
- **Plugins:** Noctalia installs Bitwarden, Screen Recorder and NixOS Updates on first login. If Software Update shows nothing, run `noctalia msg plugins disable dmopp/nixos-updates && noctalia msg plugins enable dmopp/nixos-updates`.
- **Suspend:** if it wakes up right after suspending (common on Gigabyte boards), check `cat /proc/acpi/wakeup` and disable the culprit (often GPP0/GPP8).
