"""Make review sheets from unmodified Godot viewport captures."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

folder = Path(__file__).resolve().parent
font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 21)
small = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 17)
ink = "#eee6d5"
paper = "#262b27"


def label(canvas, xy, words, face=font):
    ImageDraw.Draw(canvas).text(xy, words, font=face, fill=ink)


for width in (1280, 960):
    canvas = Image.new("RGB", (1456, 951), paper)
    for row, name in enumerate(("balai", "koridor", "jembatan")):
        for col, angle in enumerate((0,30,45)):
            source = Image.open(folder / f"{name}-{angle:02d}-{width}.png").convert("RGB")
            x, y = 4 + col*484, 8 + row*315
            label(canvas, (x+8,y), f"{name.capitalize()}   ·   {angle}°")
            canvas.paste(source.resize((480,270),Image.Resampling.LANCZOS), (x,y+34))
    canvas.save(folder/f"sudut-{width}.jpg", quality=93)

canvas = Image.new("RGB", (900, 440), paper)
for row, actor in enumerate(("PlayerTabib","PlayerBahula")):
    for col, kind in enumerate(("asli","poles")):
        source = Image.open(folder/f"{actor}-{kind}-1280.png").convert("RGB")
        # Registered sole is at (640,360) in these 1280 x 720 frames.
        box = (583,262,697,375)
        x, y = col*450, row*220
        label(canvas, (x+12,y+3), f"{'Wira' if row==0 else 'Bahula'}   ·   {kind}")
        canvas.paste(source.crop(box), (x+16,y+65))
        canvas.paste(source.crop(box).resize((176,176),Image.Resampling.NEAREST), (x+190,y+39))
canvas.save(folder/"tokoh.jpg",quality=96)
