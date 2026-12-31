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
    description = "Download English subtitles for new films";
    serviceConfig = {
      Type = "oneshot";
      User = "raf";
      ExecStart = pkgs.writeShellScript "subliminal-watcher" ''
        find /away/main/Films -type f \( \
          -iname "*.mkv" -o \
          -iname "*.mp4" -o \
          -iname "*.avi" -o \
          -iname "*.mov" \
        \) -print0 | while IFS= read -r -d "" file; do
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=en "$file"
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=es "$file"
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=zh-cn "$file"
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=zh-tw "$file"
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=kor "$file"
          ${pkgs.python314Packages.subliminal}/bin/subliminal download --force-embedded-subtitles --language=jp "$file"
        done
      '';
    };
  };
}
