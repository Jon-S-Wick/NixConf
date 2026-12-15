{ pkgs, inputs, ... }:
{

  fonts.packages = with pkgs; [
    nerd-fonts.hack
    nerd-fonts.lilex
    nerd-fonts.tinos

  ];
  environment.systemPackages = with pkgs; [
    # --- Networking / VPN ---
    gpclient
    iwd
    networkmanager-openconnect
    nextdns
    tailscale
    (pkgs.writeShellScriptBin "wwu-vpn" ''
      export QT_QPA_PLATFORM=xcb
      export QT_XCB_GL_INTEGRATION=none
      export QTWEBENGINE_CHROMIUM_FLAGS="--disable-gpu"
      exec ${
        inputs.openconnect-sso.packages.${pkgs.system}.openconnect-sso
      }/bin/openconnect-sso --server remotevpn.wwu.edu "$@"
    '')

    # --- File Sync / Storage ---
    fuse3
    gvfs
    nextcloud-client
    nextcloud35
    ntfs3g
    rclone

    # --- System / Hardware ---
    baobab
    bluez
    bluez-tools
    cryptsetup
    efibootmgr
    gparted-full
    libinput # libinput library
    libinput-gestures # touchpad gestures via libinput
    lm_sensors # system sensors
    openrgb
    overskride
    pciutils # pci utils
    powertop
    usbutils

    # --- Audio ---
    alsa-ucm-conf
    alsa-utils
    helvum
    pavucontrol
    pipewire
    qpwgraph
    wireplumber

    # --- Development / Toolchain ---
    gcc
    gcc-unwrapped
    glibc
    gnumake
    home-manager
    jdk25
    libgccjit
    nix-ld
    racket
    zlib

    # --- Containers / Virtualization ---
    apptainer
    podman

    # --- Python ---
    python312Packages.pyqt6
    python312Packages.zstd
    python313
    python313Packages.matplotlib
    python313Packages.opencv-python
    python313Packages.pybigwig
    python313Packages.pyinstaller
    python313Packages.qrcode
    python313Packages.requests
    python313Packages.seaborn
    python313Packages.simpleaudio
    python313Packages.tornado
    python313Packages.types-beautifulsoup4

    # # --- R / Bioinformatics ---
    R
    # blast
    # fiji
    # rPackages.DESeq2
    # rPackages.ggplot2
    # sratoolkit

    # --- KDE / Mail ---
    kdePackages.akonadi-import-wizard
    kdePackages.kmail
    kdePackages.kmail-account-wizard
    kdePackages.kontact
    kdePackages.kpmcore
    kdePackages.mailcommon
    kdePackages.mailimporter
    kdePackages.mbox-importer

    # --- Desktop / Wayland / Theming ---
    adwaita-icon-theme
    glib-networking
    gtk3
    hyprland
    qt6.qtwayland

    # --- Gaming ---
    steam
    wine-wayland
    wine64
    winetricks

    # --- Multimedia ---
    ffmpeg-full

    # --- Productivity / Utilities ---
    adbtuifm
    bitwarden-cli
    btop
    btop-cuda
    chromium
    dpkg
    exiftool
    gh
    gimp
    git
    gzip
    htop
    man-pages-posix
    nvtopPackages.full
    qbittorrent
    rar
    thunderbird
    unzip
    wget
    yazi
    zip
    zoom-us

    # --- Editors ---
    inputs.nixvim

    # # --- Databases ---
    # mysql84
  ];
  programs = {

    kdeconnect.enable = true;
    rog-control-center.enable = true;
    dconf.enable = true;
    xwayland.enable = true;
    virt-manager.enable = true;
    partition-manager.enable = true;
    zsh.enable = true;
    # polkit-kde-agent.enable = true;
  };
}
