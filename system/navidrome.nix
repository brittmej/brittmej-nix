# Navidrome music server for her library.
# Web UI: http://localhost:4533 (or http://brittmej:4533 over Tailscale); the
# first visit asks you to create an admin account.
# Clients: Feishin on desktop (Mod+M), any Subsonic app on iOS (Amperfy,
# play:Sub, ...). Metadata comes straight from the file tags.
{ lib, username, ... }:
{
  services.navidrome = {
    enable = true;
    # Run as her so it can read the music in her (mode 700) home.
    user = username;
    group = "users";
    settings = {
      MusicFolder = "/home/${username}/Music";
      # Group albums by directory instead of by tags, so tracks with
      # inconsistent album artist/date tags don't split an album.
      PID.Album = "folder";
      # Listen on all interfaces; the firewall below only lets Tailscale in.
      Address = "0.0.0.0";
      Port = 4533;
    };
  };

  # The module sets ProtectHome=true, which hides /home entirely and drops the
  # music folder bind mount. "tmpfs" hides /home but still allows the bind.
  systemd.services.navidrome.serviceConfig.ProtectHome = lib.mkForce "tmpfs";

  # Make sure the folder exists before Navidrome binds it.
  systemd.tmpfiles.settings."10-navidrome-music"."/home/${username}/Music".d = {
    user = username;
    group = "users";
    mode = "0755";
  };

  # Reachable from phones and fred's machine over Tailscale, not from the LAN
  # or internet.
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 4533 ];
}
