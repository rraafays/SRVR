{ config, ... }:

let
  user = import ./src/user.nix;
  version = "26.11";
in
{
  imports = [
    ./hardware-configuration.nix
    ./src/editor.nix
    ./src/languages.nix
    ./src/packages.nix
    ./src/shell.nix
    ./src/timezone.nix
    ./src/slskd.nix
    ./src/beets.nix
    ./src/mnamer.nix
    ./src/transmission.nix
    ./src/subliminal.nix
  ];

  environment.sessionVariables = {
    GOPATH = "$HOME/.go";
  };

  boot = {
    loader.grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true;
      configurationLimit = 10;
    };
    loader.efi = {
      efiSysMountPoint = "/boot";
      canTouchEfiVariables = true;
    };
  };

  networking = {
    hostName = "SRVR";
    wireless.enable = true;
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 5030 9091 ];
      allowedUDPPorts = [ ];
    };
  };

  nix.settings.auto-optimise-store = true;
  nixpkgs.config.allowUnfree = true;
  powerManagement.cpuFreqGovernor = "performance";
  system = {
    stateVersion = version;
    autoUpgrade = {
      enable = true;
      channel = "https://channels.nixos.org/nixos-${version}";
      dates = "08:00";
      operation = "switch";
      runGarbageCollection = true;
    };
  };

  services = {
    udisks2.enable = true;
    openssh = {
      enable = true;
      settings.AcceptEnv = [
        "LANG"
        "LC_*"
        "LC_ALL"
        "LANGUAGE"
        "XMODIFIERS"
      ];
    };
  };

  security = {
    sudo = {
      enable = true;
      extraConfig = ''
        Defaults lecture = never
        Defaults pwfeedback
      '';
    };
    polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (subject.isInGroup("wheel") &&
            (action.id == "org.freedesktop.udisks2.filesystem-mount-other-seat" ||
             action.id == "org.freedesktop.udisks2.filesystem-unmount-others"))
          return polkit.Result.YES;
      });
    '';
  };

  users.users.${user.name} = {
    isNormalUser = true;
    description = user.name;
    extraGroups = [
      "networkmanager"
      "video"
      "wheel"
    ];
  };

  documentation = {
    enable = true;
    dev.enable = true;
    doc.enable = true;
    info.enable = true;
    nixos = {
      enable = true;
      includeAllModules = true;
    };
    man = {
      man-db.enable = true;
      mandoc.enable = false;
      cache = {
        enable = true;
        generateAtRuntime = true;
      };
    };
  };
}
