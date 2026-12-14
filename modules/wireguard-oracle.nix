_: let
  server = {
    publicKey = "GKcyEq07H7e37A32Zryxi1MH0g5MeMR6GjlrEq1o7jI=";
    endpoint = "130.210.101.106:51820";
    persistentKeepalive = 25;
  };
in {
  networking.wg-quick.interfaces = {
    # Always on: DNS filtering only
    oracle-dns = {
      address = ["10.8.0.2/24"];
      dns = ["10.8.0.1"];
      privateKeyFile = "/etc/wireguard/oracle-dns.key";
      autostart = true;
      peers = [(server // {allowedIPs = ["10.8.0.0/24"];})];
    };
    # Manual: all traffic through Oracle
    oracle-full = {
      address = ["10.8.0.3/24"];
      dns = ["10.8.0.1"];
      privateKeyFile = "/etc/wireguard/oracle-full.key";
      autostart = false;
      peers = [(server // {allowedIPs = ["0.0.0.0/0" "::/0"];})];
    };
  };

  networking.firewall.checkReversePath = "loose";
}
