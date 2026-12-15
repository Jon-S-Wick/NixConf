{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  # lidSwitch = pkgs.writeShellScript "lid-switch" ''
  #   if hyprctl monitors 2>/dev/null | grep "^Monitor " | grep -qv "eDP"; then
  #     hyprctl keyword monitor "eDP-1, disable"
  #   else
  #     systemctl hibernate
  #   fi
  # '';
  # lidUnswitch = pkgs.writeShellScript "lid-unswitch" ''
  #   hyprctl keyword monitor "eDP-1,2560x1600@165.0,0x1080,1.6"
  # '';
  updateHowdyCam = pkgs.writeShellScript "update-howdy-cam" ''
    EXTERNAL_CAM="/dev/v4l/by-id/usb-046d_081b_2780DA60-video-index0"
    IR_CAM="/dev/ir-camera"
    SYMLINK="/dev/howdy-cam"

    rm -f "$SYMLINK"

    if [ -e "$EXTERNAL_CAM" ]; then
      TARGET="$(realpath "$EXTERNAL_CAM" 2>/dev/null || readlink -f "$EXTERNAL_CAM" 2>/dev/null)"
      if [ -n "$TARGET" ] && [ -c "$TARGET" ]; then
        ln -s "$TARGET" "$SYMLINK"
        exit 0
      fi
    fi

    ln -s "$IR_CAM" "$SYMLINK"
  '';
in
{
  nixpkgs.overlays = [
    # (self: super: {
    #   sddm-astronaut = super.sddm-astronaut.override {
    #     embeddedTheme = "pixel_sakura";
    #     themeConfig.General.background = "${./Wallpaper_Claude-lorraine-apollo.jpeg}";
    #   };
    # })
    (self: super: {

      catppuccin-sddm = super.catppuccin-sddm.override {
        flavor = "mocha";
        accent = "blue";
        font = "Noto Sans";
        fontSize = "9";
        background = "${./train_and_lake.png}";
        loginBackground = true;
      };
    })
  ];
  environment.systemPackages = with pkgs; [
    sddm-astronaut
    catppuccin-sddm
    # lidSwitch
    # lidUnswitch
  ];
  services = {

    anyconnect-webauth = {
      enable = true;
      connections = {
        work = {
          gateway = "remotevpn.wwu.edu";
          connectionName = "Work VPN"; # optional, defaults to the attribute name
        };
      };
    };
    snap.enable = true;

    tailscale.enable = true;
    gvfs.enable = true;
    # adguardhome.enable = true;
    gnome.gnome-keyring.enable = true;
    howdy = {
      enable = true;
      control = "sufficient";
      settings = {
        core = {
          detection_notice = true;
          no_confirmation = false;
          timeout_notice = true;
        };
        video = {
          device_path = "/dev/howdy-cam";
          timeout = 1.5;
        };
      };
    };
    printing.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    linux-enable-ir-emitter.enable = true;
    nextdns.enable = true;
    thermald.enable = true;
    # supergfxd.enable = true;
    libinput.enable = true;
    blueman.enable = true;
    upower.enable = true;
    desktopManager.plasma6.enable = true;
    teamviewer.enable = true;
    asusd.enable = true;
    auto-cpufreq = {
      enable = true;
      settings = {
        charger = {
          governor = "powersave";
          turbo = "auto";
          energy_performance_preference = "balance_power";
        };
        battery = {
          governor = "powersave";
          turbo = "never";
          energy_performance_preference = "power";
        };
      };
    };
    power-profiles-daemon.enable = false;
    flatpak.enable = true;
    openssh.enable = true;

    tlp = {
      enable = false;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 90;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 15;
        USB_AUTOSUSPEND = 1;
        USB_EXCLUDE_AUDIO = 1;
        USB_EXCLUDE_PHONE = 1;
      };
    };
    xserver = {
      enable = true;
      videoDrivers = [
        "nvidia"
        "amdgpu"
        "modesetting"
      ];

    };

    # pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      wireplumber = {
        enable = true;
      };
      audio.enable = true;
      jack.enable = false;
      # extraConfig.pipewire."10-low-latency" = {
      #   "context.properties" = {
      #     "default.clock.rate" = 48000;
      #     "default.clock.quantum" = 256;
      #     "default.clock.min-quantum" = 256;
      #     "default.clock.max-quantum" = 256;
      #   };
      # };
    };

    dbus = {

      enable = true;
      packages = [ pkgs.kdePackages.kpmcore ];
    };
    udisks2 = {
      enable = true;
      mountOnMedia = true;
    };

    displayManager = {
      sddm = {
        enable = true;
        wayland = {
          enable = true;
          # compositor = "kwin";
        };

        # package = pkgs.libsForQt5.sddm;
        extraPackages = with pkgs; [
          kdePackages.sddm
          kdePackages.qtmultimedia
          kdePackages.sddm-kcm
          kdePackages.sddm
          sddm-astronaut
          catppuccin-sddm

        ];
        theme = "catppuccin-mocha-blue";
        settings = {
          Theme = {
            # Current = "Sakura";
            # CurrentPreset = "Sakura";
          };
        };
      };
      sessionPackages = [ pkgs.hyprland ];

    };
    kanata = {
      enable = true;
      # systemd.services.kanata-misc = {
      #   wantedBy = [ "graphical-session.target" ];
      #   after = [ "graphical-session.target" ];
      # };

      keyboards = {
        "misc".config = ''
                    
          (defsrc
            caps
          )

          (defalias
            escctrl  (tap-hold 100 100 esc lmet)

          )

          (deflayer base
            @escctrl
          )
        '';
      };
    };
  };
  systemd.services = {

    monique-resume-apply = {
      description = "Re-apply monitor config after wake (DP monitor comes back blank)";
      wantedBy = [ "resume.target" ];
      after = [ "resume.target" ];
      serviceConfig = {
        Type = "oneshot";
        User = "jonwick";
        Group = "users";
        Environment = "XDG_RUNTIME_DIR=/run/user/1000";
      };
      script = ''
        # Monitors come back one at a time after resume; reload until DP-2 has a real mode.
        for _ in 1 2 3 4; do
          /run/current-system/sw/bin/hyprctl reload >/dev/null 2>&1 || exit 0
          ${pkgs.coreutils}/bin/sleep 2
        done
      '';
    };
    update-howdy-cam = {
      description = "Update howdy camera symlink based on available cameras";
      before = [ "display-manager.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${updateHowdyCam}";
        RemainAfterExit = true;
      };
    };
    hibernate-image-size = {
      description = "Raise hibernate image cap to fit 32G swap";
      wantedBy = [ "multi-user.target" ];
      before = [ "systemd-hibernate.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.bash}/bin/sh -c 'echo 25769803776 > /sys/power/image_size'";
      };
    };
  };

  services.udev.extraRules =
    let
      systemctl = "${pkgs.systemd}/bin/systemctl";
    in
    ''
      # Trigger howdy camera symlink update when Logitech webcam is added/removed
      ACTION=="add|remove", SUBSYSTEM=="video4linux", KERNEL=="video[0-9]*", ATTR{index}=="0", ENV{ID_VENDOR_ID}=="046d", ENV{ID_MODEL_ID}=="081b", RUN+="${systemctl} --no-block start update-howdy-cam.service"
    '';

  #Remove radeon from also settings
  environment.etc."wireplumber/main.lua.d/60-disable-radeon-hda.lua".text = ''
    rule = {
      matches = {
        {
          { "device.name", "matches", "alsa_card.pci-0000_*_hda_radeon*" },
        },
      },
      apply_properties = {
        ["device.disabled"] = true,
      },
    }

    table.insert(default_rules, rule)
  '';

}
