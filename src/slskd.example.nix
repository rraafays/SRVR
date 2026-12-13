{ pkgs, ... }:

{
  services.slskd = {
    environmentFile = pkgs.writeText "slskd.env" ''
      SLSKD_SLSK_USERNAME=
      SLSKD_SLSK_PASSWORD=
    '';
    enable = true;
    user = "slskd";
    group = "slskd";
    openFirewall = true;
    settings = {
      web.authentication.disabled = true;
      shares.directories = [ "/away/main/Music/" ];
      directories = {
        downloads = "/away/main/Downloads/SOULSEEK/complete/";
        incomplete = "/away/main/Downloads/SOULSEEK/incomplete/";
      };
    };
  };

  users.users.slskd.extraGroups = [ "users" ];
  systemd.services = {
      slskd-directories = {
      description = "Create slskd download directories";
      requires = [ "away-main.mount" ];
      after = [ "away-main.mount" ];
      serviceConfig = {
        Type = "oneshot";
        User = "root";
        RemainAfterExit = true;
      };
      script = ''
        install -d -o raf -g users -m 2775 \
          /away/main/Downloads/SOULSEEK \
          /away/main/Downloads/SOULSEEK/complete \
          /away/main/Downloads/SOULSEEK/incomplete
      '';
    };
    slskd = {
      serviceConfig = {
        ReadWritePaths = [ "/away/main/Downloads/SOULSEEK" ];
        UMask = "0002";
      };
      requires = [
        "away-main.mount"
        "slskd-directories.service"
      ];
      after = [
        "away-main.mount"
        "slskd-directories.service"
      ];
    };
  };
  system.activationScripts.slskd-directories = {
    text = "${pkgs.systemd}/bin/systemctl start slskd-directories.service";
  };
}

