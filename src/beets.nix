{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ beets imagemagick ];
  environment.variables.BEETSDIR = "/away/main/Music/.beets/";
  environment.etc."beets/config.yaml".text = ''
    directory: /away/main/Music
    threaded: yes
    original_date: yes

    import:
      write: yes
      copy: yes
      move: no
      log: /away/main/Music/.beets/import.log

    plugins:
      - musicbrainz
      - discogs
      - fetchart
      - embedart
      - hook
      - edit

    art_filename: max_cover

    embedart:
      auto: yes

    fetchart:
      deinterlace: yes
      cover_format: JPEG

    paths:
      default: $albumartist/$year - $album%aunique{}/$track - $title
      singleton: Non-Album/$artist/$year - $title
      comp: Compilations/$year - $album%aunique{}/$track - $title

    hook:
      hooks:
        - event: album_imported
          command: 'magick "{album.path}/max_cover.jpg" -resize 200x200^ -gravity center -extent 200x200 -interlace none "{album.path}/cover.jpg"'
  '';
}
