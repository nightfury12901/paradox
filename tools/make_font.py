"""Draws the PARADOX lettering: engraver's capitals, thick down-strokes, thin cross-strokes and small serifs, made here so there is no licence to clear."""
import random, math
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
G = {  # width, strokes on a 6 x 10 grid
 'A':(6,['0,0 3,10 6,0','1.1,3.4 5,3.6']),'B':(5.4,['0,0 0,10 4.2,9 4.4,6.4 0,5.4','0,5.4 5.2,4 4.8,.6 0,0']),'C':(5.4,['5.4,8.4 3,10 .6,8 0,4 1.2,.6 3.6,0 5.4,1.6']),
 'D':(5.6,['0,0 0,10 3.6,9 5.6,5.6 4.6,1.6 0,0']),'E':(4.8,['4.8,10 0,9.8 0,0 4.8,.2','0,5.2 3.8,5.2']),'F':(4.6,['4.8,10 0,9.8 0,0','0,5.3 3.8,5.1']),
 'G':(5.8,['5.4,8.6 3,10 .5,7.8 0,4 1.4,.5 4,0 5.8,1.4 5.8,4.6 3.4,4.6']),'H':(5.6,['0,0 0,10','5.6,0 5.5,10','0,5.2 5.6,5']),'I':(.6,['.3,0 .3,10']),
 'J':(4.4,['4.2,10 4.3,2.4 2.8,0 .8,.3 0,2.2']),'K':(5.2,['0,0 0,10','4.9,10 0,4.4','1.4,5.8 5.3,0']),'L':(4.6,['0,10 0,0 4.7,.2']),'M':(7,['0,0 .5,10 3.5,3.4 6.5,10 7,0']),
 'N':(5.6,['0,0 .1,10 5.5,0 5.6,10']),'O':(6,['3,10 .5,8 0,4.4 1.2,.8 3.4,0 5.6,2 6,6 4.8,9.2 3,10']),'P':(5,['0,0 0,10 4,9.4 5,7 3.8,4.9 0,4.4']),
 'Q':(6,['3,10 .5,8 0,4.4 1.2,.8 3.4,0 5.6,2 6,6 4.8,9.2 3,10','3.6,2.8 6.3,-.9']),'R':(5.3,['0,0 0,10 4,9.4 4.9,7.2 3.6,5 0,4.6','2.2,4.8 5.4,0']),
 'S':(5,['5,8.6 2.8,10 .3,8.6 .5,6.3 4.4,4.2 5,1.8 2.8,0 0,1.3']),'T':(5.6,['0,9.9 5.7,10','2.8,10 2.9,0']),'U':(5.6,['0,10 .1,3 1.6,.2 3.8,0 5.4,2.4 5.6,10']),
 'V':(5.8,['0,10 2.9,0 5.8,10']),'W':(7.6,['0,10 1.8,0 3.8,7 5.8,0 7.6,10']),'X':(5.4,['0,10 5.4,0','5.3,10 .1,0']),'Y':(5.4,['0,10 2.7,5','5.5,10 2.3,0']),'Z':(5.2,['0,10 5.2,9.8 0,.1 5.3,0']),
 '0':(5.2,['2.6,10 .4,7.6 0,4 1,.6 2.8,0 4.8,2 5.2,6 4.2,9 2.6,10']),'1':(2.2,['0,7.8 1.8,10 1.8,0']),'2':(5,['0,8 2.4,10 4.7,8 4.2,5.6 0,.1 5.1,0']),'3':(4.8,['0,9.4 4.4,9.8 1.8,6 4.6,4.4 4.4,1 1.8,0 0,1.4']),
 '4':(5,['3.8,0 3.8,10 0,3 5.1,3']),'5':(4.8,['4.6,10 .5,9.8 .2,5.8 3.6,6 4.8,3.4 3.4,.3 0,.6']),'6':(5,['4.4,9.8 1.2,7 0,3 1.4,.1 4,.3 5,3 3.4,5.4 .3,4.2']),'7':(4.8,['0,9.8 4.9,10 1.6,0']),
 '8':(5,['2.5,5.4 .4,7.8 2.5,10 4.6,7.8 2.5,5.4 0,2.4 2.4,0 5,2.4 2.5,5.4']),'9':(5,['4.8,6 2,4.8 0,7.2 1.8,10 4.4,9.4 4.8,6 3.6,0']),
 '.':(.8,['.3,0 .5,.7']),',':(1,['.7,1 .1,-1.6']),"'":(.8,['.5,10 .2,7.6']),'-':(3.4,['0,4.8 3.4,4.9']),'!':(.8,['.4,10 .4,3.2','.3,0 .5,.7']),'?':(4.4,['0,8.2 2.2,10 4.4,8 2.2,5 2.1,3','2,0 2.2,.7']),
 ':':(.8,['.3,1.6 .5,2.3','.3,6.4 .5,7.1']),'/':(4,['0,-.6 4,10.4']),'(':(2,['2,10.6 .2,7 .2,3 2,-.6']),')':(2,['0,10.6 1.8,7 1.8,3 0,-.6']),'"':(2.2,['.3,10 .2,7.6','1.9,10 1.7,7.6']),
}
U, rng = 70, random.Random(5)
def glyph(strokes):
    pen = TTGlyphPen(None)
    for s in strokes:
        pts = [tuple(float(v) for v in q.split(',')) for q in s.split()]
        pts = [(x + rng.uniform(-.04, .04), y + rng.uniform(-.04, .04)) for x, y in pts]
        for k, (a, b) in enumerate(zip(pts, pts[1:])):
            L = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
            dx, dy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
            w0 = w1 = .20 + .36 * abs(dy) ** 1.5 * (1 if dx * dy <= 0.02 else .55)
            a2, b2 = (a[0] - dx * .14, a[1] - dy * .14), (b[0] + dx * .14, b[1] + dy * .14)
            q = [(a2[0] - dy * w0, a2[1] + dx * w0), (b2[0] - dy * w1, b2[1] + dx * w1), (b2[0] + dy * w1, b2[1] - dx * w1), (a2[0] + dy * w0, a2[1] - dx * w0)]
            q = [(round((x + 1.1) * U), round(y * U)) for x, y in q]
            pen.moveTo(q[0]); [pen.lineTo(t) for t in q[1:]]; pen.closePath()
        for (x, y), (x2, y2) in ((pts[0], pts[1]), (pts[-1], pts[-2])):     # serifs on upright ends
            if min(abs(y), abs(y - 10)) < .3 and abs(y2 - y) > 2.5 * abs(x2 - x):
                q = [(x - .95, y - .16), (x + .95, y - .16), (x + .95, y + .16), (x - .95, y + .16)]
                q = [(round((a + 1.1) * U), round(b * U)) for a, b in q]
                pen.moveTo(q[0]); [pen.lineTo(t) for t in q[1:]]; pen.closePath()
    return pen.glyph()
