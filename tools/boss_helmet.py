#!/usr/bin/env python3
"""Morte do Rei do Gelo: troca a coroa que sobra no chão pelo elmo inteiro, de frente (usuário 28/12).
Recorta o elmo de death/south/frame_000 e põe no lugar da coroa nos quadros 14 a 23. Rodar uma vez só."""
import os
import png

B = os.path.join(os.path.dirname(__file__), "..", "characters/night_king/death/south/frame_%03d.png")
TOP = 36                                   # 1ª linha do elmo no quadro 0
CROWN_Y = 117                              # 1ª linha da coroa parada no chão (quadro 23)
LIFT = 8                                   # sobe para o queixo ficar na altura do chão
FACE = {57: (77, 96), 58: (77, 95), 59: (78, 95), 60: (79, 94), 61: (79, 94), 62: (79, 94), 63: (79, 94),
        64: (79, 94), 65: (80, 93), 66: (80, 93), 67: (81, 92), 68: (82, 91), 69: (82, 91), 70: (84, 90)}
FALL = {14: -52, 15: -37, 16: -15}         # queda da coroa, em linhas acima do chão

w, h, first = png.read(B % 0)
helmet = {}
for y in range(TOP, 71):
    x0, x1 = FACE.get(y, (76, 97))
    for x in range(x0, x1 + 1):
        if first[y * w + x][3] > 20:
            helmet[(x, y - TOP)] = first[y * w + x]
last = png.read(B % 23)[2]
crown = {(x, y): last[y * w + x] for y in range(CROWN_Y, 139) for x in range(76, 98) if last[y * w + x][3] > 20}
assert len(crown) < 480, "o elmo já está nos quadros"
for i in range(14, 24):
    px = list(png.read(B % i)[2])
    oy = FALL.get(i, 0)
    for (x, y), q in crown.items():
        k = (y + oy) * w + x
        if px[k][3] > 20 and sum(abs(px[k][c] - q[c]) for c in range(3)) < 110:
            px[k] = (0, 0, 0, 0)
    for (x, y), q in helmet.items():
        k = (y + CROWN_Y - LIFT + oy) * w + x
        if px[k][3] <= 20:                 # os estilhaços passam na frente
            px[k] = q
    png.write(B % i, w, h, px)
