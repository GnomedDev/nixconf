# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, lib, ... }:

{
  # Set your time zone.
  time.timeZone = "Europe/London";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  nix.settings = {
    # Expand trusted users to anyone in wheel group, instead of just root.
    trusted-users = [ "@wheel" ];
    # Automatically replace identical files with hard-links.
    auto-optimise-store = true;
    # Allow nix command/flakes
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # Avoid slow kernel OOM killer by using systemd-oomd.
  systemd.oomd.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    nano
    curl
    btop
    usbutils
    pciutils
    ghostty.terminfo
  ];

  # Use systemd-networkd and resolved instead of legacy scripted networking.
  networking = {
    firewall.enable = false;
    useDHCP = lib.mkDefault false;
    timeServers = lib.mkDefault [ ];
  };
  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;
    networks."10-lan" = {
      matchConfig.Type = "ether";
      networkConfig.DHCP = "yes";
    };
  };
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = "1.1.1.1";
      DNSSEC = true;
      DNSOverTLS = true;
    };
  };
  services.timesyncd = {
    enable = true;
    servers = [ "time.cloudflare.com" ];

    # Manual resolution of the above domain name, for bootstrapping time before DoT/DoH.
    fallbackServers = [
      "162.159.200.1"
      "162.159.200.123"
      "2606:4700:f1::1"
      "2606:4700:f1::123"
    ];
  };

  # Disable documentation generation which is slow.
  documentation.enable = false;

  # Disable command-not-found as nix-index provides this.
  programs.command-not-found.enable = false;

  # Enable emergency access for early boot failures, machines do not use secure boot or
  # encryption anyway so local access is already considered trusted.
  boot.initrd.systemd.emergencyAccess = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.11"; # Did you read the comment?
}
