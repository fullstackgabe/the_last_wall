#!/usr/bin/env python3
"""Bola do Fogo Grego (usuário 28/12: a antiga parecia um olho): chama em cometa, 8 quadros em laço, voando para a
direita. PNG 64x32 com a cabeça em x 46, como o wildfire_barrel.gd espera."""
import math
import os
import png

W, H, HEAD, N = 64, 32, 46, 8
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fx", "wildfire_ball", "frame_%03d.png")
RAMP = [(0.0, (24, 84, 30, 255)), (0.16, (52, 150, 44, 255)), (0.36, (112, 216, 66, 255)),
        (0.58, (196, 248, 108, 255)), (0.8, (248, 255, 214, 255))]


def heat(x, y, t):
    p = 2 * math.pi * t
    u = HEAD - x                                   # distância para trás da cabeça
    if u < 0:
        return 1 - math.hypot(u / 9.0, y / 8.5)   # frente arredondada
    k = u / 42.0
    if k >= 1:
        return -1
    mid = math.sin(u * 0.22 + p) * 3.2 * k                              # a cauda serpenteia
    side = 1 if y > mid else -1
    lick = math.sin(u * 0.55 + p * 2 + side * 1.1) * 0.5 + math.sin(u * 0.31 + p + side * 2.0) * 0.5
    r = 8.5 * (1 - k) ** 0.8 + lick * 3.4 * min(1, u / 9.0) * (1 - k * 0.6)   # línguas nas bordas
    if r <= 0.4:
        return -1
    return (1 - abs(y - mid) / r) * (1 - 0.75 * k)


for f in range(N):
    px = [(0, 0, 0, 0)] * (W * H)
    for i in range(W * H):
        v = heat(i % W, i // W - H / 2 + 0.5, f / N)
        for level, color in RAMP:
            if v > level:
                px[i] = color
    # faíscas que ficam para trás
    for n, (y0, off) in enumerate(((-8, 0.0), (7, 0.37), (-3, 0.7))):
        q = (f / N + off) % 1.0
        x, y = int(HEAD - 14 - 28 * q), int(H / 2 + y0 + 2 * math.sin(6 * q + n))
        if px[y * W + x][3] == 0 and q < 0.85:
            px[y * W + x] = RAMP[2][1] if q < 0.5 else RAMP[1][1]
    png.write(OUT % f, W, H, px)
