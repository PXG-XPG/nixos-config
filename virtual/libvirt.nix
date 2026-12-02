{ pkgs, username, ... }:
{
  # vfio-pci is deliberately not loaded here.
  #
  # Passthrough requires unbinding the device from its native driver and
  # binding it to vfio-pci, which is something you only do when you actually
  # need it. Loading vfio-pci globally at boot has no effect today (no device
  # ends up bound to it).
  # Loading it globally is also risky: together with vfio-pci's ids= parameter
  # or driver_override it can take the integrated GPU away from i915/xe on
  # machines that have one, leaving the laptop without any display.
  #
  # When passthrough is actually set up, modprobe vfio-pci in the systemd
  # service that performs the unbind/bind - the kernel module tree is complete
  # at runtime, so there is no need to put it into the initramfs.

  networking.firewall.trustedInterfaces = [ "virbr0" ];
  users.groups.libvirtd.members = [ username ];

  programs.virt-manager.enable = true;
  virtualisation = {
    spiceUSBRedirection.enable = true;
    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true; # enable software TPM support
        runAsRoot = true; # let QEMU run as root so that it can access some hardware features
      };
      onBoot = "ignore"; # do not start the VMs at boot, set it to "start" to do that
    };
  };

  # Let libvirtd manage the default network itself.
  #
  # Background: nixpkgs' libvirtd-config only copies default.xml into
  # /var/lib/libvirt/qemu/networks/, it does not create the autostart marker,
  # so libvirtd does not bring the default network up on its own (and nixpkgs
  # ships no `virsh net-start` service either). The marker added here is
  # equivalent to `virsh net-autostart default`.
  #
  # Benefit: no hand written net-start/net-destroy service is needed, and the
  # network definition is kept, instead of being deleted by net-destroy on
  # every shutdown and recreated on the next boot.
  systemd.services.libvirtd-config.postStart = ''
    mkdir -p /var/lib/libvirt/qemu/networks/autostart
    ln -sfn ../default.xml /var/lib/libvirt/qemu/networks/autostart/default.xml
  '';

  environment.systemPackages = with pkgs; [
    qemu # QEMU virtualization tools
    qemu_kvm # QEMU with KVM support
    # OVMF # UEFI firmware support
    dnsmasq # DHCP server for the default network
  ];
}
