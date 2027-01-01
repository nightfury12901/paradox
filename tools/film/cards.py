"""Words for the trailers, drawn in the game's own lettering: pictures with a clear background, 1080 x 1920.
Instagram covers the top 250 and the bottom 400 pixels or so, so words stay between."""
import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, 'assets', 'fonts', 'paradox_scratch.ttf')
W, H = 1080, 1920
IVORY, GOLD, INDIGO = (240, 232, 212), (226, 172, 74), (13, 15, 34)


def word(im, x, y, text, size, fill):
    """Set large and made smaller: at its own size the font leaves specks along the foot of the letters."""
    f = ImageFont.truetype(FONT, size * 4)
    m = Image.new('L', (int(f.getlength(text)) + 80, size * 6), 0)
    ImageDraw.Draw(m).text((40, 40), text, font=f, fill=255, stroke_width=3)
    m = m.resize((m.width // 4, m.height // 4), Image.LANCZOS)
    im.paste(Image.new('RGBA', m.size, (*fill, 255)), (int(x) - 10, int(y) - 10), m)


def fit(text, size, room):
    f = ImageFont.truetype(FONT, size)
    while f.getlength(text) > room:
        size -= 2
        f = ImageFont.truetype(FONT, size)
    return f


def card(out, lines, y=1210, size=92, solid=False, small=''):
    """lines: words, one string a line; a line that begins with * is gold."""
    im = Image.new('RGBA', (W, H), (*INDIGO, 255) if solid else (0, 0, 0, 0))
    fonts = [fit(l.lstrip('*'), size, 900) for l in lines]
    step = [int(f.size * 1.22) for f in fonts]
    tall = sum(step)
    if solid:
        y = H // 2 - tall // 2 - 40
    else:                                   # a dark breath behind the words, so they read on anything
        shade = Image.new('L', (W, H), 0)
        ImageDraw.Draw(shade).rectangle((-80, y - 70, W + 80, y + tall + (110 if small else 60)), fill=205)
        im.paste(Image.new('RGBA', (W, H), (*INDIGO, 255)), (0, 0), shade.filter(ImageFilter.GaussianBlur(48)))
    d = ImageDraw.Draw(im)
    top = y - 34
    for yy in (top, y + tall + 22):
        d.line((240, yy, W - 240, yy), fill=(*GOLD, 255), width=3)
        d.polygon([(W // 2, yy - 10), (W // 2 + 10, yy), (W // 2, yy + 10), (W // 2 - 10, yy)], fill=(*GOLD, 255))
    for l, f, s in zip(lines, fonts, step):
        t = l.lstrip('*')
        word(im, (W - f.getlength(t)) / 2, y, t, f.size, GOLD if l[0] == '*' else IVORY)
        y += s
    if small:
        f = fit(small, 40, 860)
        word(im, (W - f.getlength(small)) / 2, y + 48, small, f.size, IVORY)
    im.save(out)


if __name__ == '__main__':
    os.makedirs(os.path.join(ROOT, '_captures', 'cards'), exist_ok=True)
    card(os.path.join(ROOT, '_captures', 'cards', 'try1.png'), ['MOVE IT THEN.', '*USE IT NOW.'])
    card(os.path.join(ROOT, '_captures', 'cards', 'try2.png'), ['PARADOX'], solid=True, size=210, small='IN DEVELOPMENT')
