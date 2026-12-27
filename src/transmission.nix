{ pkgs, lib, ... }:

{
  services.transmission = {
    enable = true;
    user = "transmission";
    group = "transmission";
    openRPCPort = true;
    openPeerPorts = true;
    webHome = "${pkgs.trgui-ng-web}";
    settings = {
      rpc-bind-address = "0.0.0.0";
      rpc-whitelist = "*";
      download-dir = "/away/main/Downloads/TRANSMISSION/complete/";
      incomplete-dir = "/away/main/Downloads/TRANSMISSION/incomplete/";
      incomplete-dir-enabled = true;
      umask = "002";
      download-queue-size = 1;
      queue-stalled-enabled = true;
      queue-stalled-minutes = 10;
    };
  };
  users.users.transmission.extraGroups = [ "users" ];
  systemd.services = {
      transmission-directories = {
      description = "Create transmission download directories";
      requires = [ "away-main.mount" ];
      after = [ "away-main.mount" ];
      serviceConfig = {
        Type = "oneshot";
        User = "root";
        RemainAfterExit = true;
      };
      script = ''
        install -d -o raf -g users -m 2775 \
          /away/main/Downloads/TRANSMISSION \
          /away/main/Downloads/TRANSMISSION/complete \
          /away/main/Downloads/TRANSMISSION/incomplete
      '';
    };
    transmission = {
      serviceConfig = {
        ReadWritePaths = [ "/away/main/Downloads/TRANSMISSION" ];
        UMask = lib.mkForce "0002";
      };
      requires = [
        "away-main.mount"
        "transmission-directories.service"
      ];
      after = [
        "away-main.mount"
        "transmission-directories.service"
      ];
    };
  };
  system.activationScripts.transmission-directories = {
    text = "${pkgs.systemd}/bin/systemctl start transmission-directories.service";
  };
}
