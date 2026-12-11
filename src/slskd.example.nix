{ pkgs, ... }:

{
  users.users.slskd.extraGroups = [ "users" ];
  services.slskd = {
    environmentFile = pkgs.writeText "slskd.env" ''
      SLSKD_SLSK_USERNAME=rraafays
      SLSKD_SLSK_PASSWORD=rraafays
    '';
    enable = true;
    user = "slskd";
    group = "slskd";
    openFirewall = true;
    settings = {
      web.authentication.disabled = true;
      directories = {
        complete = "/away/main/Downloads/SOULSEEK/complete";
        incomplete = "/away/main/Downloads/SOULSEEK/incomplete";
      };
    };
  };
  systemd = {
    tmpfiles.rules = [
      "z /away/main/Downloads/SOULSEEK 2775 slskd users -"
      "z /away/main/Downloads/SOULSEEK/incomplete 2775 slskd users -"
      "z /away/main/Downloads/SOULSEEK/complete 2775 slskd users -"
    ];
    services.slskd = {
      serviceConfig.ReadWritePaths = [ "/away/main/Downloads/SOULSEEK" ];
      requires = [ "away-main.mount" "systemd-tmpfiles-setup.service" ];
      after = [ "away-main.mount" "systemd-tmpfiles-setup.service" ];
    };
  };
}
