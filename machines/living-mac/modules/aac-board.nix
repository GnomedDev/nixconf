{
  config,
  pkgs,
  aac-board,
  ...
}:
{
  services.nginx.virtualHosts."aac.t4t.cloud" = {
    http2 = true;
    forceSSL = true;
    useACMEHost = "t4t.fail";

    root = aac-board.packages.${pkgs.stdenv.buildPlatform.system}.default;
    locations."/api/".proxyPass =
      "http://${config.systemd.services.tts-service.environment.BIND_ADDR}/";
    locations."/images".extraConfig = ''
      autoindex on;
      autoindex_format json;
    '';
  };

  services.tts-service = {
    enable = true;
    bindAddr = "localhost:58174";
    secrets = {
      googleServiceAccountPath = "/var/certs/gcp-aac-credentials.json";
      envFile = "/var/certs/aws-aac-credentials.env";
    };
    settings = {
      ipv6Block = "DISABLE";
      cacheMaxCapacity = 1000;
    };
  };
}
