#!/usr/bin/env python3
"""Gera e confere um patch BPS. Uso: bps.py ORIGINAL NOVO SAIDA.bps"""
import sys, zlib
def num(n):
    o = bytearray()
    while True:
        x = n & 127; n >>= 7
        if n == 0: o.append(x | 128); return bytes(o)
        o.append(x); n -= 1
def cria(a, b):
    o = bytearray(b"BPS1" + num(len(a)) + num(len(b)) + num(0)); i = 0; rel = 0; fonte = 0
    def igual(i): return i < len(a) and a[i] == b[i]
    lit = bytearray()
    def solta():
        nonlocal lit
        if lit: o.extend(num((len(lit) - 1) << 2 | 1) + lit); lit = bytearray()
    while i < len(b):
        j = i
        while j < len(b) and igual(j): j += 1
        if j - i >= 4: solta(); o.extend(num((j - i - 1) << 2)); i = j; continue
        k = a.find(b[i:i + 10]) if len(b) - i >= 10 and len(set(b[i:i + 10])) > 2 else -1
        if k >= 0:                                  # trecho movido: só aponta para a ROM original
            j = 10
            while i + j < len(b) and k + j < len(a) and b[i + j] == a[k + j]: j += 1
            solta(); d = k - fonte
            o.extend(num((j - 1) << 2 | 2) + num(abs(d) << 1 | (d < 0))); fonte = k + j; i += j; continue
        if i:
            j = i
            while j < len(b) and b[j] == b[i - 1]: j += 1
            if j - i >= 8:
                solta(); d = i - 1 - rel
                o.extend(num((j - i - 1) << 2 | 3) + num(abs(d) << 1 | (d < 0))); rel = i - 1 + j - i; i = j; continue
        lit.append(b[i]); i += 1
    solta()
    for x in (a, b): o.extend(zlib.crc32(x).to_bytes(4, "little"))
    return bytes(o) + zlib.crc32(o).to_bytes(4, "little")
def aplica(a, p):
    k = 4
    def ler():
        nonlocal k
        r, s = 0, 1
        while True:
            x = p[k]; k += 1; r += (x & 127) * s
            if x & 128: return r
            s <<= 7; r += s
    ler(); n = ler(); m = ler(); k += m
    o = bytearray(); sr = tr = 0
    while k < len(p) - 12:
        c = ler(); q = (c >> 2) + 1; c &= 3
        if c == 0: o += a[len(o):len(o) + q]
        elif c == 1: o += p[k:k + q]; k += q
        else:
            d = ler(); d = -(d >> 1) if d & 1 else d >> 1
            if c == 2: sr += d; o += a[sr:sr + q]; sr += q
            else:
                tr += d
                for _ in range(q): o.append(o[tr]); tr += 1
    assert len(o) == n and zlib.crc32(o) == int.from_bytes(p[-8:-4], "little")
    return bytes(o)
if __name__ == "__main__":
    a, b = (open(x, "rb").read() for x in sys.argv[1:3]); p = cria(a, b)
    assert aplica(a, p) == b
    open(sys.argv[3], "wb").write(p); print("BPS de", len(p), "bytes, conferido")
