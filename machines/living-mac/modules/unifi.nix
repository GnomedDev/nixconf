{ ... }: {
  services.nginx.virtualHosts."unifi.t4t.fail" = {
    useACMEHost = "t4t.fail";
    forceSSL = true;
    quic = true;
    http3 = true;
    locations."/" = {
      proxyPass = "https://192.168.0.1:443";
      proxyWebsockets = true;
    };
  };
}
