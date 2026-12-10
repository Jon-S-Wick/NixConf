# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{

  imports = [
    # inputs.hydenix.inputs.home-manager.nixosModules.home-manager
    # inputs.hydenix.nixosModules.default
    # ./modules/system # Your custom system modules
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia # NVIDIA
    inputs.nixos-hardware.nixosModules.common-cpu-amd # amd

    inputs.nixos-hardware.nixosModules.common-pc-laptop # Laptops
    inputs.nixos-hardware.nixosModules.common-pc-ssd # SSD storage
    inputs.minegrub-theme.nixosModules.default
    inputs.home-manager.nixosModules.home-manager

    ./hardware-configuration.nix
    ./nixld.nix

    ./services.nix
    ./pkgs.nix

  ];

  # Bootloader.
  nixpkgs.config.allowUnfree = true;

  boot = {
    resumeDevice = "/dev/disk/by-uuid/6288ce3a-e9b2-46e6-9d47-9e69e6c41d76";
    # initrd.systemd = {
    #   enable = false;
    #   network.wait-online.enable = false;
    # };

    loader = {
      # systemd-boot.enable = false;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot/efi";
      };
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev";
        useOSProber = true;
        # efiInstallAsRemovable = true;
        minegrub-theme = {
          enable = true;
          splash = "100% Flakes!";
          background = "background_options/1.8  - [Classic Minecraft].png";
          boot-options-count = 4;
        };
      };
    };
    #       consoleLogLevel = 3;
    #
    # kernelPackages = pkgs.linuxPackages_zen;
    kernelPackages = pkgs.linuxPackages_testing;
    initrd = {
      compressor = "zstd";
      kernelModules = [ ];
    };
    kernelModules = [
      "nvidia"
      # "asus_wmi"
    ];
    kernelParams = [
      "quiet"
      # "nowatchdog"
      "mitigations=off"
      # "pcie_aspm=force"
      # "pcie_aspm.policy=powersave"
      "amdgpu.gpu_recovery=1"

      "splash"
      "boot.shell_on_fail"

      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "vt.global_cursor_default=0"
      "gpiolib_acpi.ignore_interrupt=AMDI0030:00@24"
    ];
    #   # extraModulePackages = [ config.boot.kernelPackages.nvidia_x11 ];
    plymouth = {
      enable = true;
      theme = "dna";
      themePackages = with pkgs; [
        # By default we would install all themes
        (adi1090x-plymouth-themes.override {
          selected_themes = [ "dna" ];
        })
      ];
    };
  };
  swapDevices = [
    {
      device = "/dev/nvme0n1p4";
      size = 32 * 1024;
    }
  ];
  # zramSwap = {
  #   enable = true;
  #   algorithm = "lz4"; # You can choose other algorithms like zstd if preferred
  #   memoryPercent = 10; # Adjust this based on your RAM size
  # };
  #
  powerManagement = {
    enable = true;
  };

  services.logind = {
    lidSwitch = "ignore";
    lidSwitchExternalPower = "ignore";
    lidSwitchDocked = "ignore";
  };

  hardware = {
    nvidia-container-toolkit.enable = true;
    enableRedistributableFirmware = true;
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        # nvidia-vaapi-driver
        libva-vdpau-driver
        libvdpau-va-gl
        mesa
        egl-wayland
      ];
    };
    nvidia = {
      modesetting.enable = true;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      powerManagement.enable = true;
      # powerManagement.cpuFreqGovernor = "powersave";
      # powerManagement.cpuFreqOnAC = "performance";
      # powerManagement.cpuFreqOnBattery = "powersave";
      # powerManagement.finegrained = true; # Disabled: conflicts with reverseSync display output
      prime = {
        offload.enable = true;
        reverseSync.enable = true;
        amdgpuBusId = "PCI:65:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };

      dynamicBoost.enable = true;
    };
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };
  services.udev.extraRules = ''
    # Disable USB wake for ports your monitor uses
        ACTION=="add", SUBSYSTEM=="usb", ATTR{power/wakeup}="disabled"
        # ...except the external keyboard (6d66:8888) and its two hub parents.
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="6d66", ATTR{idProduct}=="8888", ATTR{power/wakeup}="enabled"
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="05e3", ATTR{idProduct}=="0608", ATTR{power/wakeup}="enabled"
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="065f", ATTR{idProduct}=="f816", ATTR{power/wakeup}="enabled"
        # Disable PCIe wake on the root port hosting the NVIDIA dGPU (0000:00:01.1 / ACPI GPP0).
        # HDMI into the dGPU generates a PME that wakes the system right after suspend.
        ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:00:01.1", ATTR{power/wakeup}="disabled"
        # Prevent webcam auto-suspend (needed for howdy facial recognition)
        SUBSYSTEM=="usb", ATTR{idVendor}=="3277", ATTR{idProduct}=="0018", ATTR{power/control}="on"
        # External Logitech webcam power management
        SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="081b", ATTR{power/control}="on"
        # Persistent name for the IR camera (used by howdy fallback)
        KERNEL=="video[0-9]*", SUBSYSTEM=="video4linux", ATTRS{interface}=="USB2.0 IR UVC WebCam", ATTR{index}=="0", SYMLINK+="ir-camera"
  '';

  security = {
    rtkit.enable = true; # Enable RealtimeKit for audio purposes
    polkit.enable = true;
    pam.services = {
      login.rules.auth.howdy.order = config.security.pam.services.login.rules.auth.unix.order + 10;
      kde.rules.auth.howdy.order = config.security.pam.services.kde.rules.auth.unix.order + 10;
    };

  };
  users.extraGroups.vboxusers.members = [ "jonwick" ];
  virtualisation = {
    virtualbox.host.enable = true;
    docker = {
      enable = true;
      enableOnBoot = false;
    };
    libvirtd.enable = true;
  };
  systemd = {
    # services.docker = {
    #   after = [ "network.target" ];
    #   wants = [ "network.target" ];
    # };
    network.wait-online.enable = false;
    services.NetworkManager-wait-online.enable = false;

    services.kanata-misc = {
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
    };

  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  networking = {
    hostName = lib.mkForce "nixos"; # Define your hostname.
    # wireless.iwd.enable = true;

    networkmanager = {
      enable = true;
      plugins = with pkgs; [
        networkmanager-openconnect
      ];

    };
  };
  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  #
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  # services.xserver.xkb = {
  #   layout = "us";
  #   variant = "";
  #   #videoDrivers = ["nvidia"];
  # };
  # hardware.videoDrivers = [ "uvcvideo" ];
  # Define a user account. Don't forget to set a password with ‘passwd’.
  #
  users.users.jonwick = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "Jon Wick";
    extraGroups = [
      "docker"
      "networkmanager"
      "wheel"
      "libvirtd"
      "kvm"
      "video"
    ];
  };
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config = {
      common.default = [ "gtk" ];
      hyprland.default = [
        "gtk"
        "hyprland"
      ];
    };

    extraPortals = [
      pkgs.kdePackages.xdg-desktop-portal-kde
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal
      pkgs.xdg-desktop-portal-gtk
    ];
    configPackages = [ pkgs.gsettings-desktop-schemas ];
  };
  environment = {

    sessionVariables = {
      MOZ_ENABLE_WAYLAND = "1";
      NIXOS_OZONE_WL = "1";
      T_QPA_PLATFORM = "wayland";
      GDK_BACKEND = "wayland";
      WLR_NO_HARDWARE_CURSORS = "1";
    };
  };

  home-manager = {

    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
  };

  # home-manager.users.jonwick = inputs.customHome.homeConfigurations."jonwick";

  # programs.conda.package = pkgs.conda.override {
  #   extraLibraries = pkgs:  ++ extraPackages;
  # };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
