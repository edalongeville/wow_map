# Draws the transport icons: simple white silhouettes with a dark outline, 64x64 TGA (what the
# game loads), shown in the centre of the faction ring. Our own drawings.
#
# Usage (needs Pillow): python3 tools/make_glyphs.py ForeverMap/Media
import sys
from PIL import Image, ImageDraw, ImageFilter
S = 512  # draw big, scale down

def canvas():
    return Image.new("L", (S, S), 0)

def boat():
    im = canvas(); d = ImageDraw.Draw(im)
    # hull
    d.polygon([(60, 330), (452, 330), (390, 430), (122, 430)], fill=255)
    # mast
    d.rectangle([246, 70, 266, 330], fill=255)
    # sails
    d.polygon([(276, 80), (276, 300), (420, 300)], fill=255)
    d.polygon([(236, 110), (236, 300), (110, 300)], fill=255)
    return im

def zeppelin():
    im = canvas(); d = ImageDraw.Draw(im)
    d.ellipse([50, 110, 462, 300], fill=255)            # balloon
    d.polygon([(40, 150), (10, 110), (10, 300), (40, 260)], fill=255)  # fins
    d.rectangle([180, 300, 200, 350], fill=255)        # ropes
    d.rectangle([312, 300, 332, 350], fill=255)
    d.rounded_rectangle([150, 345, 362, 410], radius=20, fill=255)  # gondola
    return im

def skycutter():
    # a small hull with long swept wings, like a flying boat seen from the side
    im = canvas(); d = ImageDraw.Draw(im)
    d.polygon([(130, 330), (382, 330), (340, 400), (172, 400)], fill=255)  # hull
    d.polygon([(256, 300), (20, 150), (60, 230), (170, 320)], fill=255)    # left wing
    d.polygon([(256, 300), (492, 150), (452, 230), (342, 320)], fill=255)  # right wing
    d.ellipse([216, 250, 296, 330], fill=255)                              # body
    return im

def tram():
    im = canvas(); d = ImageDraw.Draw(im)
    d.rounded_rectangle([110, 90, 402, 400], radius=60, fill=255)
    d.rounded_rectangle([150, 135, 362, 250], radius=20, fill=0)   # windscreen
    d.ellipse([150, 300, 210, 360], fill=0)                        # lights
    d.ellipse([302, 300, 362, 360], fill=0)
    d.polygon([(150, 400), (110, 460), (150, 460), (180, 400)], fill=255)  # feet
    d.polygon([(362, 400), (402, 460), (362, 460), (332, 400)], fill=255)
    return im

def portal():
    im = canvas(); d = ImageDraw.Draw(im)
    d.ellipse([110, 50, 402, 462], fill=255)
    d.ellipse([165, 115, 347, 397], fill=0)
    d.ellipse([215, 185, 297, 327], fill=255)
    return im

GLYPHS = {"boat": boat, "zeppelin": zeppelin, "skycutter": skycutter, "tram": tram, "portal": portal}

def render(mask, size):
    m = mask.resize((size, size), Image.LANCZOS)
    # outline: dilate the mask
    r = max(1, size // 16)
    outline = m.filter(ImageFilter.MaxFilter(2 * r + 1))
    rgba = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    black = Image.new("RGBA", (size, size), (20, 15, 10, 255))
    white = Image.new("RGBA", (size, size), (255, 250, 235, 255))
    rgba = Image.composite(black, rgba, outline)
    rgba = Image.composite(white, rgba, m)
    return rgba

if __name__ == "__main__":
    out = sys.argv[1]
    import os
    os.makedirs(out, exist_ok=True)
    for name, fn in GLYPHS.items():
        img = render(fn(), 64)
        img.save(os.path.join(out, name + ".tga"))
