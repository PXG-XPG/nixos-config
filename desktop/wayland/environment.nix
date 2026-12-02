{ ... }:
{
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XMODIFIERS = "@im=fcitx";
    MOZ_ENABLE_WAYLAND = "1";   # make Zen/Firefox use native Wayland
  };
}
