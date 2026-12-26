#!/usr/bin/env python3
import pathlib
import sys

p = pathlib.Path(sys.argv[1])
s = p.read_text()

old = '''    # (Monolith draws the wallpaper on the background layer: DriftWM's own would be over it)
    bg = c.get("background") if isinstance(c.get("background"), dict) else {}
    bg["type"] = "none"
    c["background"] = bg
'''

new = '''    # NixOS/DriftWM: Monolith's layer-shell wallpaper is hidden by a DriftWM window
    # rule. Keep DriftWM's own declarative background from my-config.toml (shader /
    # tile / ...): it is drawn in canvas coordinates and pans/zooms seamlessly with
    # the camera, unlike the static screen-anchored layer-shell surface.
    bg = c.get("background") if isinstance(c.get("background"), dict) else {}
    c["background"] = bg
'''

if old not in s:
    raise SystemExit("drift_conf.py: expected background block not found")
p.write_text(s.replace(old, new, 1))
