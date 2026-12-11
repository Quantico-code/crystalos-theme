#!/usr/bin/env python3
"""Draw the CrystalOS Plasma style SVGs.

Run from the theme folder:  python3 tools/make-svgs.py
Every file is a nine-slice frame: eight edge pieces, a centre, a soft wide
shadow band, a bright hairline on the top edge and the hint Plasma needs to
stretch the borders.
"""

import os

OUT = "desktoptheme/CrystalOS"


def corner_paths(x, y, r, w, h):
    xr, yb = x + r, y + h
    return {
        "topleft": f"M {x},{y+r} A {r},{r} 0 0 1 {x+r},{y} L {x+r},{y+r} Z",
        "topright": f"M {xr-r},{y} A {r},{r} 0 0 1 {x+w},{y+r} L {xr-r},{y+r} Z",
        "bottomright": f"M {x+w},{yb-r} A {r},{r} 0 0 1 {x+w-r},{yb} L {x+w-r},{yb-r} Z",
        "bottomleft": f"M {x},{yb-r} A {r},{r} 0 0 1 {x+r},{yb} L {x+r},{yb-r} Z",
    }


def arc_paths(x, y, r, w, h):
    xr, yb, x2 = x + r, y + h, x + w
    return {
        "topleft": f"M {x},{y+r} A {r},{r} 0 0 1 {x+r},{y}",
        "topright": f"M {x2-r},{y} A {r},{r} 0 0 1 {x2},{y+r}",
        "bottomright": f"M {x2},{yb-r} A {r},{r} 0 0 1 {x2-r},{yb}",
        "bottomleft": f"M {x},{yb-r} A {r},{r} 0 0 1 {x+r},{yb}",
    }


