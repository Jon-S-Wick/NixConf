{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.common-pc-laptop
    inputs.nixos-hardware.nixosModules.common-pc-ssd
    inputs.minegrub-theme.nixosModules.default
    inputs.anyconnect-webauth.nixosModules.default
    inputs.nix-snapd.nixosModules.default

    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/boot.nix
    ../../modules/nixld.nix
    ../../modules/services.nix
    ../../modules/packages.nix
    ../../modules/ollama.nix
    ../../modules/winapps.nix
  ];

  networking.hostName = "nixos";

  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.grub.minegrub-theme = {
    enable = true;
    splash = "100% Flakes!";
    background = "background_options/1.8  - [Classic Minecraft].png";
    boot-options-count = 4;
  };

  boot.kernelModules = [ "nvidia" ];
  boot.kernelParams = [
    "quiet"
    "mitigations=off"
    "amdgpu.gpu_recovery=1"
    "splash"
    "boot.shell_on_fail"
    "rd.systemd.show_status=false"
    "rd.udev.log_level=3"
    "vt.global_cursor_default=0"
    "gpiolib_acpi.ignore_interrupt=AMDI0030:00@24"
  ];

  powerManagement.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  hardware.nvidia-container-toolkit.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    powerManagement.enable = true;
    prime = {
      offload.enable = true;
      reverseSync.enable = true;
      amdgpuBusId = "PCI:65:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
    dynamicBoost.enable = true;
  };

  services.xserver.videoDrivers = [ "nvidia" "amdgpu" "modesetting" ];

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{power/wakeup}="disabled"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="6d66", ATTR{idProduct}=="8888", ATTR{power/wakeup}="enabled"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="05e3", ATTR{idProduct}=="0608", ATTR{power/wakeup}="enabled"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="065f", ATTR{idProduct}=="f816", ATTR{power/wakeup}="enabled"
    ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:00:01.1", ATTR{power/wakeup}="disabled"
    SUBSYSTEM=="usb", ATTR{idVendor}=="3277", ATTR{idProduct}=="0018", ATTR{power/control}="on"
    SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="081b", ATTR{power/control}="on"
    KERNEL=="video[0-9]*", SUBSYSTEM=="video4linux", ATTRS{interface}=="USB2.0 IR UVC WebCam", ATTR{index}=="0", SYMLINK+="ir-camera"
  '';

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
  users.extraGroups.vboxusers.members = [ "jonwick" ];

  # This host's state version; keep aligned with install.
  system.stateVersion = "25.05";
}
