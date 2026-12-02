{ ... }:
{
  # LocalSend: an open source alternative to AirDrop for sharing files on a LAN.
  # The module opens the firewall port itself (TCP/UDP 53317), so
  # basic/networking.nix does not have to open it separately.
  programs.localsend.enable = true;
}
