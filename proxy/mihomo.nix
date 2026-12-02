{ pkgs, config, username, ...}:
{
  services.mihomo = {
    enable = true;
    tunMode = true;
    configFile = config.users.users.${username}.home + "/.config/mihomo/config.yaml";
  };

  # Required by TUN mode: trust the Meta virtual interface and disable the
  # reverse path check.
  # (Following the "configuration lives with its module" convention, these two
  #   belong to the mihomo module, so disabling mihomo means deleting this
  #   file, without touching any other module)
  networking.firewall.trustedInterfaces = [ "Meta" ];
  networking.firewall.checkReversePath = false;
}
