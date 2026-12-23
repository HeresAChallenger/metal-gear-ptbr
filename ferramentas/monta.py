#!/usr/bin/env python3
"""Monta a ROM em português. Uso: monta.py ROM_JAPONESA SAIDA.rom   (precisa da ROM original, CRC32 FAFE1303)"""
import os, re, subprocess, sys, tempfile, zlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fonte
from fonte import COD
AQUI = os.path.dirname(os.path.abspath(__file__))
JANELA = {0: (7, 1), 1: (19, 3), 2: (16, 5), 3: (23, 5), 4: (17, 2)}
BANCO = 16                      # textos nos bancos 16-18, vistos em 0x6000-0xBFFF

def cod(s):
    s = s.replace("{t}", "\x01").replace("{r}", "\x02").replace("!!", "‼")
    return bytes(COD[c] for c in s)

def quebra(par, larg):
    if len(par) <= larg: return [par]
    out, l = [], ""
    for p in par.split(" "):
        n = (l + " " + p) if l else p
        if len(n) > larg: out.append(l); n = p
        l = n
    return out + [l]

def textos():
    T, erros = {}, []
    for ln in open(os.path.join(AQUI, "textos.txt"), encoding="utf-8"):
        ln = ln.rstrip("\n")
        if not ln or ln[0] == "#": continue
        m = re.match(r"([0-9A-F]{2}) (?:vazio|\[(\d)\] (.*))$", ln)
        assert m, ln
        n = int(m[1], 16); assert n not in T
        if m[2] is None: T[n] = b"\xff"; continue
        t = int(m[2]); s = m[3].replace("!!", "‼"); larg, alt = JANELA[t]
        ob = s.endswith("{obtido}"); s = s.replace("{obtido}", "")
        pgs, brutas = [], s.split("//")
        for i, p in enumerate(brutas):
            if n != 0x2D: p = p.strip(" ")
            else: p = p[1:] if p.startswith(" ") else p; p = p.rstrip(" ")
            ls = [q for par in p.split("|") for q in quebra(par, larg)]
            if n == 0x2D and i == 0: ls = [x.strip() for x in ls]
            fim = i == len(brutas) - 1
            cabe = larg - 1 if (len(ls) == alt and not fim) else larg   # o cursor ocupa o último lugar
            if len(ls) > alt or any(len(x) > larg for x in ls) or len(ls[-1]) > cabe:
                erros.append("%02X (%dx%d): %s" % (n, larg, alt, ls)); continue
            pgs.append(b"\xfe".join(cod(x) for x in ls))
            assert len(pgs[-1]) < 0xEF
        if n in SEM_CURSOR or len(pgs) == 1: hi = 0
        else: hi = 0x10
        T[n] = bytes([t | hi]) + b"\xfd".join(pgs) + (b"\xd9" if ob else b"") + b"\xff"
    assert not erros, "\n" + "\n".join(erros)
    assert sorted(T) == list(range(1, 160)), set(range(1, 160)) - set(T)
    return T

# passam sozinhos no original (sem o sinal de continuar)
SEM_CURSOR = {0x0F, 0x1F, 0x24, 0x2D, 0x3D, 0x6D, 0x8B}

def troca(d, o, antes, depois):
    assert bytes(d[o:o + len(antes)]) == antes, "%05X %s" % (o, d[o:o + len(antes)].hex())
    d[o:o + len(depois)] = depois

def iguala_crc(d, alvo):
    """4 últimos bytes (sem uso) para dar o CRC32 da ROM original, que o MiSTer reconhece."""
    t0 = []
    for i in range(256):
        c = i
        for _ in range(8): c = c >> 1 ^ (0xEDB88320 if c & 1 else 0)
        t0.append(c)
    alto = {c >> 24: i for i, c in enumerate(t0)}
    c = alvo ^ 0xFFFFFFFF
    for _ in range(4):
        i = alto[c >> 24]; c = (c ^ t0[i]) << 8 & 0xFFFFFFFF | i
    antes = zlib.crc32(d[:-4]) ^ 0xFFFFFFFF
    d[-4:] = (c ^ antes).to_bytes(4, "little")
    assert zlib.crc32(d) == alvo

