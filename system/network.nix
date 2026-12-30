{ username, ... }:

{
  networking = {
    hostName = "brittmej";
    # Wi-Fi and wired connections; she manages them from Noctalia.
    networkmanager.enable = true;

    # Reachable over Tailscale, not from the LAN or internet.
    firewall.interfaces."tailscale0".allowedTCPPorts = [
      4533 # navidrome
      25565 # minecraft lan
    ];
  };

  services = {
    tailscale = {
      enable = true;
      extraSetFlags = [ "--operator=${username}" ];
    };
    # Lets Tailscale (MagicDNS, exit nodes) and NetworkManager share DNS cleanly.
    resolved.enable = true;
    # Keys only: this is how fred deploys to root@brittmej.
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };
  };
}
