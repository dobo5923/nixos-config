{ pkgs }:

# Copies a declarative file into the user's home as a writable file, but only when the
# declarative content changes. Files Monolith owns at run time (settings, keymaps, colours,
# fastfetch config) can then be edited from its UI without fighting Home Manager, while editing
# the Nix source still updates them on the next activation (the previous live file is kept as
# <file>.before-nix).
pkgs.writeShellScriptBin "monolith-nix-seed" ''
  set -euo pipefail

  src="$1"
  dst="$2"
  mkdir -p "$(dirname "$dst")"

  hash="$(${pkgs.coreutils}/bin/sha256sum "$src" | ${pkgs.coreutils}/bin/cut -d' ' -f1)"
  stamp="$(dirname "$dst")/.$(basename "$dst").nix-hash"
  old=""
  [ -f "$stamp" ] && old="$(${pkgs.coreutils}/bin/cat "$stamp")"

  if [ -L "$dst" ]; then
    ${pkgs.coreutils}/bin/rm -f "$dst"
  fi

  if [ ! -f "$dst" ] || [ "$old" != "$hash" ]; then
    if [ -f "$dst" ] && ! ${pkgs.diffutils}/bin/cmp -s "$src" "$dst"; then
      ${pkgs.coreutils}/bin/cp -p "$dst" "$dst.before-nix" || true
    fi
    tmp="$dst.monolith-nix-new.$$"
    ${pkgs.coreutils}/bin/cp "$src" "$tmp"
    ${pkgs.coreutils}/bin/chmod u+w "$tmp"
    ${pkgs.coreutils}/bin/mv -f "$tmp" "$dst"
    printf '%s\n' "$hash" > "$stamp"
  fi
''
