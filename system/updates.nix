# Updating from her own machine (the Software Update panel's Update button,
# or `update` in a terminal).
#
# /etc/nixos is her clone of github.com/brittmej/brittmej-nix, made on first
# boot. GitHub is the source of truth for both machines:
#   - fred: push changes, then deploy remotely (or let her update);
#     `git pull` before editing, since her updates push a new flake.lock.
#   - her: `nixos-update` pulls fred's changes, updates the inputs, rebuilds,
#     and pushes the new flake.lock with her SSH key (see README).
{
  pkgs,
  username,
  ...
}:
let
  flake = "/etc/nixos";
  repo = "brittmej/brittmej-nix";

  clone = ''
    if [ ! -d ${flake}/.git ]; then
      echo "==> Downloading the configuration"
      git clone https://github.com/${repo}.git ${flake}
      git -C ${flake} remote set-url --push origin git@github.com:${repo}.git
    fi
  '';

  nixos-update = pkgs.writeShellApplication {
    name = "nixos-update";
    # nix and nixos-rebuild come from the system, matching its daemon.
    runtimeInputs = with pkgs; [
      git
      openssh
    ];
    text = ''
      # Keep the terminal open so she can read the result.
      finish() {
        status=$?
        echo
        if [ "$status" -eq 0 ]; then
          echo "All done. Your computer is up to date."
        else
          echo "Something went wrong (see above). Nothing was changed if it failed before 'Installing'."
          echo "Send fred a screenshot of this window."
        fi
        if [ -t 0 ]; then read -r -p "Press Enter to close. " _; fi
      }
      trap finish EXIT

      ${clone}
      cd ${flake}

      echo "==> Getting fred's latest changes"
      git pull --ff-only

      echo "==> Looking for updates"
      nix flake update --flake ${flake}

      echo "==> Installing (type your password)"
      # (/run/wrappers/bin/sudo: the setuid one, not a plain store copy.)
      /run/wrappers/bin/sudo nixos-rebuild switch --flake ${flake}#${username}

      if ! git diff --quiet -- flake.lock; then
        git commit --quiet -m "update from ${username}" -- flake.lock
      fi
      if [ -n "$(git log --oneline '@{u}..')" ]; then
        echo "==> Sharing the update with fred (GitHub)"
        git push || echo "Couldn't reach GitHub; your computer is updated anyway. It'll retry next time."
      fi
    '';
  };
in
{
  environment.systemPackages = [ nixos-update ];

  # /etc/nixos belongs to her, so updates (and the panel's checks) run as her.
  systemd.tmpfiles.settings."10-nixos-flake".${flake}.d = {
    user = username;
    group = "users";
    mode = "0755";
  };

  # Clone it once the network is up. A timer rather than a boot service, so
  # a missing network never holds up the login screen; it stops once the
  # clone exists.
  systemd.services.nixos-flake-clone = {
    description = "Clone ${repo} to ${flake}";
    unitConfig.ConditionPathExists = "!${flake}/.git";
    path = [ pkgs.git ];
    serviceConfig = {
      Type = "oneshot";
      User = username;
    };
    script = clone;
  };
  systemd.timers.nixos-flake-clone = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitInactiveSec = "10min";
    };
  };

  # Her pushes go over SSH; trust GitHub's host key up front.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
}