def frame_svg(fill, fill_op, stroke, stroke_op, radius, w, h, margin, shadow_op, title):
    W, H = w + 2 * margin, h + 2 * margin
    x = y = margin
    x2, yb = x + w, y + h
    cp = corner_paths(x, y, radius, w, h)
    ap = arc_paths(x, y, radius, w, h)
    s = []
    s.append('<?xml version="1.0" encoding="UTF-8"?>')
    s.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">')
    s.append(f'  <title>{title}</title>')
    s.append('  <defs>')
    s.append('    <linearGradient id="shadowTop" x1="0" y1="0" x2="0" y2="1">')
    s.append('      <stop offset="0" stop-color="#000000" stop-opacity="0"/>')
    s.append('      <stop offset="0.55" stop-color="#000000" stop-opacity="%s"/>' % round(float(shadow_op) * 0.35, 3))
    s.append(f'      <stop offset="1" stop-color="#000000" stop-opacity="{shadow_op}"/>')
    s.append('    </linearGradient>')
    s.append('    <linearGradient id="shadowBottom" x1="0" y1="1" x2="0" y2="0">')
    s.append('      <stop offset="0" stop-color="#000000" stop-opacity="0"/>')
    s.append('      <stop offset="0.55" stop-color="#000000" stop-opacity="%s"/>' % round(float(shadow_op) * 0.35, 3))
    s.append(f'      <stop offset="1" stop-color="#000000" stop-opacity="{shadow_op}"/>')
    s.append('    </linearGradient>')
    s.append('    <linearGradient id="shadowLeft" x1="0" y1="0" x2="1" y2="0">')
    s.append('      <stop offset="0" stop-color="#000000" stop-opacity="0"/>')
    s.append('      <stop offset="0.55" stop-color="#000000" stop-opacity="%s"/>' % round(float(shadow_op) * 0.35, 3))
    s.append(f'      <stop offset="1" stop-color="#000000" stop-opacity="{shadow_op}"/>')
    s.append('    </linearGradient>')
    s.append('    <linearGradient id="shadowRight" x1="1" y1="0" x2="0" y2="0">')
    s.append('      <stop offset="0" stop-color="#000000" stop-opacity="0"/>')
    s.append('      <stop offset="0.55" stop-color="#000000" stop-opacity="%s"/>' % round(float(shadow_op) * 0.35, 3))
    s.append(f'      <stop offset="1" stop-color="#000000" stop-opacity="{shadow_op}"/>')
    s.append('    </linearGradient>')
    s.append('    <radialGradient id="shadowCorner" cx="0.5" cy="0.5" r="0.5">')
    s.append(f'      <stop offset="0" stop-color="#000000" stop-opacity="{shadow_op}"/>')
    s.append('      <stop offset="1" stop-color="#000000" stop-opacity="0"/>')
    s.append('    </radialGradient>')
    # Bright hairline that fades out at both ends, like light on a glass edge.
    s.append('    <linearGradient id="edge" x1="0" y1="0" x2="1" y2="0">')
    s.append('      <stop offset="0" stop-color="#A8F0DC" stop-opacity="0"/>')
    s.append('      <stop offset="0.12" stop-color="#A8F0DC" stop-opacity="0.30"/>')
    s.append('      <stop offset="0.5" stop-color="#EAF6F2" stop-opacity="0.55"/>')
    s.append('      <stop offset="0.88" stop-color="#A8F0DC" stop-opacity="0.30"/>')
    s.append('      <stop offset="1" stop-color="#A8F0DC" stop-opacity="0"/>')
    s.append('    </linearGradient>')
    s.append('  </defs>')

    # Wide soft shadow under the glass.
    s.append('  <g id="shadow-topleft"><rect x="0" y="0" width="%d" height="%d" fill="url(#shadowCorner)"/></g>' % (margin, margin))
    s.append('  <g id="shadow-top"><rect x="%d" y="0" width="%d" height="%d" fill="url(#shadowTop)"/></g>' % (margin, w, margin))
    s.append('  <g id="shadow-topright"><rect x="%d" y="0" width="%d" height="%d" fill="url(#shadowCorner)"/></g>' % (x2, margin, margin))
    s.append('  <g id="shadow-left"><rect x="0" y="%d" width="%d" height="%d" fill="url(#shadowLeft)"/></g>' % (margin, margin, h))
    s.append('  <g id="shadow-right"><rect x="%d" y="%d" width="%d" height="%d" fill="url(#shadowRight)"/></g>' % (x2, margin, margin, h))
    s.append('  <g id="shadow-bottomleft"><rect x="0" y="%d" width="%d" height="%d" fill="url(#shadowCorner)"/></g>' % (yb, margin, margin))
    s.append('  <g id="shadow-bottom"><rect x="%d" y="%d" width="%d" height="%d" fill="url(#shadowBottom)"/></g>' % (margin, yb, w, margin))
    s.append('  <g id="shadow-bottomright"><rect x="%d" y="%d" width="%d" height="%d" fill="url(#shadowCorner)"/></g>' % (x2, yb, margin, margin))

    # Glass fill, one element per nine-slice piece.
    s.append(f'  <g id="topleft"><path d="{cp["topleft"]}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<path d="{ap["topleft"]}" fill="none" stroke="{stroke}" stroke-opacity="{stroke_op}" stroke-width="1"/></g>')
    s.append(f'  <g id="top"><rect x="{x+radius}" y="{y}" width="{w-2*radius}" height="{radius}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<rect x="{x+radius}" y="{y}" width="{w-2*radius}" height="1.5" fill="url(#edge)"/>'
             f'<rect x="{x+radius}" y="{y+2}" width="{w-2*radius}" height="1" fill="#EAF6F2" fill-opacity="0.05"/></g>')
    s.append(f'  <g id="topright"><path d="{cp["topright"]}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<path d="{ap["topright"]}" fill="none" stroke="{stroke}" stroke-opacity="{stroke_op}" stroke-width="1"/></g>')
    s.append(f'  <g id="left"><rect x="{x}" y="{y+radius}" width="{radius}" height="{h-2*radius}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<rect x="{x}" y="{y+radius}" width="1" height="{h-2*radius}" fill="{stroke}" fill-opacity="{stroke_op}"/></g>')
    s.append(f'  <g id="center"><rect x="{x+radius}" y="{y+radius}" width="{w-2*radius}" height="{h-2*radius}" fill="{fill}" fill-opacity="{fill_op}"/></g>')
    s.append(f'  <g id="right"><rect x="{x2-radius}" y="{y+radius}" width="{radius}" height="{h-2*radius}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<rect x="{x2-1}" y="{y+radius}" width="1" height="{h-2*radius}" fill="{stroke}" fill-opacity="{stroke_op}"/></g>')
    s.append(f'  <g id="bottomleft"><path d="{cp["bottomleft"]}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<path d="{ap["bottomleft"]}" fill="none" stroke="{stroke}" stroke-opacity="{stroke_op}" stroke-width="1"/></g>')
    s.append(f'  <g id="bottom"><rect x="{x+radius}" y="{yb-radius}" width="{w-2*radius}" height="{radius}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<rect x="{x+radius}" y="{yb-1}" width="{w-2*radius}" height="1" fill="{stroke}" fill-opacity="{stroke_op}"/></g>')
    s.append(f'  <g id="bottomright"><path d="{cp["bottomright"]}" fill="{fill}" fill-opacity="{fill_op}"/>'
             f'<path d="{ap["bottomright"]}" fill="none" stroke="{stroke}" stroke-opacity="{stroke_op}" stroke-width="1"/></g>')

    s.append(f'  <g id="hint-stretch-borders"><rect x="{x+radius}" y="{y}" width="1" height="1" fill="none"/></g>')
    s.append('</svg>')
    return "\n".join(s) + "\n"


def write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(data)
    print(path, len(data))


# Panels and dialogs: 20 px corners, wide shadow, bright top hairline.
write(f"{OUT}/widgets/panel-background.svg",
      frame_svg("#0A222A", "0.62", "#A8F0DC", "0.20", 20, 184, 64, 12, "0.50", "CrystalOS panel"))
write(f"{OUT}/widgets/background.svg",
      frame_svg("#0A222A", "0.78", "#A8F0DC", "0.18", 20, 200, 120, 12, "0.42", "CrystalOS background"))
write(f"{OUT}/widgets/translucentbackground.svg",
      frame_svg("#123B44", "0.42", "#A8F0DC", "0.16", 20, 200, 120, 12, "0.34", "CrystalOS translucent background"))
write(f"{OUT}/widgets/opaquebackground.svg",
      frame_svg("#0A2028", "1", "#A8F0DC", "0.24", 20, 200, 120, 12, "0.0", "CrystalOS opaque background"))
write(f"{OUT}/widgets/tooltip.svg",
      frame_svg("#081C24", "0.94", "#A8F0DC", "0.24", 12, 160, 48, 10, "0.40", "CrystalOS tooltip"))
write(f"{OUT}/dialogs/background.svg",
      frame_svg("#0A222A", "0.88", "#A8F0DC", "0.22", 20, 220, 140, 12, "0.45", "CrystalOS dialog"))
