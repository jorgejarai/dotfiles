{pkgs, ...}: {
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = true;
        configurationLimit = 3;
        minegrub-theme.enable = true;
      };
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
    plymouth = {
      enable = true;
      theme = "blahaj";
      themePackages = with pkgs; [
        plymouth-blahaj-theme
      ];
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "udev.log_level=3"
      "systemd.show_status=auto"
    ];

    resumeDevice = "/dev/disk/by-uuid/eaa46864-ab43-4e07-8576-842ba4dd9ab7";

    binfmt.registrations.windows-exe = {
      interpreter = "${pkgs.wineWow64Packages.stable}/bin/wine";
      magicOrExtension = "MZ";
      recognitionType = "magic";
      offset = 0;
      wrapInterpreterInShell = false;
    };
  };
}
