# Prepares Figma screen exports for the promo: erases baked-in status bar / timer digits,
# crops pop-out cards, and upsamples. Drop @1x (393x852) or @3x (1179x2556) PNGs into figma/.
from PIL import Image, ImageDraw, ImageFilter
import os
SRC, DST = 'figma', 'assets/scr'
os.makedirs(DST, exist_ok=True)
OUT = 2  # output scale relative to 393pt

def load(name):
    im = Image.open(f'{SRC}/{name}.png').convert('RGBA')
    k = im.width / 393
    return im, k

def finish(im, k, path, radius=0, top_only=False):
    im = im.resize((round(im.width * OUT / k), round(im.height * OUT / k)), Image.LANCZOS)
    if k < OUT: im = im.filter(ImageFilter.UnsharpMask(radius=1.4, percent=55, threshold=2))
    if radius:
        r = radius * OUT
        m = Image.new('L', im.size, 0); d = ImageDraw.Draw(m)
        d.rounded_rectangle([0, 0, im.width - 1, im.height - 1 + (r if top_only else 0)], r, fill=255)
        im.putalpha(m)
    im.save(f'{DST}/{path}.png')

def erase_status(im, k):
    px = im.load()
    for y in range(int(54 * k)):
        c = px[int(3 * k), y]
        for x in range(im.width): px[x, y] = c

def box(b, k): return tuple(round(v * k) for v in b)

for name, out in [('home_2397', 'home'), ('timer_924', 'timer'), ('anal_2325', 'anal'), ('social_2052', 'social'), ('lib_2325', 'lib'), ('quest_1315', 'quest')]:
    im, k = load(name)
    erase_status(im, k)
    if out == 'timer':
        ImageDraw.Draw(im).rectangle(box((92, 414, 300, 482), k), fill='white')
    finish(im, k, out)

im, k = load('done_1001')
finish(im.crop(box((0, 233, 393, 852), k)), k, 'done_sheet', 20, top_only=True)
finish(im.crop(box((36, 292, 358, 719), k)), k, 'pop_share', 28)
finish(im.crop(box((36, 548, 358, 719), k)), k, 'share_illu')
im, k = load('anal_2325')
finish(im.crop(box((25, 133, 368, 263), k)), k, 'pop_grass', 12)
im, k = load('social_2052')
finish(im.crop(box((20, 316, 373, 514), k)), k, 'pop_feed1')
finish(im.crop(box((20, 532, 373, 764), k)), k, 'pop_feed2')
finish(im.crop(box((25, 156, 368, 252), k)), k, 'pop_questcard')
im, k = load('quest_1315')
finish(im.crop(box((0, 690, 393, 832), k)), k, 'pop_questpanel', 20)
im, k = load('lib_2325')
finish(im.crop(box((20, 234, 373, 488), k)), k, 'pop_bookmarks')
print('ok')
