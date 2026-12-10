"""Draws the app's brand rasters in the Owner's Brochure style (see DESIGN.md).

The mark is a single brochure page on an ink tile: a light sheet with a folded
corner, one heavy headline bar and two hairline rows. Run from the project root:
    python tool/brand.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

INK = (0x15, 0x17, 0x1A)        # Showroom ink
PAPER = (0xF2, 0xF3, 0xF5)      # Showroom ground
MUTED = (0x5C, 0x63, 0x6D)      # Showroom muted
FOLD = (0xC9, 0xCC, 0xD2)
RES = Path('android/app/src/main/res')
SS = 4  # supersampling


def sheet(draw: ImageDraw.ImageDraw, box, paper, ink, muted, fold):
    """The page, its folded bottom-right corner, a headline bar and two rows, inside box (x0, y0, x1, y1)."""
    x0, y0, x1, y1 = box
    w = x1 - x0
    r, f = w * 0.09, w * 0.24  # corner radius, fold size
    # Sheet minus the folded corner: rounded rect, then cut the corner triangle away with the tile colour below.
    draw.rounded_rectangle(box, radius=r, fill=paper)
    draw.polygon([(x1 - f, y1), (x1 + 1, y1 + 1), (x1, y1 - f)], fill=(0, 0, 0, 0))
    draw.polygon([(x1 - f, y1), (x1, y1 - f), (x1 - f, y1 - f)], fill=fold)
    pad = w * 0.16
    bar = w * 0.11
    draw.rounded_rectangle((x0 + pad, y0 + pad, x0 + w * 0.62, y0 + pad + bar), radius=bar / 2, fill=ink)
    line = max(1, w * 0.045)
    for i, end in enumerate((0.84, 0.58)):
        y = y0 + pad + bar + w * (0.20 + i * 0.17)
        draw.rounded_rectangle((x0 + pad, y, x0 + w * end, y + line), radius=line / 2, fill=muted)


def page(size, scale, colours, mode='RGBA'):
    """A transparent canvas with the sheet centred, its width scale x size."""
    n = size * SS
    im = Image.new(mode, (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    w, h = n * scale, n * scale * 1.18
    sheet(d, ((n - w) / 2, (n - h) / 2, (n + w) / 2, (n + h) / 2), *colours)
    return im


def tile(size, radius_frac=0.22):
    """The mark: an ink rounded tile with the page on it."""
    n = size * SS
    im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle((0, 0, n - 1, n - 1), radius=n * radius_frac, fill=INK)
    im.alpha_composite(page(size, 0.50, (PAPER, INK, MUTED, FOLD)))
    return im.resize((size, size), Image.LANCZOS)


def save(im, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    (im if im.size == (size, size) else im.resize((size, size), Image.LANCZOS)).save(path)


if __name__ == '__main__':
    dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for d, k in dens.items():
        fg = int(108 * k)
        # Adaptive foreground: page only, kept inside the 66dp safe circle; the ink comes from ic_launcher_background.
        save(page(fg, 0.36, (PAPER, INK, MUTED, FOLD)), RES / f'mipmap-{d}/ic_launcher_foreground.png', fg)
        white = (255, 255, 255, 255)
        clear = (0, 0, 0, 0)
        mono = page(fg, 0.36, (white, clear, clear, white))  # rows cut out so the themed icon keeps them
        save(mono, RES / f'mipmap-{d}/ic_launcher_monochrome.png', fg)
        save(tile(int(48 * k)), RES / f'mipmap-{d}/ic_launcher.png', int(48 * k))
        save(tile(int(96 * k)), RES / f'drawable-{d}/splash_logo.png', int(96 * k))
    save(tile(256), Path('assets/brand/mark.png'), 256)
    save(tile(512), Path('assets/brand/2.0x/mark.png'), 512)
    print('brand rasters written')
