{ pkgs, lib, modulesPath, ... }:

let
  trustedKeys = [
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCcdyTFr3H+uALgRrfbl0xvRWQQXV7BLO/oOd0Sgxr7bTN9muupo4Yf9ZCglbT8eHnRdNYmkmllWIjHH3E2izP7WSe2TNQITBMoMODiTdTPXAy3qXeLXD9Nant67d5CtkqgpOd0ObDhaupFbsNDVSJ2S7hox0Xohgg6rPmHpik4MojzmM46rTV8wqXaSzxYpaQlbUM1UurWzJPGx6smiQbVFIgckp4FnDdaAupSWC38/QyeZBhL3ZJ0h79lNUZDCxjQK/IF7PWhkZrmGVYyjVk/xEIS4QRvvlT0vIDFMcDVA0U2380JnifB83C5y+2hzMmJrdAWLtrOw0ebcZgDXPXP0/8Kk5Lqjbi9n8bx1zhLaplsCMqQyczXcw8Emo8YOWpUrgfAO607W5sJPM32V3cx0OoH7J6thcO7HHP2t+NnRofLvAwHUyZbg+3Hc8KU9TsPBTmx0xNYrGgglMYMDzi7FdOBcE7ZGrVy96PFZrmrRIY/YffcQNXE48OMVMoyRzKTgMXIHxuAZN0E4UAkMoA52kU6JfVzRAgqsUPSU+0smRLSppLO+cOXP/rrltjsIokXAS9kUMLxb5VjbzHMsYszQ2SnQfBGIApxq0l8iRRhfZ04KQmkfnluy7NGrPz77Pt/gj6oAGkXOaNj/5hORNwsk7+Acx385GqyXuZOkLuDBw=="
  ];
in
{
  imports = [
    "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
  ];

  sdImage.compressImage = true;

  boot = {
    kernelPackages = lib.mkForce pkgs.linuxPackages;
    extraModulePackages = lib.mkForce [ ];
    loader.grub.enable = false;
    loader.generic-extlinux-compatible.enable = true;
    tmp.useTmpfs = true;
    supportedFilesystems.zfs = lib.mkForce false;

    extraModprobeConfig = ''
      options brcmfmac roamoff=1 feature_disable=0x82000
    '';
  };

  networking = {
    firewall = {
      allowedTCPPorts = [ 631 ];
      allowedUDPPorts = [ 5353 ];
    };
  };

  # Explicitly disable 802.11 power saving on wlan0 via udev when the interface appears
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="net", KERNEL=="wlan0", RUN+="${pkgs.iw}/bin/iw dev wlan0 set power_save off"
  '';

  services = {
    printing = {
      enable = true;
      drivers = [ pkgs.brlaser ];
      listenAddresses = [ "*:631" ];
      allowFrom = [ "all" ];
      browsing = true;
      defaultShared = true;
      openFirewall = true;
    };

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;

      settings = {
        server = {
          allow-interfaces = [ "wlan0" "eth0" ];
          use-ipv4 = true;
          use-ipv6 = true;
          disallow-other-stacks = true;
          ratelimit-interval-usec = 1000000;
          ratelimit-burst = 1000;
        };

        publish = {
          disable-publishing = false;
          disable-user-service-publishing = false;
          publish-addresses = true;
          publish-workstation = true;
        };

        wide-area = {
          enable-wide-area = false;
        };
      };
    };

    openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };

    journald.settings.Journal = {
      Storage = "volatile";
      RuntimeMaxUse = "32M";
    };
  };

  users.users = {
    root.openssh.authorizedKeys.keys = trustedKeys;

    "reboot" = {
      isNormalUser = true;
      extraGroups = [ "wheel" "lpadmin" ];
      openssh.authorizedKeys.keys = trustedKeys;
    };
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  home-manager.users.reboot.home.stateVersion = "26.05";
}
