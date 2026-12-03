# Builds world/rr_rumor.png: the Herald's rumor marker on the world map (Loose Tongues).
# The base game's papers icon (gfx/ui/icons/papers.png), doubled, on a soft dark disc so it reads on any terrain.
import sys
from PIL import Image, ImageDraw, ImageFilter

src = sys.argv[1]          # path to the base game's papers.png
out = sys.argv[2]          # path to world/rr_rumor.png
S = 112
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
disc = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(disc).ellipse((8, 8, S - 8, S - 8), fill=(20, 14, 8, 170), outline=(201, 170, 108, 220), width=3)
disc = disc.filter(ImageFilter.GaussianBlur(0.8))
img.alpha_composite(disc)
icon = Image.open(src).convert("RGBA")
icon = icon.resize((icon.width * 2, icon.height * 2), Image.LANCZOS)
img.alpha_composite(icon, ((S - icon.width) // 2, (S - icon.height) // 2))
img.save(out)
