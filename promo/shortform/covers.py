# Crops book covers out of the Figma screen exports (trimmed to the cover edge) for the HTML widgets.
from PIL import Image, ImageFilter
import os, json
os.makedirs('assets/covers', exist_ok=True)
C = {
  'diary': ('lib_2325', (25, 292, 125, 442)), 'hypo': ('lib_2325', (146, 292, 246, 442)), 'nature': ('lib_2325', (267, 292, 367, 442)),
  'success': ('home_2397', (125, 160, 216, 290)), 'bisang': ('home_2397', (225, 160, 316, 290)),
  'bada': ('home_157', (25, 160, 116, 290)), 'leader': ('home_157', (125, 160, 216, 290)), 'ceo': ('home_157', (225, 160, 316, 290)),
  'don': ('lib_2000', (146, 350, 244, 495)), 'money': ('lib_2000', (267, 350, 365, 495)), 'onething': ('social_2052', (36, 556, 68, 610)),
}
BG = [(242, 248, 250), (255, 255, 255)]
out = {}
for name, (src, b) in C.items():
    im = Image.open(f'figma/{src}.png').convert('RGB'); k = im.width / 393
    x0, y0, x1, y1 = [round(v * k) for v in b]
    px = im.load()
    far = lambda p: min(sum(abs(p[i] - g[i]) for i in range(3)) for g in BG) > 24
    xs = [x for x in range(x0, x1) if sum(far(px[x, y]) for y in range(y0, y1)) > (y1 - y0) * .5]
    ys = [y for y in range(y0, y1) if sum(far(px[x, y]) for x in range(x0, x1)) > (x1 - x0) * .5]
    bb = (min(xs), min(ys), max(xs) + 1, max(ys) + 1)
    c = im.crop(bb)
    c = c.resize((c.width * 3 // round(k) if k < 3 else c.width, c.height * 3 // round(k) if k < 3 else c.height), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.6, 60, 2))
    c.save(f'assets/covers/{name}.jpg', quality=92)
    out[name] = [round(v / k, 1) for v in bb]
print(json.dumps(out))
