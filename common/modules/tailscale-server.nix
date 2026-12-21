{ ... }:
{
  services.tailscale = {
    useRoutingFeatures = "server";
    port = 26926;
  };
}
