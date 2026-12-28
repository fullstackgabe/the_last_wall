#!/usr/bin/env python3
"""Chama verde do chão com as mesmas cinco cores da bola de fogo (tools/fireball.py) (usuário 28/12).
Lê os quadros originais do commit 6a48acd, então pode rodar de novo."""
import os
import subprocess
import tempfile
import png

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
F = "fx/green_flame/frame_%03d.png"
EDGE, DARK, MID, LIGHT, CORE = [(24, 84, 30, 255), (52, 150, 44, 255), (112, 216, 66, 255),
                                (196, 248, 108, 255), (248, 255, 214, 255)]

for i in range(8):
    with tempfile.NamedTemporaryFile(suffix=".png") as t:
        t.write(subprocess.run(["git", "show", "6a48acd:" + F % i], cwd=ROOT, capture_output=True, check=True).stdout)
        t.flush()
        w, h, px = png.read(t.name)
    near = lambda k: [px[j] if 0 <= j < w * h else (0, 0, 0, 0) for j in (k - 1, k + 1, k - w, k + w)]
    pale = lambda q: q[3] > 20 and q[2] > 60
    out = []
    for k, q in enumerate(px):
        if q[3] <= 20:
            out.append((0, 0, 0, 0))
        elif pale(q):
            out.append(CORE if all(pale(n) for n in near(k)) else LIGHT)
        elif any(n[3] <= 20 for n in near(k)):
            out.append(EDGE)          # contorno escuro, como o da bola
        elif q[1] < 235 or any(m[3] <= 20 for n in (k - 2, k + 2, k - 2 * w, k + 2 * w) if 0 <= n < w * h for m in [px[n]]):
            out.append(DARK)
        else:
            out.append(MID)
    png.write(os.path.join(ROOT, F % i), w, h, out)
