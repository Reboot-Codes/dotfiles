# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{
  config,
  pkgs,
  pkgs-stable,
  lib,
  ...
}:
let
  # TODO: Check if this exists and is the right display.
  # virtualDisplayId = "HDMI-A-1";

  vfio-pci-ids = [
    # RTX 2060
    "10de:1f08"
    "10de:10f9"
    "10de:1ada"
    "10de:1adb"

    # Mobo's WI-FI 7 (we don't use this, but VIFO dies if all of the devices aren't sent to the driver)
    #"17cb:1107"

    # USB Card
    #"1b73:1100"
  ];
in
{
  imports = [
    ./hardware-configuration.nix # Include the results of the hardware scan.
  ];

  sops = {
    defaultSopsFile = ../../secrets.yaml;

    age = {
      # This will automatically import SSH keys as age keys
      sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      # This is using an age key that is expected to already be in the filesystem
      keyFile = "/var/lib/sops-nix/key.txt";
      # This will generate a new key if the key specified above does not exist
      generateKey = true;
    };

    secrets."logins/servers/zimaos/cifs" = { };
    secrets."tokens/services/lm-studio/opencode" = {
      owner = "reboot";
    };
    secrets."tokens/services/forgejo/opencode-pat" = {
      owner = "reboot";
    };
    secrets."tokens/cloud/github/read-only" = {
      owner = "reboot";
    };
    secrets."tokens/services/opencode/server-password" = { };

    templates."opencode-web.env" = {
      owner = "reboot";
      path = "/run/secrets/opencode-web.env";
      content = ''
        OPENCODE_SERVER_USERNAME=reboot
        OPENCODE_SERVER_PASSWORD=${config.sops.placeholder."tokens/services/opencode/server-password"}
      '';
    };
  };

  boot = {
    loader = {
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot"; # assuming /boot is the mount point of the EFI partition in NixOS (as the installation section recommends).
      };

      grub = {
        # despite what the configuration.nix manpage seems to indicate,
        # as of release 17.09, setting device to "nodev" will still call
        # `grub-install` if efiSupport is true
        # (the devices list is not used by the EFI grub install,
        # but must be set to some value in order to pass an assert in grub.nix)
        devices = [ "nodev" ];
        efiSupport = true;
        enable = true;
        useOSProber = true; # ~~ false; # we should be using rEFInd~~ <- it's kinda weird atm...
        efiInstallAsRemovable = false;
      };
    };

    plymouth.enable = true;

    # https://wiki.nixos.org/wiki/OSX-KVM
    extraModprobeConfig = ''
      options kvm_amd nested=1
      options kvm ignore_msrs=1
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
 			options kvmfr static_size_mb=64
    '';

    kernelParams = [
      "psi=1" # Enable PSI to make sure that Binder doesn't die when using Waydroid.
      # "drm_kms_helper.edid_firmware=${virtualDisplayId}:edid/reboots-virtual-display.bin" # Set the custom EDID file to the virtual display interface.
      ("vfio-pci.ids=" + lib.concatStringsSep "," vfio-pci-ids)
    ];

    kernelModules = [
      "kvm-amd"
      "kvmfr"
      "vfio"
      "vfio_iommu_type1"
      "vfio_pci"
      "vfio_virqfd"
      "uinput"
    ];

    # The only gpu we have right now *is* an Nvidia card... so...
    blacklistedKernelModules = [
      "nouveau"
      "nvidia"
      "nvidia_drm"
      "nvidia_uvm"
      "nvidia_modeset"
      "i2c_nvidia_gpu"
    ];

    binfmt = {
      emulatedSystems = [
        "armv6l-linux"
        "armv7l-linux"
        "aarch64-linux"
        "aarch64_be-linux"
        "alpha-linux"
        "sparc64-linux"
        "sparc-linux"
        "powerpc-linux"
        "powerpc64-linux"
        "powerpc64le-linux"
        "mips-linux"
        "mipsel-linux"
        "mips64-linux"
        "mips64el-linux"
        "mips64-linuxabin32"
        "mips64el-linuxabin32"
        "riscv32-linux"
        "riscv64-linux"
        "loongarch64-linux"
        "wasm32-wasip1"
        "wasm64-wasip1"
        "s390x-linux"
      ];
    };
  };

  powerManagement.enable = true;

  hardware = {
    steam-hardware.enable = true;
    xone.enable = true;

    graphics = {
      enable = true;
      enable32Bit = true;

      extraPackages = with pkgs; [
        mesa
        mesa.opencl
        intel-compute-runtime
        rocmPackages.clr
        rocmPackages.clr.icd
        rocmPackages.rocm-runtime
      ];
    };

    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };

    opentabletdriver = {
      enable = true;
      daemon.enable = true;
    };

    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    firmware = [
      # Add the EDID of our monitors to use for the virtual display.
      (pkgs.runCommand "firmware-custom-edid" { compressFirmware = false; } ''
        mkdir -p $out/lib/firmware/edid/
        cp "${../../common/firmware/EDID.bin}" $out/lib/firmware/edid/reboots-virtual-display.bin
      '')
    ];
  };

  time.timeZone = "America/Phoenix";

  networking = {
    firewall = {
      # Open ports in the firewall.
      allowedTCPPortRanges = [
        {
          from = 47984;
          to = 48010;
        }
      ];

      allowedUDPPortRanges = [
        {
          from = 47998;
          to = 48010;
        }
      ];

      allowedTCPPorts = [
        3389
        4455
        3333
        4444
        50001
        5567
        1701
        9001
        4001
        5000 # Nix-Serve / Harmonia
        45868
        4096 # OpenCode Web
      ];
      allowedUDPPorts = [
        3389
        4455
        4444
        50001
        5567
        1701
        9001
        4001
      ];

      enable = true; # Or disable the firewall altogether.~~
    };
  };

  security = {
    rtkit.enable = true;
    polkit.enable = true;

    # For hibernation
    protectKernelImage = false;

    # https://discourse.nixos.org/t/distrobox-selinux-oci-permission-error/64943/15 ; TL;DR: distrobox mounted the empty SELinux directory when my containers were created, and the SELinux module isn't ready yet, so this is a temp fix due to this pull existing: https://github.com/NixOS/nixpkgs/pull/407748
    lsm = lib.mkForce [ ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    roboto
    roboto-serif
    corefonts # the msft ones, seems to not load.
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  systemd = {
    tmpfiles.rules = [
      "f /srv/win11/pipewire-0 700 reboot reboot - -"
      "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
      "d /etc/cryptkey 0700 root root -"
    ];

    timers = {
      dl-music = {
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnCalendar = "weekly";
          Persistent = true;
          Unit = "dl-music.service";
        };
      };

      nix-clean = {
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnUnitActiveSec = "1w";
          Unit = "nix-clean.service";
        };
      };
    };

    services = {
      hdd-power-management = let
        diskId = "ata-ST8000NM0045-1RL112_ZA1EG1DC";
      in {
        description = "Configure APM and Spindown Timeout for Bulk HDD";

        # Run at boot and after system wakes from sleep/suspend
        wantedBy = [ "multi-user.target" "sleep.target" ];
        after = [ "dev-disk-by\\x2did-${diskId}.device" "sleep.target" ];
        bindsTo = [ "dev-disk-by\\x2did-${diskId}.device" ];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = false;
          ExecStart = "${pkgs.hdparm}/bin/hdparm -B 127 -S 241 /dev/disk/by-id/${diskId}";
        };
      };

      syncthing = {
        description = "Run Syncthing";
        serviceConfig = {
          ExecStart = "${pkgs.syncthing}/bin/syncthing";
          User = "reboot";
        };
      };

      dl-music = {
        description = "Download Music with yt-dlp";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];

        path = with pkgs; [
          yt-dlp
          ffmpeg
          busybox
        ];

        script = ''
 					set -eu
          ${pkgs.zsh}/bin/zsh -c "/home/reboot/Music/YT/download.sh"
				'';

        serviceConfig = {
          Type = "oneshot";
          User = "reboot";
          WorkingDirectory = "/home/reboot/Music/YT";
          Environment = [
            "HOME=/home/reboot"
            "PYTHONUNBUFFERED=1"
          ];
        };
      };

      nix-clean = {
        script = ''
 					${pkgs.nix}/bin/nix-store --gc
				'';

        serviceConfig = {
          Type = "oneshot";
          User = "root";
        };
      };

      libvirtd.path = with pkgs; [
        bash
        coreutils
        pciutils # For lspci
        kmod # For modprobe
        systemd
      ];
    };
  };

  virtualisation = {
    # Note, make sure to tell waydroid to use an AMD GPU (discrete or internal) with: https://github.com/Quackdoc/waydroid-scripts/blob/main/waydroid-choose-gpu.sh
    waydroid.enable = true;

    podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };

    containers = {
      enable = true;
    };

    # virtualbox.host.enable = true;
    # virtualbox.host.enableExtensionPack = true; # Requires previous, will compile all of vbox if enabled!

    libvirtd = {
      enable = true;

      qemu = {
        # Fucking.... ceph... also. so sorry y'all at nixpkgs, noob momence go brr.
        package = pkgs-stable.qemu;

        swtpm.enable = true;

        #ovmf = {
        #  enable = true;
        #  packages = [(pkgs.OVMF.override {
        #    secureBoot = true;
        #    tpmSupport = true;
        #  }).fd];
        #};

        verbatimConfig = ''
 					user = "reboot"

 					cgroup_device_acl = [
				    "/dev/null", "/dev/full", "/dev/zero",
				    "/dev/random", "/dev/urandom",
				    "/dev/ptmx", "/dev/kvm", "/dev/kqemu",
				    "/dev/rtc","/dev/hpet", "/dev/vfio/vfio",
						"/dev/kvmfr0", "/run/user/1000/pipewire-0"
 					]
				'';
      };
    };

    appvm = {
      enable = true;
      user = "reboot";
    };

    spiceUSBRedirection.enable = true;
  };

  programs = {
    anime-game-launcher.enable = true; # Adds launcher and /etc/hosts rules
    anime-games-launcher.enable = true;
    honkers-railway-launcher.enable = true;
    honkers-launcher.enable = true;
    wavey-launcher.enable = true;
    sleepy-launcher.enable = true;

    neovim = {
      withPython3 = true;
      withRuby = true;
      viAlias = true;
      vimAlias = true;
      defaultEditor = true;
    };

    virt-manager.enable = true;
    nbd.enable = true;
    xwayland.enable = true;
    hyprland.enable = true;
    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # mtr.enable = true;

    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      gamescopeSession.enable = true;
      protontricks.enable = true;
    };

    gamemode.enable = true;
    dconf.enable = true;

    java = {
      binfmt = true;
      enable = true;
    };
  };

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
      xdg-desktop-portal-hyprland
    ];

    config = {
      common = {
        default = [ "kde" ];
      };

      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = "kde";
      };
    };
  };

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };

    monado = {
      enable = true;
      # SteamVR is what we prefer, but it's nice to have options.
      defaultRuntime = false;
    };

    wivrn = {
      enable = true;
      openFirewall = true;
    };

    harmonia.cache = {
      enable = true;
      signKeyPaths = [ "/var/secrets/cache-private-key.pem" ];
      settings = {
        bind = "[::]:5000"; # Listens on all interfaces (IPv4 & IPv6) on port 5000
      };
    };

    zerotierone = {
      enable = true;

      joinNetworks = [
        "56374ac9a475ea79"
      ];
    };

    pulseaudio.enable = false; # This is a pipewire-based system!
    hardware.openrgb.enable = true;

    btrfs.autoScrub = {
      enable = true;
      interval = "weekly";
      fileSystems = [ "/" "/data/bulk" ];
    };

    libinput.enable = true;
    pcscd.enable = true;

    udev = {
      packages = with pkgs; [
        qmk-udev-rules
        probe-rs-tools
        (writeTextFile {
          name = "rotatrix-udev-rules";
          destination = "/etc/udev/rules.d/70-rotatrix.rules";
          text = ''
            # Rotatrix — grant the active desktop session r/w on the device's hidraw nodes.
            KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2e8a", ATTRS{idProduct}=="1108", MODE="0660", TAG+="uaccess"
          '';
        })
      ];

      extraRules = ''
        # Windows HWAccel KVM
        SUBSYSTEM=="kvmfr", MODE="0660", GROUP="kvm"

        # Let superusers just use USB however.
        SUBSYSTEM=="usb", MODE="0660", GROUP="wheel"

				ACTION=="add", ATTR{idVendor}=="0bda", ATTR{idProduct}=="1a2b", RUN+="${lib.getExe pkgs.usb-modeswitch} -K -v 0bda -p 1a2b"

				# Force flush bytes to usb block devices.
				ACTION=="add", SUBSYSTEM=="block", SUBSYSTEMS=="usb", ATTR{bdi/max_bytes}="16777216", ATTR{bdi/strict_limit}="1"

        KERNEL=="event*", SUBSYSTEM=="input", MODE="0660", GROUP="input", TAG+="uaccess"
        KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", MODE:="0660", GROUP:="input", TAG+="uaccess"
      '';
    };

    # Write caching on removeable drives is bad.
    udisks2.settings = {
      "mount_options.conf" = {
        vfat = {
          defaults = "uid=$UID,gid=$GID,shortname=mixed,utf8=1,showexec,flush";
          allow = "uid=$UID,gid=$GID,flush,utf8,shortname,umask,dmask,fmask,codepage,iocharset";
        };
        exfat = {
          defaults = "uid=$UID,gid=$GID,iocharset=utf8,errors=remount-ro,sync";
          allow = "uid=$UID,gid=$GID,sync,iocharset,errors";
        };
        ntfs = {
          defaults = "uid=$UID,gid=$GID,windows_names,sync";
          allow = "uid=$UID,gid=$GID,sync,windows_names";
        };
      };
    };

    ratbagd.enable = true;
    k3s.enable = true;
    teamviewer.enable = true;

    printing = {
      enable = true;

      drivers = with pkgs; [
        brlaser
        brgenml1lpr
        brgenml1cupswrapper
      ];
    };

    kubo = {
      enable = true;

      settings.Addresses = {
        API = [ "/ip4/127.0.0.1/tcp/5001" ];

        Swarm = [
          "/ip4/0.0.0.0/tcp/4001"
          "/ip6/::/tcp/4001"
          "/ip4/0.0.0.0/udp/4001/quic-v1"
          "/ip4/0.0.0.0/udp/4001/quic-v1/webtransport"
          "/ip6/::/udp/4001/quic-v1"
          "/ip6/::/udp/4001/quic-v1/webtransport"
        ];
      };
    };

    sunshine = {
      enable = true;
      autoStart = true;
      openFirewall = true;
      capSysAdmin = true;

      applications = {
        apps = [
          {
            name = "1080p Desktop";
            prep-cmd = [
              {
                do = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor output.HDMI-A-1.disable output.DP-3.position.0,0";
                undo = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor output.HDMI-A-1.enable output.DP-3.enable output.HDMI-A-1.priority.2 output.HDMI-A-1.position.0,0 output.DP-3.position.1920,0 output.DP-3.priority.1";
              }
            ];
            exclude-global-prep-cmd = "false";
            auto-detach = "true";
          }
        ];
      };
    };

    desktopManager.plasma6.enable = true;

    displayManager = {
      defaultSession = "plasma";
    };

    xserver = {
      enable = true;
      # Prefer AMD GPUs over Nvidia over the modesetting over just fbdev. (But if one of the accelerators dies, use software rendering I guess.)
      # videoDrivers = [ "amdgpu" "nvidia" "modesetting" "fbdev" ];

      xkb = {
        layout = "us";
        variant = "";
      };

      displayManager = {
        lightdm = {
          greeter.enable = true;
          greeters.gtk.enable = true;
        };
      };
    };

    # displayManager.sddm.enable = true; # Not broken anymore probably, I'm just too lazy to deal with it.
    spice-autorandr.enable = true;

    avahi.settings.publish = {
      "disable-user-service-publishing" = false;
      "publish-addresses" = true;
    };

    # https://nixos.wiki/wiki/IOS
    usbmuxd = {
      enable = true;
      package = pkgs.usbmuxd2;
    };

    flatpak = {
      enable = true;

      packages = [
        "dev.vencord.Vesktop"
        "net.davidotek.pupgui2"
        "com.github.tchx84.Flatseal"
        "org.signal.Signal"
        "io.github.hydrusnetwork.hydrus"
      ];
    };

    i2pd = {
      enable = true;
    };

    yggdrasil = {
      enable = true;
    };
  };

  environment = {
    etc = {
      "crypttab".text = ''
        cryptbulk UUID=89f7165a-796e-446d-9fce-6c3161c65ca0 /etc/cryptkey/bulk.key luks,discard
      '';
    };

    sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD";
    };

    variables = {
      RUSTICL_ENABLE = "radeonsi";
    };

    systemPackages =
      (with pkgs; [
        # Utils
        cryptsetup
        vim
        neovim
        busybox
        wget
        file
        xxd
        unzip
        zip
        progress
        tldr
        eza
        fastfetch
        btop
        htop
        at
        tmux
        starship
        fortune
        lolcat
        screen
        git
        signify
        cachix
        solaar
        arrpc

        # Shells
        zsh
        bash

        # System
        man-pages
        glibcInfo
        stdmanpages
        c-intro-and-ref
        tkman
        wikiman
        stdman
        texinfo
        nixpkgs-manual
        wl-clipboard
        gnupg
        sops
        rops
        libnotify
        appimage-run
        xhost
        glfw
        freetype
        vulkan-headers
        vulkan-loader
        vulkan-validation-layers
        vulkan-tools # vulkaninfo
        rocmPackages.rocminfo
        clinfo
        alsa-utils
        fluidsynth
        soundfont-fluid
        soundfont-arachno
        soundfont-ydp-grand
        soundfont-generaluser-gs
        x42-gmsynth
        direnv

        # Hardware
        pciutils
        dmidecode
        usbutils
        probe-rs-tools
        can-utils
        libva-utils
        pmutils
        refind
        efibootmgr
        smartmontools
        mesa-demos
        piper
        openrgb-with-all-plugins

        # Network
        nmap
        socat
        openssl
        speedtest-cli

        # FS Manipulation
        btrfs-progs
        btrbk
        fuzzel
        sshfs
        exfat
        ntfs3g
        cifs-utils
        go-mtpfs
        libimobiledevice
        ifuse

        # Python
        # python3Full

        # Global Apps
        firefox
        alacritty
        qpwgraph

        # media manipulation
        mpv
        imagemagickBig
        ffmpeg

        # Services
        sunshine
        zerotierone
        syncthing
        nicotine-plus

        # Alt DE
        waybar
        wofi
        wpaperd
        hyprlock
        hyprcursor
        hypridle
        dunst
        kitty
        kitty-img
        kitty-themes

        # QT
        kdePackages.qt6ct
        kdePackages.breeze
        libsForQt5.qt5ct
        kdePackages.breeze-gtk
        kdePackages.kdialog

        # VMs and Containers
        dive
        podman-tui
        docker-compose
        podman-compose
        virtiofsd
        appvm
      ])
      ++ (with pkgs-stable; [
        qemu_full
      ]);
  };

  users.groups.plugdev = { };
  users.users.reboot.extraGroups = [ "plugdev" ];
}
