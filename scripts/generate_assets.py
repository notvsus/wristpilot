#!/usr/bin/env python3
"""Generate WristPilot's README artwork locally with Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "assets"
OUT.mkdir(parents=True, exist_ok=True)

FONT_CANDIDATES = {
    "bold": [
        "/usr/share/fonts/google-noto/NotoSans-Bold.ttf",
        "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ],
    "regular": [
        "/usr/share/fonts/google-noto/NotoSans-Regular.ttf",
        "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ],
    "mono": [
        "/usr/share/fonts/google-noto/NotoSansMono-Bold.ttf",
        "/usr/share/fonts/dejavu-sans-mono-fonts/DejaVuSansMono-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
    ],
}

def font(kind, size):
    for p in FONT_CANDIDATES[kind]:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def rounded(draw, box, radius, fill, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)

def glow(base, xy, color, radius, blur):
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse((xy[0]-radius, xy[1]-radius, xy[0]+radius, xy[1]+radius), fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    return Image.alpha_composite(base, layer)

def background(size):
    w, h = size
    img = Image.new("RGBA", size)
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x / w * 0.65 + y / h * 0.35)
            px[x, y] = (
                int(6 + 12 * t),
                int(11 + 16 * t),
                int(26 + 30 * t),
                255,
            )
    img = glow(img, (int(w * 0.86), int(h * 0.35)), (16, 185, 129, 75), int(h * 0.55), 100)
    img = glow(img, (int(w * 0.18), int(h * 0.9)), (245, 158, 11, 38), int(h * 0.5), 110)
    grid = Image.new("RGBA", size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid)
    for x in range(0, w, 64):
        gd.line((x, 0, x, h), fill=(148, 163, 184, 10), width=1)
    for y in range(0, h, 64):
        gd.line((0, y, w, y), fill=(148, 163, 184, 10), width=1)
    return Image.alpha_composite(img, grid)

def make_banner():
    img = background((1600, 800))
    d = ImageDraw.Draw(img)
    title = "WristPilot"
    title_font = font("bold", 124)
    title_width = d.textlength(title, font=title_font)
    group_width = 150 + 48 + title_width
    x = (1600 - group_width) / 2
    rounded(d, (x, 258, x+150, 408), 34, "#0f2b25", "#34d399", 3)
    d.text((x+33, 294), ">_", font=font("mono", 66), fill="#a7f3d0")
    d.text((x+198, 254), title, font=title_font, fill="#f8fafc")
    subtitle = "Your OpenCode agent, on your wrist."
    subtitle_font = font("regular", 45)
    subtitle_width = d.textlength(subtitle, font=subtitle_font)
    d.text(((1600-subtitle_width)/2, 486), subtitle, font=subtitle_font, fill="#cbd5e1")
    img.convert("RGB").save(OUT / "banner.png", quality=95)

def panel(d, x, title, subtitle, kind):
    y = 120
    rounded(d, (x, y, x+450, y+650), 34, "#0b1428", "#263449", 2)
    d.text((x+32, y+28), title, font=font("bold", 36), fill="#f8fafc")
    d.text((x+32, y+80), subtitle, font=font("regular", 24), fill="#94a3b8")
    sy = y + 140
    if kind == "sessions":
        rows = [("Provider sync", "Running", "#f59e0b", "1"), ("Watch app polish", "succeeded", "#34d399", ""), ("Fix Linux build", "succeeded", "#34d399", ""), ("Review API routes", "idle", "#94a3b8", "")]
        for name, status, color, badge in rows:
            rounded(d, (x+26, sy, x+424, sy+94), 18, "#111c30")
            d.ellipse((x+46, sy+24, x+62, sy+40), fill=color)
            d.text((x+78, sy+16), name, font=font("bold", 25), fill="#e2e8f0")
            d.text((x+78, sy+53), status, font=font("regular", 21), fill="#94a3b8")
            if badge:
                rounded(d, (x+366, sy+27, x+404, sy+65), 18, "#7c2d12")
                d.text((x+380, sy+32), badge, font=font("bold", 23), fill="#fed7aa")
            sy += 108
    elif kind == "approve":
        rounded(d, (x+26, sy, x+424, sy+172), 18, "#111c30")
        d.text((x+46, sy+18), "Provider sync", font=font("bold", 26), fill="#e2e8f0")
        d.text((x+46, sy+58), "shell", font=font("regular", 22), fill="#f59e0b")
        d.text((x+46, sy+102), "git status", font=font("mono", 24), fill="#94a3b8")
        sy += 198
        for label, color in [("Allow once", "#166534"), ("Always allow", "#1e293b"), ("Deny", "#7f1d1d")]:
            rounded(d, (x+26, sy, x+424, sy+76), 20, color)
            tw = d.textlength(label, font=font("bold", 27))
            d.text((x+225-tw/2, sy+21), label, font=font("bold", 27), fill="#f8fafc")
            sy += 92
    else:
        rounded(d, (x+26, sy, x+424, sy+164), 18, "#111c30")
        d.text((x+46, sy+18), "Send message", font=font("bold", 26), fill="#e2e8f0")
        d.text((x+46, sy+66), "Run the tests and", font=font("regular", 25), fill="#cbd5e1")
        d.text((x+46, sy+104), "summarize failures", font=font("regular", 25), fill="#cbd5e1")
        sy += 194
        rounded(d, (x+26, sy, x+424, sy+88), 22, "#166534")
        tw = d.textlength("Send", font=font("bold", 30))
        d.text((x+225-tw/2, sy+25), "Send", font=font("bold", 30), fill="#f8fafc")
        sy += 116
        d.text((x+46, sy), "Dictation supported", font=font("regular", 23), fill="#34d399")

def make_preview():
    img = background((1600, 900))
    d = ImageDraw.Draw(img)
    d.text((80, 38), "A wrist remote for real agent work", font=font("bold", 46), fill="#f8fafc")
    panel(d, 60, "Sessions", "Live status and pending counts", "sessions")
    panel(d, 575, "Approve", "Allow once, always, or deny", "approve")
    panel(d, 1090, "Prompt", "Dictate the next instruction", "prompt")
    d.text((80, 824), "Illustrative UI preview — not simulator screenshots", font=font("regular", 23), fill="#64748b")
    img.convert("RGB").save(OUT / "ui-preview.png", quality=95)

if __name__ == "__main__":
    make_banner()
    make_preview()
    print("wrote", OUT / "banner.png")
    print("wrote", OUT / "ui-preview.png")
