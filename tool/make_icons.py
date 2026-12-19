"""Draws the Qolqanat launcher icon, adaptive layers and splash mark.

Same geometry as lib/ds/logo.dart (1024 grid). Run: python3 tool/make_icons.py
"""
import math
from PIL import Image, ImageDraw

FOREST = (0x12, 0x3D, 0x2B, 255)
ACCENT = (0x43, 0xA8, 0x79, 255)
WHITE = (255, 255, 255, 255)
SS = 4  # supersampling


def leaf_points(a, b, w, steps=80):
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    dx, dy = b[0] - a[0], b[1] - a[1]
    ln = math.hypot(dx, dy)
    n = (-dy / ln * w * 2, dx / ln * w * 2)
    pts = []
    for sign in (1, -1):
        c = (mid[0] + sign * n[0], mid[1] + sign * n[1])
        p0, p2 = (a, b) if sign == 1 else (b, a)
        for i in range(steps + 1):
            t = i / steps
            x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t ** 2 * p2[0]
            y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t ** 2 * p2[1]
            pts.append((x, y))
    return pts


def draw_mark(size, *, background, ring=WHITE, scale=1.0, offset=(0, 0), bg_color=FOREST, radius=232, gap=True):
    k = size * SS / 1024
    img = Image.new('RGBA', (size * SS, size * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if background:
        if radius:
            d.rounded_rectangle([0, 0, size * SS - 1, size * SS - 1], radius=radius * k, fill=bg_color)
        else:
            d.rectangle([0, 0, size * SS, size * SS], fill=bg_color)

    def tr(p):
        return ((512 + (p[0] - 512) * scale + offset[0]) * k, (512 + (p[1] - 512) * scale + offset[1]) * k)

    cx, cy = tr((492, 482))
    r_out = (226 + 48) * scale * k
    r_in = (226 - 48) * scale * k
    d.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], fill=ring)
    d.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], fill=(0, 0, 0, 0) if not background else bg_color)
    a = (560, 556)
    b = (a[0] + math.cos(math.pi / 4) * 330, a[1] + math.sin(math.pi / 4) * 330)
    pts = [tr(p) for p in leaf_points(a, b, 54)]
    if gap:
        gap_color = bg_color if background else (0, 0, 0, 0)
        d.line(pts + [pts[0]], fill=gap_color, width=int(44 * scale * k), joint='curve')
        for p in pts[::6]:
            rr = 22 * scale * k
            d.ellipse([p[0] - rr, p[1] - rr, p[0] + rr, p[1] + rr], fill=gap_color)
    d.polygon(pts, fill=ACCENT)
    return img.resize((size, size), Image.LANCZOS)


if __name__ == '__main__':
    out = 'assets/images/'
    # Full icon (iOS, legacy Android): square, no transparency, no rounding.
    draw_mark(1024, background=True, radius=0).convert('RGB').save(out + 'app_icon_1024.png')
    # Adaptive foreground: mark inside the 66% safe zone, transparent.
    fg = draw_mark(1024, background=False, scale=0.72)
    fg_gap = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    fg_gap.alpha_composite(fg)
    fg_gap.save(out + 'app_icon_foreground.png')
    # Monochrome: single colour silhouette.
    mono = draw_mark(1024, background=False, scale=0.72, ring=WHITE)
    px = mono.load()
    for y in range(1024):
        for x in range(1024):
            r, g, b_, a_ = px[x, y]
            px[x, y] = (255, 255, 255, a_)
    mono.save(out + 'app_icon_monochrome.png')
    # Splash: mark on transparent, sized for Android 12's 288dp circle.
    draw_mark(1152, background=False, scale=0.5).save(out + 'splash_mark.png')
    # Preview of the in-app rounded mark.
    draw_mark(512, background=True).save('/tmp/mark_preview.png')
    print('ok')
