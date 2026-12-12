{ config, lib, pkgs, ... }:

let
  configPath = "/etc/mnamer/config.json";
  mnamer = pkgs.runCommand "mnamer-configured" {
    nativeBuildInputs = [ pkgs.makeWrapper ];
  } ''
    mkdir -p "$out/bin"
    makeWrapper ${pkgs.mnamer}/bin/mnamer "$out/bin/mnamer" \
      --add-flags "--config-path=${configPath}"
  '';
  mnamerConfig = {
    api_key_omdb = null;
    api_key_tmdb = null;
    api_key_tvdb = null;
    api_key_tvmaze = null;
    batch = false;
    episode_api = "tvmaze";
    episode_directory = "/away/main/Series/{series}/{season:02}/";
    episode_format = "{date} {episode:02} - {title}.{extension}";
    hits = 100;
    ignore = [
      ".*sample.*"
      "^RARBG.*"
    ];
    language = null;
    lower = false;
    mask = [
      ".avi"
      ".m4v"
      ".mp4"
      ".mkv"
      ".ts"
      ".wmv"
      ".srt"
      ".idx"
      ".sub"
    ];
    movie_api = "tmdb";
    movie_directory = "/away/main/Movies/{year} - {name}";
    movie_format = "{name}.{extension}";
    no_guess = true;
    no_overwrite = true;
    no_style = false;
    recurse = true;
    replace_after = {};
    replace_before = {};
    scene = false;
    verbose = false;
  };
in
{
  environment.systemPackages = [ mnamer ];
  environment.etc."mnamer/config.json" = {
    text = builtins.toJSON mnamerConfig;
    mode = "0644";
  };
  systemd.services = {
      media-directories = {
      description = "Create Films & Series directories";
      requires = [ "away-main.mount" ];
      after = [ "away-main.mount" ];
      serviceConfig = {
        Type = "oneshot";
        User = "root";
        RemainAfterExit = true;
      };
      script = ''
        install -d -o raf -g users -m 2775 \
          /away/main/Films/ \
          /away/main/Series/
      '';
    };
  };
  system.activationScripts.media-directories = {
    text = "${pkgs.systemd}/bin/systemctl start media-directories.service";
  };
}
