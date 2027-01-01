"""Makes the tileable ink texture: R pen wobble, G wash blotches, B paper tooth."""
import numpy as np
from PIL import Image
N = 512
rng = np.random.default_rng(7)
def octave(cells):
    g = rng.random((cells, cells)); x = np.arange(N) * cells / N
    i = x.astype(int); f = x - i; f = f * f * (3 - 2 * f); j = (i + 1) % cells
    a = g[i][:, i] * (1 - f) + g[i][:, j] * f
    b = g[j][:, i] * (1 - f) + g[j][:, j] * f
    return a * (1 - f[:, None]) + b * f[:, None]
def fbm(start, n, gain):
    t = sum(octave(start * 2 ** k) * gain ** k for k in range(n))
    t = (t - t.min()) / (t.max() - t.min())
    return np.clip((t - t.mean()) / (t.std() * 4.6) + .5, 0, 1)
img = np.dstack([fbm(8, 4, .5), fbm(6, 6, .62), fbm(32, 4, .95)])
Image.fromarray((img * 255).astype('uint8')).save('shaders/ink_noise.png')
