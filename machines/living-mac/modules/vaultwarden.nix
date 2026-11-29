{ config, ... }: {
  services.vaultwarden = {
    enable = true;
    domain = "pass.t4t.fail";
    dbBackend = "postgresql";
    environmentFile = "/var/certs/vaultwarden.env";

    configureNginx = true;
    configurePostgres = true;

    config = {
      # Avoid connections that haven't gone through nginx.
      ROCKET_ADDRESS = "127.0.0.1";

      # Disable signups/invitations.
      SIGNUPS_ALLOWED = false;
      INVITATIONS_ALLOWED = false;
    };
  };

  services.nginx.virtualHosts.${config.services.vaultwarden.domain} = {
    useACMEHost = "t4t.fail";
    quic = true;
    http3 = true;
  };
}
