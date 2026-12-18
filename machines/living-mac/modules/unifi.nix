{ ... }: {
  services.nginx.virtualHosts."unifi.t4t.fail" = {
    useACMEHost = "t4t.fail";
    forceSSL = true;
    http2 = true;
    locations."/" = {
      proxyPass = "https://192.168.0.1:443";
      proxyWebsockets = true;
    };
  };
}
