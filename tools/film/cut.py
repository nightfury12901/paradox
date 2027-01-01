"""Cuts the trailers out of the raw films. python tools/film/cut.py [name...]
Every cut falls on a half second, so that any song at 120 beats a minute fits. No sound: the game has none yet."""
import os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ThreadPoolExecutor
from cards import card, ROOT
RAW, TMP, OUT = (os.path.join(ROOT, *p) for p in (('_captures', 'raw'), ('_captures', 'cut'), ('trailers',)))
FPS = 30
JOIN = '--join' in sys.argv      # the shots are cut already: only put them together again


def run(*a):
    r = subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', *map(str, a)], capture_output=True, text=True)
    if r.returncode or r.stderr.strip():
        raise SystemExit('ffmpeg: ' + r.stderr[-900:])


def shot(out, take, start, length, words=None, speed=1.0, **kv):
    """One shot: `length` is seconds on screen; speed .5 is slow motion. words: lines for a card over it."""
    n = round(length * FPS)
    look = 'setpts=(PTS-STARTPTS)/%g,' % speed + ('minterpolate=fps=30:mi_mode=mci:mc_mode=aobmc:vsbmc=1,' if speed < 1 else 'fps=30,') + 'format=yuv420p'
    src = ['-ss', '%.3f' % start, '-t', '%.3f' % (length * speed + .3), '-i', os.path.join(RAW, take + '.mp4')]
    if words:
        png = out + '.png'
        card(png, words, **kv)
        run(*src, '-loop', 1, '-i', png, '-filter_complex', '[0:v]%s[a];[1:v]format=rgba,fade=in:st=0:d=0.2:alpha=1[b];[a][b]overlay=0:0:shortest=1,format=yuv420p[v]' % look,
            '-map', '[v]', '-frames:v', n, *ENC, out)
    else:
        run(*src, '-vf', look, '-frames:v', n, *ENC, out)
    return n


def plate(out, lines, length, **kv):
    card(out + '.png', lines, solid=True, **kv)
    run('-loop', 1, '-framerate', FPS, '-i', out + '.png', '-vf', 'fade=in:0:8,scale=out_range=full:out_color_matrix=bt601,format=yuvj420p', '-frames:v', round(length * FPS), *ENC, out)
    return round(length * FPS)


ENC = ['-an', '-r', FPS, '-c:v', 'libx264', '-preset', 'medium', '-crf', '15', '-video_track_timescale', '15360']


def build(name, shots):
    os.makedirs(TMP, exist_ok=True); os.makedirs(OUT, exist_ok=True)
    parts, total = [], 0
    for i, s in enumerate(shots):
        out = os.path.join(TMP, '%s_%02d.mp4' % (name, i))
        a, kv = (s[:-1], s[-1]) if isinstance(s[-1], dict) else (s, {})
        total += plate(out, *a[1:], **kv) if a[0] == 'PLATE' else round(a[2] * FPS) if JOIN and os.path.exists(out) else shot(out, *a, **kv)
        parts.append(out)
    lst = os.path.join(TMP, name + '.txt')
    open(lst, 'w').write(''.join("file '%s'\n" % p.replace('\\', '/') for p in parts))
    final = os.path.join(OUT, 'clips' if name.startswith('clip_') else '', name + '.mp4')
    os.makedirs(os.path.dirname(final), exist_ok=True)
    # a silent track, because some phones refuse a film without one
    run('-f', 'concat', '-safe', 0, '-i', lst, '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-shortest', '-c:v', 'libx264', '-preset', 'slow', '-crf', 18, '-maxrate', '14M', '-bufsize', '28M',
        '-vf', 'scale=in_range=full:out_range=limited:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p', '-color_range', 'tv', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709',
        '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-r', FPS, '-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart', final)
    print('%-34s %5.1f s  %5.1f MB' % (name, total / FPS, os.path.getsize(final) / 1e6), flush=True)


if __name__ == '__main__':
    from edits import EDITS
    want = [a for a in sys.argv[1:] if a != '--join'] or list(EDITS)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda n: build(n, EDITS[n]), want))
