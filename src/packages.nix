{ pkgs, ... }:

let
  user = import ./user.nix;
  duf = pkgs.writeShellScriptBin "duf" ''
    exec ${pkgs.duf}/bin/duf --theme ansi "$@"
  '';
  lsd = pkgs.symlinkJoin {
    name = "lsd";
    paths = [ pkgs.lsd ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/lsd --set XDG_CONFIG_HOME ${pkgs.linkFarm "lsd-config" { lsd = ./.config/lsd; }}
    '';
  };
in
{
  environment.systemPackages = with pkgs; [
    btop
    coreutils-full
    duf
    dust
    fd
    lf
    lsd
    nix-search
    nix-your-shell
    p7zip
    python314Packages.subliminal
    rar
    starship
  ];
}
