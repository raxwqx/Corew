#!/usr/bin/env python3
"""Generate the STYX-TONE app icon: black metal with a silver S and vein."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SIZE = 1024
OUT = (
    Path(__file__).resolve().parents[1]
    / "STYXTONE/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
)


def radial_background() -> Image.Image:
    image = Image.new("RGB", (SIZE, SIZE), (5, 5, 6))
    pixels = image.load()
    center = SIZE / 2
    for y in range(SIZE):
        for x in range(SIZE):
            dx = (x - center) / center
            dy = (y - center) / center
            distance = min(1.0, (dx * dx + dy * dy) ** 0.5)
            value = int(30 * (1 - distance) + 5)
            pixels[x, y] = (value, value, value + 1)
    return image


def main() -> None:
    image = radial_background().convert("RGBA")
    overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    for radius, width, alpha in ((392, 3, 90), (356, 12, 165), (326, 2, 70)):
        draw.ellipse(
            (SIZE / 2 - radius, SIZE / 2 - radius, SIZE / 2 + radius, SIZE / 2 + radius),
            outline=(210, 214, 220, alpha),
            width=width,
        )

    mask = Image.new("L", (SIZE, SIZE), 0)
    mask_draw = ImageDraw.Draw(mask)
    font = ImageFont.truetype(
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 560
    )
    mask_draw.text((SIZE / 2, SIZE / 2 - 18), "S", font=font, fill=255, anchor="mm")

    gradient = Image.new("RGB", (SIZE, SIZE))
    gradient_pixels = gradient.load()
    for y in range(SIZE):
        t = y / (SIZE - 1)
        if t < 0.42:
            value = int(255 - (255 - 160) * (t / 0.42))
        else:
            value = int(160 + (238 - 160) * ((t - 0.42) / 0.58))
        for x in range(SIZE):
            gradient_pixels[x, y] = (value, value, min(255, value + 4))

    vein = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    vein_draw = ImageDraw.Draw(vein)
    vein_draw.line((250, 780, 780, 250), fill=(150, 156, 166, 120), width=6)
    image = Image.alpha_composite(image, vein)

    image.paste(gradient, (0, 0), mask)
    image = Image.alpha_composite(image, overlay)

    final_draw = ImageDraw.Draw(image)
    final_draw.ellipse((768, 238, 792, 262), fill=(235, 239, 245, 210))

    image = image.convert("RGB")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    image.save(OUT, "PNG")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