def rotulo(d, b, a, antes, depois, dx=0):
    base = {0: 0x4000, 1: 0x6000, 2: 0x8000, 6: 0xA000, 15: 0xA000}[b]
    o = b * 0x2000 + a - base
    antes = antes.replace("_", "\0").encode(); depois = depois.ljust(len(antes))
    assert len(depois) == len(antes) and bytes(d[o + 2:o + 2 + len(antes)]) == antes, (antes, d[o:o + 20])
    d[o] += dx; d[o + 2:o + 2 + len(antes)] = cod(depois)

def nomes(d):
    B = 6 * 0x2000 - 0xA000
    L = [l.rstrip("\n").split("\t") for l in open(os.path.join(AQUI, "nomes.txt"), encoding="utf-8") if l[0] != "#"]
    armas, itens = ([x[1] for x in L if x[0] == q] for q in ("arma", "item"))
    assert (len(armas), len(itens)) == (8, 25)
    ult = max(d[B + 0xB8FD + 2 * i] | d[B + 0xB8FE + 2 * i] << 8 for i in range(25))
    fim = d.index(b"\xff", B + ult) + 1 - B
    cauda = 0xC000
    while d[B + cauda - 1] == 0xFF: cauda -= 1
    cauda += 1                                     # guarda o 0xFF que pode ser dado
    fa = d.index(b"\xff", B + max(d[B + 0xB865 + 2 * i] | d[B + 0xB866 + 2 * i] << 8 for i in range(8))) + 1 - B
    areas = [[0xB875, fa], [0xB92F, fim], [cauda, 0xC000]]
    # os títulos dos dois menus ficam mais curtos e deixam 16 bytes livres
    for a, antes, novo in (
            (0xB805, b"\x48\x10WEAPON\0\0SELECT\xfe\x68\x90OPTION\xff", b"\x68\x10" + cod("ARMAS") + b"\xfe\x68\x90" + cod("OPÇÃO") + b"\xff"),
            (0xB81F, b"\x40\x10EQUIPMENT\0\0SELECT\xff", b"\x58\x10" + cod("EQUIPAMENTO") + b"\xff")):
        troca(d, B + a, antes, novo); areas.append([a + len(novo), a + len(antes)])
    for a, z in areas: d[B + a:B + z] = b"\xff" * (z - a)
    for tab, lista, lim in ((0xB865, armas, 10.5), (0xB8FD, itens, 7)):
        for i, s in enumerate(lista):
            c = cod(s) + b"\xff"
            assert sum(.5 if x in (0x97, 0x98) else 1 for x in c[:-1]) <= lim, s
            livres = [x for x in areas if x[1] - x[0] >= len(c)]
            assert livres, "falta espaço para " + s
            ar = min(livres, key=lambda x: x[1] - x[0])
            d[B + ar[0]:B + ar[0] + len(c)] = c
            d[B + tab + 2 * i:B + tab + 2 * i + 2] = ar[0].to_bytes(2, "little"); ar[0] += len(c)

# onde a partida volta: (sala, sala anterior), os 31 pontos de retorno do jogo (banco 6, BE73h)
MARCADOR = "-"
_L = """7979 INÍCIO|7900 PRÉDIO 1|F003 PRÉDIO 1-1º ANDAR|F01F PRÉDIO 1-3º ANDAR|F227 PRÉDIO 1-3º ANDAR|F10F PRÉDIO 1-1º ANDAR
F11B PRÉDIO 1-2º ANDAR|F235 PRÉDIO 1-TERRAÇO|F13F PRÉDIO 1-SUBSOLO|F348 PRÉDIO 2-1º ANDAR|F5CE PRÉDIO 2-1º ANDAR
F35F PRÉDIO 2-SUBSOLO|F5CF PRÉDIO 2-SUBSOLO|F458 PRÉDIO 2-TERRAÇO|F69A PRÉDIO 2-TERRAÇO|F351 PRÉDIO 2-2º ANDAR
F5CD PRÉDIO 2-2º ANDAR|F76D PRÉDIO 3|FA73 PRÉDIO 3-SUBSOLO|A508 SOLITÁRIA|0ACC PRÉDIO 1-1º ANDAR|400B RUMO AO PRÉDIO 2
4945 PRÉDIO 2-1º ANDAR|7D5D PRÉDIO 2-SUBSOLO|387B PRÉDIO 1-SUBSOLO|664B RUMO AO PRÉDIO 3|6C68 PRÉDIO 3|694E CANAL
6E6B PRÉDIO 3|7674 PRÉDIO 3-SUBSOLO|7B38 PASSAGEM SECRETA"""
LUGARES = [(int(x[:2], 16), int(x[2:4], 16), x[5:]) for x in _L.replace("\n", "|").split("|")]
assert len(LUGARES) == 31

