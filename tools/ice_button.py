"""Botão de gelo com neve em cima (84×24 em 3×; as 4 linhas de cima são da neve). Precisa do ffmpeg.
Uso: python3 tools/ice_button.py ui"""
import subprocess, sys
OUT = sys.argv[1]; W, H, T = 84, 24, 4
SNOW = [3, 3, 2, 2, 1, 1, 2, 2, 3, 3, 3, 2, 2, 2, 1, 1, 1, 2, 2, 3, 3, 2]
def hx(s): return bytes(int(s[i:i + 2], 16) for i in (0, 2, 4)) + b"\xff"
def make(name, edge, line, fill, low, snow="f4fbff", snow_low="c4e1f0", W=W, H=H, T=T, zoom=3):
    b = bytearray(W * H * 4)
    def put(x, y, c): b[(y * W + x) * 4:(y * W + x) * 4 + 4] = hx(c)
    h = H - T
    for y in range(T, H):
        for x in range(W):
            j = y - T; d = min(x, j, W - 1 - x, h - 1 - j); c = min(x, W - 1 - x) + min(j, h - 1 - j)
            if c < 2: continue
            put(x, y, edge if d == 0 or c == 2 else line if d == 1 or c == 3 else low if j >= h - 4 else fill)
    for x in range(3, W - 3):
        k = SNOW[x % len(SNOW)] if 5 < x < W - 6 else 1
        for y in range(T + 1 - k, T + 2):  put(x, y, snow if y < T + 1 else snow_low)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-i", "-",
        "-vf", f"scale=iw*{zoom}:ih*{zoom}:flags=neighbor", f"{OUT}/{name}.png"], input=bytes(b), check=True)
make("ice_button", "12304a", "e2f5ff", "8cc3dd", "6faac8")
make("ice_button_hover", "12304a", "ffffff", "b4def0", "93cbe2")
## escuros (ação secundária): azul-noite, com a mesma neve branca
DARK = ("06101f", "4a6a94", "1b3558", "152b49"); DARK_HOVER = ("06101f", "7c98c2", "264873", "1f3c62")
make("ice_button_dark", *DARK)
make("ice_button_dark_hover", *DARK_HOVER)
## blocos de 9 partes, no mesmo pixel dos botões (3×), para os painéis e o menu das torres; o miolo de 22 px
## repete a neve. Mesmas cores dos botões: painel = escuro, torre = claro; sem ouro (`_off`) só o bloco apaga
P = dict(W=34, H=20, T=4, zoom=3)
make("ice_panel", *DARK, **P)
make("ice_panel_hover", *DARK_HOVER, **P)
make("ice_slot", "12304a", "e2f5ff", "8cc3dd", "6faac8", **P)
make("ice_slot_hover", "12304a", "ffffff", "b4def0", "93cbe2", **P)
make("ice_slot_off", "06101f", "33475f", "1a293c", "152231", **P)
