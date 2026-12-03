{ pkgs, ... }:

{
  programs.firefox.enable = true;
programs.monolith.niriConfig = false;
programs.monolith.browser = false;
  # Zapret — обход блокировок (Discord / YouTube)
  services.zapret-rust.enable = true;
  # Throne (прокси-клиент) с флагом Wayland
  programs.throne = {
    enable = true;
    tunMode.enable = true;

    package = pkgs.symlinkJoin {
      name = "throne-wayland";
      paths = [ pkgs.throne ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        for bin in $out/bin/*; do
          wrapProgram "$bin" --add-flags "-platform wayland"
        done
      '';
    };
  };
}
