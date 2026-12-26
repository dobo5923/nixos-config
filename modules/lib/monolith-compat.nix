{ pkgs, monolith }:

# Copy Monolith's package output and patch the DriftWM config generator. The Rust
# binary stays the same; only drift_conf.py changes: on DriftWM it lets DriftWM
# draw the current wallpaper as a canvas-tiled background (so it pans/zooms with
# the camera) instead of forcing background.type = "none" for Monolith's static
# layer-shell wallpaper.
pkgs.runCommand "monolith-nixos-compat" {
  nativeBuildInputs = [ pkgs.python3 ];
} ''
  cp -a ${monolith} $out
  chmod -R u+w $out
  python3 ${./patch-monolith.py} $out/share/monolith/shell/scripts/drift_conf.py
''
