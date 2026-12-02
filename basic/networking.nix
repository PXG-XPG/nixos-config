{ pkgs, ... }:
{
  # Define your hostname.
  networking.hostName = "nixos";

  # Enable NetworkManager for managing network connections.
  networking.networkmanager.enable = true;

  # Firewall ports are declared by the modules that need them
  # (for example LocalSend, see desktop/basic/localsend.nix).
  # They are not collected here, so that disabling a module only means
  # deleting its own file.
}
