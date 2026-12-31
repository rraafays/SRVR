{ config, pkgs, ... }:

{
  systemd.paths.subliminal-watcher = {
    description = "Watch Films directory for new files";
    wantedBy = [ "multi-user.target" ];
    pathConfig = {
      PathModified = "/away/main/Films";
      Unit = "subliminal-watcher.service";
    };
  };

  systemd.services.subliminal-watcher = {
    environment = {
      SUBLIMINAL_PROVIDER_ADDIC7ED_USERNAME="";
      SUBLIMINAL_PROVIDER_ADDIC7ED_PASSWORD="";
      SUBLIMINAL_PROVIDER_OPENSUBTITLESCOM_USERNAME="";
      SUBLIMINAL_PROVIDER_OPENSUBTITLESCOM_PASSWORD="";
      SUBLIMINAL_PROVIDER_OPENSUBTITLESCOM_APIKEY="";
    };
    description = "Download subtitles for new films";
    serviceConfig = {
      Type = "exec";
      User = "raf";
      ExecStart = pkgs.writeShellScript "subliminal-watcher" ''
        find /away/main/Films -type f \( \
          -iname "*.mkv" -o \
          -iname "*.mp4" -o \
          -iname "*.avi" -o \
          -iname "*.mov" \
        \) -print0 | while IFS= read -r -d "" file; do
          ${pkgs.python314Packages.subliminal}/bin/subliminal download \
            --force-embedded-subtitles \
            --language=en \
            --language=es \
            --language=ja-jp \
            --language=kor \
            --language=zh-hans \
            --language=zh-hant \
            --language=zh-cn \
            --language=zh-gb \
            --language=zh-hk \
            --language=zh-mo \
            --language=zh-my \
            --language=zh-sg \
            --language=zh-tw \
            --language=zh-us \
            --language=zho-gb \
            --language=zho-us \
            --verbose \
            "$file"
        done
      '';
    };
  };
}
