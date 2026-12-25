{ pkgs, ... }:
{
  # System-level packages shared across hosts.
  # User apps/CLIs should live in Home Manager (~/.config/home-manager).
  environment.systemPackages = with pkgs; [
    # Networking / VPN / core system
    gpclient
    iwd
    networkmanager-openconnect
    tailscale

    # Storage / filesystems / hardware
    fuse3
    gvfs
    ntfs3g
    rclone
    baobab
    bluez
    bluez-tools
    cryptsetup
    efibootmgr
    gparted-full
    libinput
    lm_sensors
    openrgb
    overskride
    pciutils
    powertop
    usbutils

    # Audio stack (system integration)
    alsa-ucm-conf
    alsa-utils
    helvum
    pavucontrol
    pipewire
    qpwgraph
    wireplumber

    # Core CLI / admin
    gcc
    gnumake
    git
    wget
    unzip
    zip
    gzip
    htop
    btop
    nvtop
    man-pages-posix
    nix-ld

    # Wayland/desktop integration
    adwaita-icon-theme
    glib-networking
    gtk3
    hyprland
    qt6.qtwayland
    xdg-utils

    # Containers/virt helpers
    apptainer
    podman
  ];
}
