import sys, glob, os
from PIL import Image, ImageDraw
files = sys.argv[1:] or sorted(glob.glob('stills/*.png'))
per = 7
for n in range(0, len(files), per):
    grp = files[n:n+per]
    W, H = 360, 640
    sheet = Image.new('RGB', (len(grp)*(W+8), H+30), 'white')
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate(grp):
        sheet.paste(Image.open(f).convert('RGB').resize((W, H)), (i*(W+8), 30))
        d.text((i*(W+8)+6, 6), os.path.basename(f), fill='red')
    sheet.save(f'review{n//per+1}.png')
