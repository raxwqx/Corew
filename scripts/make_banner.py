#!/usr/bin/env python3
"""Generate the Corew README banner and copy the app icon into docs/assets."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
ICON = ROOT / "Corew/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
ASSETS = ROOT / "docs/assets"
OUT = ASSETS / "banner.png"

W, H = 1600, 560
WORDMARK_FONT = "/usr/share/fonts/truetype/quicksand/Quicksand-Bold.ttf"
SUBTITLE_FONT = "/usr/share/fonts/truetype/lato/Lato-Regular.ttf"
LABEL_FONT = "/usr/share/fonts/truetype/lato/Lato-Semibold.ttf"


def tracked_text(draw, xy, text, font, tracking, fill):
    x, y = xy
    for char in text:
        draw.text((x, y), char, font=font, fill=fill)
        x += font.getlength(char) + tracking


def tracked_width(text, font, tracking):
    return sum(font.getlength(char) for char in text) + tracking * (len(text) - 1)


def build_background() -> Image.Image:
    image = Image.new("RGB", (W, H), (6, 6, 9))
    draw = ImageDraw.Draw(image)

    # Soft silver light from the top-right and a cool wash from the bottom-left.
    for radius, alpha in ((900, 46), (620, 34), (380, 24)):
        glow = Image.new("L", (W, H), 0)
        ImageDraw.Draw(glow).ellipse(
            (W - radius // 2 - 260, -radius // 2 - 80, W + radius // 2 - 260, radius // 2 - 80),
            fill=alpha,
        )
        glow = glow.filter(ImageFilter.GaussianBlur(120))
        image = Image.composite(Image.new("RGB", (W, H), (200, 206, 216)), image, glow)
        draw = ImageDraw.Draw(image)

    band = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    band_draw = ImageDraw.Draw(band)
    for offset in range(-H, W, 46):
        band_draw.line(
            (offset, H, offset + H, 0),
            fill=(255, 255, 255, 7),
            width=1,
        )
    image = Image.alpha_composite(image.convert("RGBA"), band).convert("RGB")
    draw = ImageDraw.Draw(image)

    # Vinyl-like rings in the background, echoing the icon.
    ring = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ring_draw = ImageDraw.Draw(ring)
    for count, radius in enumerate((430, 500, 570)):
        ring_draw.ellipse(
            (W - radius + 120, H // 2 - radius, W + radius + 120, H // 2 + radius),
            outline=(255, 255, 255, 16 if count else 26),
            width=2,
        )
    image = Image.alpha_composite(image.convert("RGBA"), ring).convert("RGB")

    # Vignette.
    vignette = Image.new("L", (W, H), 0)
    vdraw = ImageDraw.Draw(vignette)
    vdraw.rectangle((0, 0, W, H), fill=255)
    vdraw.ellipse((-W // 3, -H, W + W // 3, H * 2), fill=0)
    vignette = vignette.filter(ImageFilter.GaussianBlur(180))
    image = Image.composite(Image.new("RGB", (W, H), (3, 3, 5)), image, vignette)

    return image


def add_icon(image: Image.Image) -> None:
    size = 300
    icon = Image.open(ICON).convert("RGB").resize((size, size), Image.LANCZOS)

    mask = Image.new("L", (size * 2, size * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size * 2 - 1, size * 2 - 1), radius=size // 4, fill=255
    )
    mask = mask.resize((size, size), Image.LANCZOS)

    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow.paste(Image.new("RGBA", (size, size), (0, 0, 0, 190)), (120, 138), mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(34))

    image.paste(shadow, (0, 0), shadow)
    image.paste(icon, (120, 130), mask)

    outline = ImageDraw.Draw(image)
    outline.rounded_rectangle(
        (120, 130, 120 + size - 1, 130 + size - 1),
        radius=size // 4,
        outline=(214, 219, 227),
        width=2,
    )


def add_text(image: Image.Image) -> None:
    draw = ImageDraw.Draw(image)
    word_font = ImageFont.truetype(WORDMARK_FONT, 196)
    label_font = ImageFont.truetype(LABEL_FONT, 22)
    tagline_font = ImageFont.truetype(SUBTITLE_FONT, 40)
    chip_font = ImageFont.truetype(LABEL_FONT, 19)

    tracked_text(draw, (494, 96), "LOCAL-FIRST MUSIC PLAYER", label_font, 7, (122, 127, 136))

    # Silver gradient wordmark.
    tracking = 16
    word = "COREW"
    mask = Image.new("L", (W, H), 0)
    mask_draw = ImageDraw.Draw(mask)
    tracked_text(mask_draw, (494, 146), word, word_font, tracking, 255)

    gradient = Image.new("RGB", (W, H))
    pixels = gradient.load()
    for y in range(H):
        for x in range(W):
            t = min(1.0, max(0.0, ((x - 494) / 760) * 0.55 + (y - 146) / 330 * 0.45))
            value = int(255 - (255 - 138) * t)
            pixels[x, y] = (value, value, min(255, value + 6))
    image.paste(gradient, (0, 0), mask)

    draw = ImageDraw.Draw(image)
    draw.text((500, 366), "Your music. Offline. Yours.", font=tagline_font, fill=(200, 205, 212))

    chips = ["iOS 15+", "NO ADS", "NO TRACKING", "ON-DEVICE"]
    chip_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    chip_draw = ImageDraw.Draw(chip_layer)
    x = 500
    y = 444
    for chip in chips:
        width = tracked_width(chip, chip_font, 2)
        chip_draw.rounded_rectangle(
            (x, y, x + width + 38, y + 46),
            radius=23,
            fill=(255, 255, 255, 16),
            outline=(255, 255, 255, 58),
            width=1,
        )
        tracked_text(chip_draw, (x + 19, y + 12), chip, chip_font, 2, (201, 205, 212))
        x += width + 56

    image.paste(Image.alpha_composite(image.convert("RGBA"), chip_layer).convert("RGB"))
    draw = ImageDraw.Draw(image)

    # Thin accent line and version marker on the right.
    draw.line((1350, 444, 1460, 444), fill=(180, 186, 196), width=1)
    draw.text((1350, 456), "v0.1.0", font=chip_font, fill=(122, 127, 136))


def main() -> None:
    ASSETS.mkdir(parents=True, exist_ok=True)
    image = build_background()
    add_icon(image)
    add_text(image)

    # Subtle top and bottom edge fade so the banner blends into both themes.
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    odraw = ImageDraw.Draw(overlay)
    for index in range(44):
        alpha = int(90 * (1 - index / 44))
        odraw.line((0, index, W, index), fill=(5, 5, 6, alpha))
        odraw.line((0, H - 1 - index, W, H - 1 - index), fill=(5, 5, 6, alpha))
    image = Image.alpha_composite(image.convert("RGBA"), overlay).convert("RGB")

    image.save(OUT, "PNG", optimize=True)
    (ASSETS / "icon.png").write_bytes(ICON.read_bytes())
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