def disco(d, jp):
    """Salvar em disquete: disco.asm no banco 19, com as ligações nos bancos 0 e 15."""
    chama = lambda o: jp[o + 1] | jp[o + 2] << 8
    assert jp[0xAF] == 0xCD
    q = lambda nome, x, s: "%s: db %s\n" % (nome, ",".join(map(str, bytes([x, 0xA0]) + cod(s) + b"\xff")))
    inc = "IMPRIME equ %d\nPROCURA equ 0BBECh\nERROSALV equ 0B9FBh\nERROCARR equ 0BB99h\nCARREGOU equ 0BB7Eh\nSAIDA equ 0BADBh\n" % chama(0xAF)
    inc += q("MLIMPA", 0x10, " " * 19) + q("MESPERE", 0x18, "ESPERE...") + q("MSALVO", 0x18, "JOGO SALVO!")
    inc += q("MERRO1", 0x18, "ERRO NO DISQUETE") + q("MERRO2", 0x18, "FALTA MGSAVE.DAT")
    inc += q("MERRO3C", 0x18, "NOME NÃO EXISTE") + q("MERRO3S", 0x18, "DISQUETE CHEIO") + q("MERRO4", 0x18, "ERRO AO GRAVAR") + q("MFITA", 0x10, "SEM DISQUETE  :FITA") + q("MSEMDRIVE", 0x18, "SEM DRIVE: FITA") + q("MSEMRAM", 0x18, "SEM RAM: FITA") + q("MINATIVO", 0x10, "DRIVE INATIVO")
    # lista de jogos salvos
    qy = lambda nome, x, y, s: "%s: db %s\n" % (nome, ",".join(map(str, bytes([x, y]) + cod(s) + b"\xff")))
    inc += "MARCADOR equ %d\n" % cod(MARCADOR)[0]
    inc += qy("MCABECA", 0x18, 0x28, "NOME   LOCAL         CARTÃO") + qy("MSETAS", 0x18, 0xB0, "SETAS ESCOLHEM NA LISTA")
    inc += qy("MLENDO", 0x18, 0x40, "LENDO O DISQUETE...") + qy("MVAZIO", 0x18, 0x40, "NENHUM JOGO SALVO")
    inc += qy("MLERRO", 0x18, 0x40, "ERRO AO LER A LISTA") + qy("MLFALTA", 0x18, 0x40, "FALTA MGSAVE.DAT")
    nomes = [""] + sorted({n for _, _, n in LUGARES})
    inc += "LUGARES: db %s\n" % ",".join("%d,%d,%d" % (a, b, nomes.index(n)) for a, b, n in LUGARES)
    inc += "NOMELUG: dw %s\n" % ",".join("LUG%d" % i for i in range(len(nomes)))
    for i, n in enumerate(nomes): inc += "LUG%d: db %s\n" % (i, ",".join(map(str, cod(n) + b"\xff")))
    with tempfile.TemporaryDirectory() as t:
        open(t + "/disco_textos.inc", "w").write(inc)
        open(t + "/disco.asm", "w").write(open(os.path.join(AQUI, "disco.asm"), encoding="utf-8").read())
        subprocess.run(["pasmo", "disco.asm", "d.bin"], cwd=t, check=True)
        c = open(t + "/d.bin", "rb").read()
    assert len(c) <= 0x2000
    d[19 * 0x2000:19 * 0x2000 + len(c)] = c
    # banco 0: o dicionário de textos não é mais usado; sobra lugar para as três entradas
    velho = jp[0x12FD:0x1322]
    assert velho[:5] == bytes.fromhex("fed94f2005") and velho[-2:] == b"\x18\xbe"
    novo = bytes.fromhex("3e013202cf2318db")                                    # 52FD: só o modo "obtido"
    novo += bytes([0x3E, 19, 0xCD, 0x0F, 0x53, 0xCD, 0, 0x60, 0x3E, 1])         # 5305: chama o banco 19
    novo += bytes([0x32, 0xF1, 0xF0, 0x32, 0, 0x60, 0xC9])                      # 530F: põe o banco A
    novo += bytes([0, 0x3E, 19, 0x32, 0, 0x60, 0xC3, 3, 0x60])                  # 5317: partida (5316: vinda de H.READ)
    d[0x12FD:0x12FD + len(novo)] = novo; assert len(novo) <= 0x25
    troca(d, 2, b"\xf3\x41", b"\x17\x53")
    # banco 15
    o = 15 * 0x2000 - 0xA000
    troca(d, o + 0xB9D5, bytes.fromhex("3e01cdea00"), bytes.fromhex("cd05530000"))
    troca(d, o + 0xBB5D, bytes.fromhex("cdecbb"), bytes.fromhex("cd0553"))
    troca(d, o + 0xBBCE, bytes.fromhex("3e0232a1c62143bdcddc40"), bytes.fromhex("cd0553") + bytes(8))                             # tentar de novo volta a pedir o nome
    troca(d, o + 0xBB16, bytes.fromhex("3e0132a1c6c3c7b9"), bytes.fromhex("cd0553c9"))
    for a in (0xBA48, 0xBAC4, 0xBB00, 0xBBCA): troca(d, o + a, b"\xcb\x76", b"\xcb\x46")   # tecla Y vira S
    # lista: o passo 0 lê o disquete, e cada tecla passa pelo banco 19
    lista = bytes.fromhex("cd0553")
    troca(d, o + 0xB9B1, bytes.fromhex("cdd3bc"), lista); troca(d, o + 0xBB39, bytes.fromhex("cdd3bc"), lista)
    troca(d, o + 0xBC41, bytes.fromhex("af32acfccd9f004f"), lista + bytes.fromhex("3a0af14f00"))
    troca(d, o + 0xBB4E, bytes.fromhex("21a4bdcddc40"), bytes(6))                 # apagaria uma linha da lista
    troca(d, o + 0xBC9C, bytes.fromhex("115030"), bytes.fromhex("111898"))        # nome ao lado do pedido
    troca(d, o + 0xBCB6, bytes.fromhex("01a0a0"), bytes.fromhex("01b0f0"))        # janela maior
    for a, f in ((0xBCF1, 0xBCFC), (0xBD0F, 0xBD1A)):
        troca(d, o + a, b"\x10\x30", b"\x10\x10"); troca(d, o + f, b"\xfe\x18\x40", b"\xfe\x18\x18")
    assert [tuple(jp[6 * 0x2000 + 0x1E73 + 2 * i:][:2]) for i in range(31)] == [x[:2] for x in LUGARES]
    def rot(a, antes, depois):
        antes = antes.replace("_", "\0").replace("?", "[").encode()
        troca(d, o + a, antes, cod(depois.ljust(len(antes))))
    rot(0xBCF3, "SAVE_MODE", "SALVAR"); rot(0xBCFF, "INPUT_FILE_NAME", "NOME DO ARQUIVO")
    rot(0xBD11, "LOAD_MODE", "CARREGAR"); rot(0xBD1D, "INPUT_FILE_NAME", "NOME DO ARQUIVO")
    rot(0xBD2F, "SAVING", "ESPERE"); rot(0xBD38, "SAVE_ERROR", "NÃO SALVOU")
    rot(0xBD45, "VERIFY_ERROR", "NÃO CONFERE"); rot(0xBD54, "VERIFY_SUCCESS", "GRAVAÇÃO OK")
    rot(0xBD65, "RETRY?", "OUTRA?"); rot(0xBD6E, "VERIFY?_", "CONFERE?")
    rot(0xBD79, "YES____Y", "SIM    S"); rot(0xBD84, "NO_____N", "NÃO    N"); rot(0xBD8F, "ING", "...")
    rot(0xBD95, "SKIP", "PULA"); rot(0xBD9C, "FOUND__", "ACHEI"); rot(0xBDA6, "LOAD_ERROR", "NÃO ABRIU")

