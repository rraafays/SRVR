{ ... }:

{
  services.slskd = {
    enable = true;
    user = "slskd";
    group = "slskd";
    openFirewall = true;
  };
}
