#!/usr/bin/env python3
"""Cria um disquete vazio de 720 KB (FAT12) com MGSAVE.DAT, para o save do Metal Gear em português.
Uso: cria_disquete.py SAIDA.dsk"""
import sys
VAGAS = 16
def disco():
    d = bytearray(737280)
    b = bytearray(512)
    b[0:3] = b"\xeb\xfe\x90"; b[3:11] = b"MG1SAVE "
    b[11:30] = bytes([0, 2, 2, 1, 0, 2, 112, 0, 0xA0, 5, 0xF9, 3, 0, 9, 0, 2, 0, 0, 0])
    b[0x1E] = 0xC9                                  # nada a iniciar por este disquete
    b[510:512] = b"\x55\xaa"
    d[0:512] = b
    n = VAGAS                                       # clusters de 1 KB, a partir do 2, em sequência
    fat = [0xFF9, 0xFFF] + [c + 1 for c in range(2, 2 + n - 1)] + [0xFFF]
    f = bytearray(1536)
    for i, v in enumerate(fat):
        o = i * 3 // 2
        if i & 1: f[o] |= (v & 15) << 4; f[o + 1] = v >> 4
        else: f[o] = v & 255; f[o + 1] |= v >> 8
    d[512:2048] = f; d[2048:3584] = f
    e = bytearray(32); e[0:11] = b"MGSAVE  DAT"; e[24:26] = ((1987 - 1980) << 9 | 7 << 5 | 7).to_bytes(2, "little")
    e[26:28] = (2).to_bytes(2, "little"); e[28:32] = (n * 1024).to_bytes(4, "little")
    d[3584:3616] = e
    for i in range(n): d[14 * 512 + i * 1024:14 * 512 + i * 1024 + 5] = b"MGSV" + bytes([i])
    return bytes(d)
if __name__ == "__main__": open(sys.argv[1], "wb").write(disco())
