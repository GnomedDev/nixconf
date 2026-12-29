{
  pkgs,
  lib,
  timeout-helper,
  ...
}:
{
  systemd.services.timeout-helper = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    requires = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = lib.getExe timeout-helper.packages.${pkgs.stdenv.targetPlatform.system}.default;
      EnvironmentFile = [ "/var/certs/timeout-helper.env" ];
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
    };
  };
}
