{ tailscaleHostname, ipBlock, ... }:
let
  cidr = "${ipBlock}/64";
in
{
  services.tts-service = {
    enable = true;
    bindAddr = "${tailscaleHostname}:58174";
    secrets = {
      envFile = "/var/tts-service/env";
      googleServiceAccountPath = "/var/tts-service/gcloud_tts.json";
    };
    settings = {
      ipv6Block = cidr;
      cacheMaxCapacity = 4000 * 8; # Around 8gb of memory usage
    };
  };
}
