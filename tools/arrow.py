#!/usr/bin/env python3
"""Flecha da torre (usuário 28/12): haste de madeira, ponta de pedra e penas brancas, na diagonal, ponta para cima-direita."""
import os
import png

N = 26
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "projectiles", "arrow.png")
DARK = (24, 20, 26, 255)
WOOD, WOOD_D = (150, 102, 48, 255), (98, 62, 30, 255)
STONE = [(236, 240, 244, 255), (178, 184, 192, 255), (112, 118, 130, 255)]
FEATHER = [(246, 248, 250, 255), (200, 206, 214, 255), (146, 152, 164, 255)]

px = {}
for x in range(N):
    for y in range(N):
        s, d = x + y - 4, x - y        # s = ao longo da flecha, d = para o lado (y para cima)
        a = abs(d)
        if 8 <= s <= 34 and a <= 1:
            px[x, y] = WOOD if (s // 2) % 2 == 0 or d < 0 else WOOD_D
        if 32 <= s <= 42 and a <= (43 - s) * 0.62 and not (s < 34 and a < 2):
            px[x, y] = STONE[0] if d < 0 else STONE[1] if d < 3 else STONE[2]
        if 1 <= a <= 5 and 4 <= s + a <= 14 and s >= 3:
            px[x, y] = FEATHER[0] if d < 0 and (s + a) % 4 else FEATHER[1] if d < 0 or (s + a) % 4 else FEATHER[2]
edge = {(x + i, y + j) for x, y in px for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))} - set(px)
assert all(0 <= x < N and 0 <= y < N for x, y in edge), "saiu da tela"
for p in edge:
    px[p] = DARK
png.write(OUT, N, N, [px.get((k % N, N - 1 - k // N), (0, 0, 0, 0)) for k in range(N * N)])
