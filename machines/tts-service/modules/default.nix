{
  lib,
  pkgs,
  config,
  tailscaleHostname,
  ipBlock,
  ...
}:
let
  cidr = "${ipBlock}/64";
  getServiceName = name: config.systemd.services.${name}.name;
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

  systemd.services.tts-service.after = [ (getServiceName "setup-local-bind") ];
  systemd.services.tts-service.requires = [ (getServiceName "setup-local-bind") ];
}
