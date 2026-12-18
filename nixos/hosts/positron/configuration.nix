{pkgs, ...}: {
  imports = [
    ../common/configuration.nix

    ./boot.nix
    ./filesystem.nix
    ./hardware-configuration.nix
    ./networking.nix
    ./nvidia.nix
    ./programs.nix
    ./windowing.nix
  ];

  powerManagement.enable = true;
  powerManagement.powertop.enable = true;

  hardware.bluetooth.enable = true;
  hardware.logitech.wireless.enable = true;
  hardware.rtl-sdr.enable = true;

  hardware.sane = {
    enable = true;
    extraBackends = [pkgs.sane-airscan];
  };
  services.udev.packages = [pkgs.sane-airscan];
  services.ipp-usb.enable = true;

  virtualisation.docker = {
    enable = true;
    daemon.settings.features.cdi = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    wireplumber.extraConfig = {
      "51-bluetooth-fast-suspend" = {
        "monitor.bluez.rules" = [
          {
            matches = [{"node.name" = "~bluez_output.*";}];
            actions = {
              update-props = {
                "session.suspend-timeout-seconds" = 1;
              };
            };
          }
        ];
      };
    };
  };

  users.users.jorge = {
    isNormalUser = true;
    description = "Jorge Jara";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "cdrom"
      "docker"
      "wireshark"
      "scanner"
      "lp"
      "plugdev"
    ];
    shell = pkgs.zsh;
  };

  services.openssh = {
    enable = true;
    ports = [22];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = ["jorge"];
      UseDns = true;
      X11Forwarding = true;
      PermitRootLogin = "no";
    };
  };

  environment.systemPackages = with pkgs; [
    gparted
    kdePackages.kio-extras
    kdePackages.kio-fuse
    wineWow64Packages.stable
    winetricks
    wireshark
    zerotierone
  ];

  documentation.dev.enable = true;

  home-manager.users.jorge = import ./home-manager;

  sops.defaultSopsFile = ../../secrets/positron.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

  # Workaround for ~/.ssh/config having owner nobody:nogroup in FHS programs
  # (cf. https://github.com/nix-community/home-manager/issues/322#issuecomment-3662161429)
  systemd.services.home-manager-jorge = {
    preStart = ''
      rm -f "$HOME/.ssh/config"
    '';

    postStart = ''
      cp --remove-destination "$(readlink -f "$HOME/.ssh/config")" "$HOME/.ssh/config"
    '';
  };
}
