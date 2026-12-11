{ pkgs, ... }:

{
  services.slskd = {
    enable = true;
    user = "slskd";
    group = "slskd";
    openFirewall = true;
    settings.web.authentication.disabled = true;
    environmentFile = pkgs.writeText "slskd.env"
    ''
    SLSKD_SLSK_USERNAME=
    SLSKD_SLSK_PASSWORD=
    '';
  };
}
