{ pkgs, ... }:

let
  # Separate Ly session: driftwm (infinite canvas, no tiling/layers) with the
  # festive Caelestia-style Quickshell overlay. DRIFTWM_CONFIG points driftwm at
  # ~/.config/rice-caelestia/driftwm.toml so the main driftwm session stays untouched.
  sessionScript = pkgs.writeShellScript "driftwm-caelestia-session" ''
    set -u

    export DRIFTWM_CONFIG="$HOME/.config/rice-caelestia/driftwm.toml"
    export XDG_SESSION_DESKTOP="driftwm-caelestia"
    export XDG_CURRENT_DESKTOP="driftwm"
    export XDG_SESSION_TYPE="wayland"

    driftwm-session "$@"
    status=$?

    systemctl --user unset-environment \
      DRIFTWM_CONFIG XDG_SESSION_DESKTOP XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null || true
    exit "$status"
  '';

  sessionPackage = pkgs.runCommand "driftwm-caelestia-session" {
    passthru.providedSessions = [ "driftwm-caelestia" ];
  } ''
    mkdir -p "$out/bin" "$out/share/wayland-sessions"
    install -m755 ${sessionScript} "$out/bin/driftwm-caelestia-session"

    cat > "$out/share/wayland-sessions/driftwm-caelestia.desktop" <<EOF
    [Desktop Entry]
    Name=Driftwm Caelestia
    Comment=Infinite canvas driftwm with the festive Caelestia shell
    Exec=$out/bin/driftwm-caelestia-session
    Type=Application
    DesktopNames=driftwm;driftwm-caelestia
    EOF
  '';
in
{
  services.displayManager.sessionPackages = [ sessionPackage ];
}
