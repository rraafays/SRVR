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
  systemd = {
    tmpfiles.rules = [
      "d /away/main/Downloads/SOULSEEK 2775 raf users -"
      "d /away/main/Downloads/SOULSEEK/complete 2775 raf users -"
      "d /away/main/Downloads/SOULSEEK/incomplete 2775 raf users -"
    ];
    services.slskd = {
      serviceConfig = {
        ReadWritePaths = [
          "/away/main/Downloads/SOULSEEK"
          "/away/main/Downloads/SOULSEEK/complete"
          "/away/main/Downloads/SOULSEEK/incomplete"
        ];
        BindPaths = [ "/away/main/Downloads/SOULSEEK" ];
      };
      requires = [ "away-main.mount" "systemd-tmpfiles-setup.service" ];
      after = [ "away-main.mount" "systemd-tmpfiles-setup.service" ];
    };
  };
}
