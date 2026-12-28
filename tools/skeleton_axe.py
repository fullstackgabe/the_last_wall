#!/usr/bin/env python3
"""Golpe de frente do esqueleto: o machado descia com a lâmina para trás (usuário 28/12). Troca o machado dos
quadros 4, 5 e 6 pelos dos quadros 7 e 0 girados (90 e 180 graus, sem borrar). Lê os originais do commit 6a48acd."""
import os
import subprocess
import tempfile
import png

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
F = "characters/skeleton/attack/south/frame_%03d.png"
CLEAR = (0, 0, 0, 0)


def load(i):
    with tempfile.NamedTemporaryFile(suffix=".png") as t:
        t.write(subprocess.run(["git", "show", "6a48acd:" + F % i], cwd=ROOT, capture_output=True, check=True).stdout)
        t.flush()
        w, h, px = png.read(t.name)
    return w, h, {(k % w, k // w): q for k, q in enumerate(px) if q[3] > 20}


def save(i, w, h, d):
    png.write(os.path.join(ROOT, F % i), w, h, [d.get((k % w, k // w), CLEAR) for k in range(w * h)])


w, h, f0 = load(0)
f4, f5, f6, f7 = (load(i)[2] for i in (4, 5, 6, 7))

# machado do quadro 7 (abaixo da mão) e do quadro 0 (acima da mão), em relação à mão
low = {(x - 46, y - 73): q for (x, y), q in f7.items() if x <= 47 and y >= 75 and not (x >= 45 and y >= 96)}
up = {(x - 37, y - 52): q for (x, y), q in f0.items() if x <= 45 and y <= 48 and not (x >= 44 and y >= 40)}

# quadros 4 e 5: tira o machado antigo e põe o novo, lâmina para o lado em que ele desce
body = {p: q for p, q in f5.items() if not (59 <= p[0] <= 73 and p[1] >= 87 or 59 <= p[0] <= 65 and 83 <= p[1] < 87 or 54 <= p[0] <= 58 and p[1] >= 89)}
hit = dict(body)
for (dx, dy), q in low.items():
    hit[(59 + dy, 81 - dx)] = q
save(5, w, h, hit)
arc = {p: q for p, q in f4.items() if f5.get(p) != q}
for p, q in list(arc.items()):          # restos escuros no meio do rastro
    if q[2] < 170:
        arc[p] = arc.get((p[0] + 1, p[1]), arc.get((p[0] - 1, p[1]), q))
slash = dict(arc)
slash.update(hit)
save(4, w, h, slash)

# quadro 6: a perna que o machado antigo escondia vem do quadro 7
back = {p: q for p, q in f6.items() if not (45 <= p[0] <= 57 and p[1] >= 79)}
for (x, y), q in f7.items():
    if 48 <= x <= 60 and y >= 79:
        back.setdefault((x - 2, y), q)
for (dx, dy), q in up.items():
    p = (50 - dx, 74 - dy)
    if p[1] >= 80:
        back[p] = q
save(6, w, h, back)
