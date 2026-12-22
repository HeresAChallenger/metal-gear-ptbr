#!/usr/bin/env python3
"""Fonte 8x8 em português para Metal Gear (MSX2). Parte da fonte fina do MG2 e a engrossa para
combinar com as maiúsculas do jogo. Os códigos 0x60-0x98 (katakana) viram letras em português."""
from fonte_base import letra
LETRAS = "abcdefghijklmnopqrstuvwxyzáàâãéêíóôõúçÁÀÂÃÉÊÍÓÔÕÚÇ"
EXTRA = ':"ºª/'                       # 0x92-0x96
COD = {c: 0x60 + i for i, c in enumerate(LETRAS + EXTRA)}
COD.update({c: ord(c) for c in "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"})
COD.update({" ": 0, "!": 0x3D, "‼": 0x3E, "-": 0x40, "?": 0x5B, ".": 0x5C, ",": 0x5E, "\x01": 0x97, "\x02": 0x98})
MAO = {
    "m": ". . ###.##. ##.#.## ##.#.## ##.#.## ##.#.##", "w": ". . ##...## ##.#.## ##.#.## ####### .##.##.",
    ".": ". . . . . .##.... .##....", ",": ". . . . . .##.... .##.... ##.....",
    "\x01": "##. ##. ### ##. ##. ##. .##", "\x02": ". . ### ##. ##. ##. ##.",
    ":": ". .##.... .##.... . .##.... .##....",
}
def mao(s):
    l = [int(x.replace("#", "1").replace(".", "0").ljust(8, "0"), 2) for x in s.split()]
    return bytes(l + [0] * (8 - len(l)))
def bits(c):
    if c in MAO: return mao(MAO[c])
    b = letra(c)
    if c in 'ºª"/': return b
    return bytes((x << 1 | x) & 0xFF for x in b)
def aplica(rom, base):
    """base = endereço da fonte na ROM; caractere c em base + 8*(c-0x30)."""
    def pos(c): return base + 8 * (c - 0x30)
    # maiúsculas, algarismos e pontuação sobem uma linha, para as descidas (g, p, ç) caberem embaixo
    for c in list(range(0x30, 0x3A)) + [0x3D, 0x3E, 0x40] + list(range(0x41, 0x5C)):
        g = rom[pos(c):pos(c) + 8]
        assert g[0] == 0, hex(c)
        rom[pos(c):pos(c) + 8] = g[1:] + b"\0"
    for c, k in COD.items():
        if k >= 0x60 or c in ".,":
            rom[pos(k):pos(k) + 8] = bits(c)
