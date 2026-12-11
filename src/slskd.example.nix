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
      directories.downloads = "/away/main/Downloads/";
    };
  };
}
