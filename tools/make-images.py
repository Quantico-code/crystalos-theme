#!/usr/bin/env python3
"""Make the CrystalOS images from the aurora wallpaper.

Run from the theme folder:  python3 tools/make-images.py path/to/aurora.jpg

Makes:
  - the still wallpaper at three sizes (the default)
  - the calm wallpaper, softer and dimmer, at three sizes
  - the motion wallpaper frames
  - the blurred backdrop for the launcher
"""

import os
import sys

from PIL import Image, ImageEnhance, ImageFilter

src_path = sys.argv[1] if len(sys.argv) > 1 else "src/aurora.jpg"
src = Image.open(src_path).convert("RGB")


def crop_to(im, ratio):
    w, h = im.size
    if w / h > ratio:
        nw = int(h * ratio)
        x = (w - nw) // 2
        return im.crop((x, 0, x + nw, h))
    nh = int(w / ratio)
    y = (h - nh) // 2
    return im.crop((0, y, w, y + nh))


def grade(im):
    im = ImageEnhance.Color(im).enhance(1.06)
    return ImageEnhance.Brightness(im).enhance(0.96)


def save_jpeg(im, size, path, quality=93):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out = grade(im.resize(size, Image.LANCZOS))
    out.save(path, "JPEG", quality=quality, optimize=True, progressive=True, subsampling=1)
    print(path, out.size)


wide = crop_to(src, 16 / 9)
ten = crop_to(src, 16 / 10)

# Still wallpaper: the default.
images = "wallpapers/CrystalOS/contents/images"
save_jpeg(ten, (1440, 900), f"{images}/1440x900.jpg")
save_jpeg(wide, (1920, 1080), f"{images}/1920x1080.jpg")
save_jpeg(wide, (2560, 1440), f"{images}/2560x1440.jpg")

# Calm wallpaper: less colour, softer light, no motion.
calm = "wallpapers/CrystalOSCalm/contents/images"
calm_wide = ImageEnhance.Color(wide).enhance(0.72)
calm_wide = ImageEnhance.Brightness(calm_wide).enhance(0.86)
calm_ten = ImageEnhance.Color(ten).enhance(0.72)
calm_ten = ImageEnhance.Brightness(calm_ten).enhance(0.86)
for im, size, name in ((calm_ten, (1440, 900), "1440x900.jpg"),
                       (calm_wide, (1920, 1080), "1920x1080.jpg"),
                       (calm_wide, (2560, 1440), "2560x1440.jpg")):
    os.makedirs(calm, exist_ok=True)
    out = im.resize(size, Image.LANCZOS)
    out.save(f"{calm}/{name}", "JPEG", quality=90, optimize=True, progressive=True, subsampling=1)
    print(f"{calm}/{name}", out.size)

# Motion wallpaper: one wide frame, the QML drifts it slowly.
motion = "wallpapers/CrystalOSMotion/contents/images"
os.makedirs(motion, exist_ok=True)
motion_frame = grade(wide.resize((2560, 1440), Image.LANCZOS))
motion_frame.save(f"{motion}/aurora.jpg", "JPEG", quality=90, optimize=True, progressive=True, subsampling=1)
print(f"{motion}/aurora.jpg", motion_frame.size)

# Launcher backdrop: the wallpaper, blurred and dimmed, so the launcher needs no blur shader.
launcher = "plasmoids/org.kde.crystalos.launcher/contents/images"
os.makedirs(launcher, exist_ok=True)
backdrop = wide.resize((1920, 1080), Image.LANCZOS)
backdrop = backdrop.filter(ImageFilter.GaussianBlur(28))
backdrop = ImageEnhance.Brightness(backdrop).enhance(0.62)
backdrop = ImageEnhance.Color(backdrop).enhance(0.9)
backdrop.save(f"{launcher}/backdrop.jpg", "JPEG", quality=88, optimize=True, progressive=True)
print(f"{launcher}/backdrop.jpg", backdrop.size)

# Look and feel previews.
previews = "look-and-feel/CrystalOS/contents/previews"
os.makedirs(previews, exist_ok=True)
save_jpeg(wide, (1440, 900), f"{previews}/fullscreenpreview.jpg", 90)
grade(ten.resize((600, 375), Image.LANCZOS)).save(f"{previews}/preview.png", "PNG", optimize=True)
grade(wide.resize((320, 180), Image.LANCZOS)).save(f"{previews}/splash.png", "PNG", optimize=True)
print(f"{previews}/preview.png", (600, 375))

splash = grade(wide.resize((1920, 1080), Image.LANCZOS)).filter(ImageFilter.GaussianBlur(1.2))
splash_path = "look-and-feel/CrystalOS/contents/splash/images/background.jpg"
os.makedirs(os.path.dirname(splash_path), exist_ok=True)
splash.save(splash_path, "JPEG", quality=90, optimize=True, progressive=True)
print(splash_path, splash.size)
