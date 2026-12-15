#!/usr/bin/env python3
"""Generate privacy-safe previews using only the published theme resources."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
THEME = ROOT / "themes" / "WuWaPaper"
OUT = ROOT / "docs" / "images"
FONT_PATH = "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
FONT = ImageFont.truetype(FONT_PATH, 16, index=2)
SMALL = ImageFont.truetype(FONT_PATH, 13, index=2)
CANDIDATES = [
    "1. 大家好我们一起去吃饭", "2. 大家好", "3. 大家", "4. 打架",
    "5. 大加", "6. 打假", "7. 大驾",
]


def nine_slice(image, width, height, left=14, right=117, top=60, bottom=8):
    image = image.convert("RGBA")
    sw, sh = image.size
    sx = [0, left, sw - right, sw]
    sy = [0, top, sh - bottom, sh]
    dx = [0, left, width - right, width]
    dy = [0, top, height - bottom, height]
    result = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    for row in range(3):
        for col in range(3):
            part = image.crop((sx[col], sy[row], sx[col + 1], sy[row + 1]))
            size = (dx[col + 1] - dx[col], dy[row + 1] - dy[row])
            if part.size != size:
                part = part.resize(size, Image.Resampling.LANCZOS)
            result.alpha_composite(part, (dx[col], dy[row]))
    return result


def background(size):
    image = Image.new("RGBA", size)
    draw = ImageDraw.Draw(image)
    for y in range(size[1]):
        t = y / max(1, size[1] - 1)
        draw.line((0, y, size[0], y), fill=(
            int(20 + 8 * t), int(23 + 8 * t), int(32 + 12 * t), 255))
    return image


def draw_input(canvas, box, text):
    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle(box, radius=10, fill="#242833", outline="#3a4052", width=1)
    x1, y1, x2, y2 = box
    draw.text((x1 + 16, y1 + 14), text, font=FONT, fill="#d8dce8")
    cursor_x = x1 + 16 + FONT.getlength(text) + 2
    draw.line((cursor_x, y1 + 13, cursor_x, y2 - 13), fill="#f0f3f8", width=2)


def draw_panel(canvas, x, y, width):
    source = Image.open(THEME / "background.png")
    panel = nine_slice(source, width, source.height)
    canvas.alpha_composite(panel, (x, y))
    draw = ImageDraw.Draw(canvas)
    cursor = x + 14
    baseline = y + 72
    for index, candidate in enumerate(CANDIDATES):
        text_width = FONT.getlength(candidate)
        if index == 0:
            draw.rounded_rectangle(
                (cursor, y + 65, cursor + text_width + 14, y + 96),
                radius=8, fill="#fce9e8")
        draw.text((cursor + 7, baseline), candidate, font=FONT,
                  fill="#d92f45" if index == 0 else "#202124")
        cursor += int(text_width) + 17


def normal_preview():
    canvas = background((1100, 250))
    draw = ImageDraw.Draw(canvas)
    draw.text((60, 20), "鸣潮 · 赞妮手账  /  Linux Fcitx5", font=SMALL, fill="#8f98ad")
    draw_input(canvas, (60, 64, 600, 114), "da jia hao wo men yi qi qu chi fan")
    draw_panel(canvas, 60, 60, 790)
    canvas.convert("RGB").save(OUT / "normal.png")


def bottom_preview():
    canvas = background((1100, 290))
    draw = ImageDraw.Draw(canvas)
    draw.text((60, 20), "靠近屏幕底部时向上弹出", font=SMALL, fill="#8f98ad")
    draw_panel(canvas, 60, 50, 790)
    draw_input(canvas, (60, 168, 600, 218), "da jia hao wo men yi qi qu chi fan")
    canvas.convert("RGB").save(OUT / "bottom.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    normal_preview()
    bottom_preview()
    print("Generated privacy-safe previews in", OUT)
