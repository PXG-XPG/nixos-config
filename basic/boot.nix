{ pkgs, lib, ... }:
{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = lib.mkDefault "keep";
        editor = false;
      };
      efi.canTouchEfiVariables = true;
      timeout = lib.mkDefault 8;
    };
    blacklistedKernelModules = [ "iTCO_wdt" ];
    kernelPackages = pkgs.linuxKernel.packages.linux_xanmod_latest;

    # Measure 2: disable NVMe APST to avoid the drive dropping out when the
    # power state switches while idle (affects this NVMe drive only)
    # Measure 3: disable PCIe ASPM (affects power draw platform-wide; uncomment
    # below only after confirming that measure 2 did not help)
    kernelParams = [
      "nvme_core.default_ps_max_latency_us=0"
      # "pcie_aspm.policy=performance"
    ];

    kernel.sysctl = {
      "kernel.sysrq" = 1;
      "kernel.hardlockup_all_cpu_backtrace" = 1;
      "kernel.softlockup_all_cpu_backtrace" = 1;
      "kernel.hardlockup_panic" = 1;    # panic right away on a hard lockup, together with the 30s reboot below
      "kernel.panic" = 30;
    };
  };
}
