{
  config,
  pkgs,
  lib,
  aac-board,
  tts-service,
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

  systemd.services.tts-service =
    let
      gcpCredsId = "gcp_creds.json";
    in
    {
      wantedBy = [ "multi-user.target" ];
      after = [
        "network-online.target"
        "tailscaled.service"
      ];
      requires = [
        "network-online.target"
        "tailscaled.service"
      ];
      serviceConfig = {
        ExecStart = lib.getExe tts-service.packages.${pkgs.stdenv.targetPlatform.system}.default;
        EnvironmentFile = [ "/var/certs/aws-aac-credentials.env" ];
        LimitNOFILE = "infinity";

        UMask = "0777";
        DynamicUser = true;
        CapabilityBoundingSet = "";
        SystemCallArchitectures = "native";
        RestrictAddressFamilies = "AF_INET AF_INET6";
        SystemCallFilter = "~@clock @cpu-emulation @debug @module @mount @obsolete @privileged @raw-io @reboot @resources @swap";

        MemoryDenyWriteExecute = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        ProtectProc = "invisible";
        RestrictNamespaces = true;
        ProtectKernelLogs = true;
        RestrictRealtime = true;
        LockPersonality = true;
        ProtectHostname = true;
        PrivateDevices = true;
        ProtectClock = true;
        PrivateUsers = true;
        ProtectHome = true;

        LoadCredential = "${gcpCredsId}:/var/certs/gcp-aac-credentials.json";
      };
      environment = {
        LOG_LEVEL = "WARN";

        BIND_ADDR = "localhost:58174";
        IPV6_BLOCK = "DISABLE";
        CACHE_MAX_CAPACITY = lib.toString 1000;
        GOOGLE_APPLICATION_CREDENTIALS = "%d/${gcpCredsId}";
      };
    };
}