names, cmap, glyphs, adv = ['.notdef', 'space'], {32: 'space'}, {'.notdef': glyph([]), 'space': glyph([])}, {'.notdef': (350, 0), 'space': (300, 0)}
for ch, (w, st) in G.items():
    n = 'g%04x' % ord(ch); names.append(n); cmap[ord(ch)] = n; glyphs[n] = glyph(st); adv[n] = (round((w + 2.3) * U), 0)
    if ch.isalpha():        # a second, slightly different hand for lower-case codes
        m = n + 'b'; names.append(m); cmap[ord(ch.lower())] = m; glyphs[m] = glyph(st); adv[m] = adv[n]
cmap[0x2019] = cmap[ord("'")]; cmap[0x2014] = cmap[ord('-')]
fb = FontBuilder(1000, isTTF=True)
fb.setupGlyphOrder(names); fb.setupCharacterMap(cmap); fb.setupGlyf(glyphs)
fb.setupHorizontalMetrics({n: (a, getattr(glyphs[n], 'xMin', 0) or 0) for n, (a, _) in adv.items()})
fb.setupHorizontalHeader(ascent=820, descent=-200); fb.setupNameTable({'familyName': 'Paradox Scratch', 'styleName': 'Regular'})
fb.setupOS2(sTypoAscender=820, sTypoDescender=-200, usWinAscent=820, usWinDescent=200); fb.setupPost()
fb.save('assets/fonts/paradox_scratch.ttf')
