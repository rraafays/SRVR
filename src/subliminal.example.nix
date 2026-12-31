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
        set -u
        
        mapfile -d "" -t files < <(
          find /away/main/Films -type f \( \
            -iname "*.mkv" -o \
            -iname "*.mp4" -o \
            -iname "*.avi" -o \
            -iname "*.mov" \
          \) -print0
        )

        echo "Found ''${#files[@]} video files"
        for file in "''${files[@]}"; do
          echo ""
          echo "=========================================="
          echo "Processing: $file"
          echo "=========================================="
          if ! ${pkgs.python314Packages.subliminal}/bin/subliminal download \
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
            --verbose \
            "$file"; then
            echo "WARNING: Subliminal failed for $file"
          fi

          dir="$(dirname "$file")"
          stem="$(basename "''${file%.*}")"

          for tw in "$dir/$stem".zh-TW.* "$dir/$stem".zh-Hant.*; do
            [ -f "$tw" ] || continue
            cn="''${tw//zh-TW/zh-cn}"
            cn="''${cn//zh-Hant/zh-hans}"
            [ -f "$cn" ] && continue
            echo "OpenCC: $tw -> $cn"
            if ! ${pkgs.opencc}/bin/opencc -c t2s.json -i "$tw" -o "$cn"; then
              echo "WARNING: OpenCC failed for $tw"
            fi
          done

          for cn in "$dir/$stem".zh-cn.* "$dir/$stem".zh-hans.*; do
            [ -f "$cn" ] || continue
            py="''${cn//zh-cn/zh-py}"
            py="''${py//zh-hans/zh-py}"
            [ -f "$py" ] && continue
            echo "Pinyin: $cn -> $py"
            if ! ${pkgs.python314Packages.pypinyin}/bin/pypinyin \
              "$(${pkgs.coreutils}/bin/cat "$cn")" > "$py"; then
              echo "WARNING: Pypinyin failed for $cn"
              ${pkgs.coreutils}/bin/rm -f "$py"
            fi
          done
          echo "Finished: $file"
        done
        echo ""
        echo "All ''${#files[@]} video files processed."
      '';
    };
  };
}
