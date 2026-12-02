# Vision ring: transparent inside, a soft shadow that darkens towards the edge of sight, nothing outside.
# The circle's radius is R pixels, so the sprite scale is visionRadius / R.
import numpy as np, sys
from PIL import Image
S, R, INNER, PEAK = 1024, 500, 0.94, 0.16
y, x = np.mgrid[0:S, 0:S] + 0.5
r = np.hypot(x - S/2, y - S/2) / R
t = np.clip((r - INNER) / (1 - INNER), 0, 1)
a = PEAK * t**2
a[r > 1] = 0
# 1-pixel antialiased outer edge
edge = (r > 1) & (r < 1 + 1.0/R)
a[edge] = PEAK * (1 - (r[edge] - 1) * R)
img = np.zeros((S, S, 4), np.uint8)
img[..., 3] = (a * 255).round().astype(np.uint8)
Image.fromarray(img, "RGBA").save(sys.argv[1])
