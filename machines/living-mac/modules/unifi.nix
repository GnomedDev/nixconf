{ pkgs, ... }: {
  services.nginx.virtualHosts."unifi.t4t.fail" = {
    useACMEHost = "t4t.fail";
    forceSSL = true;
    http2 = true;
    locations."/" = {
      proxyPass = "https://192.168.0.1:443";
      proxyWebsockets = true;
    };
  };

  systemd.services.unifi-disable-port-activity =
    let
      privKeyId = "id_rsa";
      switchIpAddresses = [
        "192.168.0.5"
        "192.168.0.6"
      ];
    in
    {
      startAt = "*:0/30";
      after = [ "systemd-networkd-wait-online.service" ];
      requires = [ "systemd-networkd-wait-online.service" ];

      path = [
        pkgs.openssh
        pkgs.nss
      ];
      script = ''
        for server in ${builtins.concatStringsSep " " switchIpAddresses}; do
          ssh -i ''${CREDENTIALS_DIRECTORY}/${privKeyId} -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null Pj6JjE9w@$server \
            "swctrl led set off"
        done
      '';

      serviceConfig = {
        Type = "oneshot";

        # Recommended settings from https://wiki.debian.org/ServiceSandboxing
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectKernelModules = true;
        MemoryDenyWriteExecute = true;
        ProtectHostname = true;
        LockPersonality = true;
        RestrictRealtime = true;
        DevicePolicy = "closed";
        ProtectClock = true;
        RestrictSUIDSGID = true;
        ProtectKernelTunables = true;
        PrivateDevices = true;
        NoNewPrivileges = true;

        # From https://nickb.dev/blog/writing-a-secure-systemd-service-with-sandboxing-and-dynamic-users/
        CapabilityBoundingSet = "";
        RestrictAddressFamilies = "AF_INET";
        SystemCallArchitectures = "native";
        PrivateUsers = true;
        ProtectHome = true;
        RestrictNamespaces = true;

        # From systemd-analyze
        RemoveIPC = true;
        ProtectSystem = "strict";
        ProtectProc = "invisible";
        PrivateTmp = true;
        SystemCallFilter = "~@clock @cpu-emulation @debug @module @mount @obsolete @privileged @raw-io @reboot @resources @swap";
        IPAddressDeny = "any";
        IPAddressAllow = builtins.concatStringsSep " " switchIpAddresses;
        UMask = "0777";

        User = "unifi-disable-port-activity";
        LoadCredential = "${privKeyId}:/var/certs/unifi.id_rsa";
      };
    };

  users.groups.unifi-disable-port-activity = { };
  users.users.unifi-disable-port-activity = {
    isSystemUser = true;
    group = "unifi-disable-port-activity";
  };
}
