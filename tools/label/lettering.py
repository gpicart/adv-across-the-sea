"""Letters of a font turned into pixels, for the game's own first screen (tools/boarding)."""
from PIL import Image, ImageDraw

FONT = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"  # Debian: fonts-crosextra-caladea
FINE = 8  # each letter is drawn this many times larger, then reduced


def glyph(char, font, size):
    left, _, right, _ = font.getbbox(char)
    image = Image.new("L", (right - left + FINE, int(size * FINE * 1.4)), 0)
    ImageDraw.Draw(image).text((-left, 0), char, font=font, fill=255)
    return image.resize((max(1, round(image.width / FINE)), image.height // FINE), Image.BOX)