def monta(jp):
    assert zlib.crc32(jp) == 0xFAFE1303, "não é a ROM japonesa original"
    d = bytearray(jp) + bytearray(0x20000)          # 256 KB, 32 bancos
    fonte.aplica(d, 9 * 0x2000 + 0xB0B2 - 0xA000)
    nomes(d)
    # textos: tabela em 0x6000, dicionário vazio (só a entrada D9 é usada, para ligar o modo "obtido")
    T = textos(); tab = bytearray(); corpo = bytearray(b"\xff")
    base = 0x6000 + 159 * 2 + 0x5F * 2
    for n in range(1, 160):
        if T[n] == b"\xff": tab += base.to_bytes(2, "little"); continue
        tab += (base + len(corpo)).to_bytes(2, "little"); corpo += T[n]
    dic = 0x6000 + len(tab)
    tab += base.to_bytes(2, "little") * 0x5F
    tudo = tab + corpo
    assert len(tudo) <= 0x6000
    d[BANCO * 0x2000:BANCO * 0x2000 + len(tudo)] = tudo
    print("textos: %d bytes de 24576" % len(tudo))
    # trava de região vira `ret`, e o espaço dela guarda a rotina que põe os bancos 16-17-18
    trava = bytes.fromhex("2a2b007de6f7c200007ce6cfc20000c9")
    desde_a = bytes.fromhex("e521f1f0320060")                  # bancos_desde_a
    ba = jp.index(desde_a) + 0x4000
    troca(d, 0x1322, trava, bytes([0xC9, 0xF3, 0xF5, 0x3E, BANCO, 0xC3, ba & 255, ba >> 8]))
    NOVA = (0x5323).to_bytes(2, "little")
    # GetText e DecodeText: call bancos_10_11_12 -> call nossa rotina
    i = jp.index(bytes.fromhex("117da3"))                       # ld de,A37D
    assert jp.count(bytes.fromhex("117da3")) == 1
    troca(d, i, b"\x11\x7d\xa3", b"\x11\x00\x60")
    j = jp.index(bytes.fromhex("11cabb")); assert jp.count(bytes.fromhex("11cabb")) == 1
    pass    # o dicionário sai em disco()
    abc = None
    for k in range(i - 20, i):                                  # o call antes da tabela
        if jp[k] == 0xCD and 0x4240 < (jp[k + 1] | jp[k + 2] << 8) < 0x42A0: abc = jp[k:k + 3]; k0 = k; break
    usos = [k for k in range(0x1200, 0x1322) if jp[k:k + 3] == abc]
    print("bancos A-B-C:", abc.hex(), [hex(k + 0x4000) for k in usos], "i", hex(i + 0x4000))
    k1 = next(k for k in usos if k > i)
    for k in (k0, k1): d[k + 1:k + 3] = NOVA
    # letreiros
    rotulo(d, 0, ACHA(jp, b"\x6c\x58PAUSE"), "PAUSE", "PAUSA")
    o = -1
    while (o := jp.find(b"\x48\x88PUSH\0SPACE\0KEY", o + 1)) >= 0:
        d[o] += 8; d[o + 2:o + 16] = cod("TECLE ESPAÇO  ")
    rotulo(d, 2, ACHA(jp, b"\x48\x88\0\0PLAY"), "__PLAY_START__", " INICIAR JOGO ")
    rotulo(d, 2, ACHA(jp, b"\x50\x70CONTINUE"), "CONTINUE__F5", "CONTINUAR F5")
    rotulo(d, 2, ACHA(jp, b"\x10\xc1LIFE"), "LIFE", "VIDA")
    rotulo(d, 2, ACHA(jp, b"\x08\xc9CLASS"), "CLASS", "POSTO")
    rotulo(d, 2, ACHA(jp, b"\x20\xc4TELESCOPE"), "TELESCOPE_MODE", "MODO BINÓCULO")
    rotulo(d, 6, ACHA(jp, b"\x50\x08TRANSCEIVER"), "TRANSCEIVER", "TRANSCEPTOR")
    disco(d, jp)
    iguala_crc(d, 0xFAFE1303)
    return bytes(d)

def ACHA(jp, s):
    o = jp.index(s); assert jp.count(s) == 1, s
    b = o >> 13
    return o - b * 0x2000 + {0: 0x4000, 1: 0x6000, 2: 0x8000, 6: 0xA000, 15: 0xA000}[b]

if __name__ == "__main__":
    r = monta(open(sys.argv[1], "rb").read())
    open(sys.argv[2], "wb").write(r)
