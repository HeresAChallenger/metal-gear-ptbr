; Gravação em disquete para Metal Gear (MSX2). Banco 19, visto em 0x6000.
; Código próprio deste projeto. O jogo usa quase toda a RAM de 0xC000 para cima, que é também a área de
; trabalho do disquete. Na partida guardamos essa área na RAM da página 2 e trocamos as duas a cada acesso.
; O disquete precisa ter o arquivo contíguo MGSAVE.DAT (16 vagas de 1 KB), criado por cria_disquete.py.
ENASLT  equ 0024h
SNSMAT  equ 0141h
KILBUF  equ 0156h
TAPOON  equ 00EAh
JIFFY   equ 0FC9Eh
HTIMI   equ 0FD9Fh
HSTKE   equ 0FEDAh
HPHYD   equ 0FFA7h
EXPTBL  equ 0FCC1h
SLTTBL  equ 0FCC5h
INICIO  equ 041F3h              ; início original do jogo
STUB    equ 05316h              ; entrada fixa no banco 0
POEBANCO equ 0530Fh             ; põe o banco A em 0x6000 e retorna
; área livre do jogo
LETRA   equ 05135h              ; desenha A em D,E (C = 1); o desvio em 40E6 trocaria o banco de 0x6000
TEMDISCO equ 0F100h
SLOTCART equ 0F101h
SLOTRAM  equ 0F102h
SPJOGO   equ 0F104h
; RAM da página 2
IMAGEM  equ 08000h
TAM     equ 03380h
SPDISCO equ IMAGEM+TAM
TIMIDSK equ SPDISCO+2
TIMIJOG equ TIMIDSK+5
RESULT  equ TIMIJOG+5
VARS    equ RESULT+1
RAIZ    equ VARS                ; setor da pasta principal
NRAIZ   equ VARS+2              ; setores da pasta
MIDIA   equ VARS+4
POSARQ  equ VARS+5              ; primeiro setor do arquivo
VAGA    equ VARS+7
LIVRE   equ VARS+8
SPC     equ VARS+9
SHADOW  equ IMAGEM-0C000h       ; memória do jogo durante a troca
MODO    equ 0C6A0h+SHADOW       ; 1 carregar, 2 salvar
NOME    equ 0C6A8h+SHADOW
DADOS   equ 0CA00h+SHADOW
COPIA   equ 0D800h+SHADOW
CAUDA   equ 0C166h+SHADOW
BUF     equ 0C400h              ; livre no estado do disquete
BUF2    equ 0C800h

        org 06000h
        jp OPERA
; ---------------------------------------------------------------- partida
BOOT:   in a,(0A8h)
        rrca
        rrca
        call SLOTDE             ; página 1 = cartucho
        ld b,a
        ld a,(HSTKE)
        cp 0F7h
        jr nz,PRIMEIRA
        ld hl,(HSTKE+2)
        ld de,STUB
        or a
        sbc hl,de
        jr z,SEGUNDA
PRIMEIRA:                       ; deixa a BIOS iniciar o disquete e voltar por H.STKE
        di
        ld hl,HSTKE
        ld (hl),0F7h
        inc hl
        ld (hl),b
        inc hl
        ld (hl),low STUB
        inc hl
        ld (hl),high STUB
        inc hl
        ld (hl),0C9h
        ei
        ret
SEGUNDA:
        di
        ld a,0C9h
        ld (HSTKE),a
        ld a,b
        ld (SLOTCART),a
        xor a
        ld (TEMDISCO),a
        ld a,(HPHYD)
        cp 0C9h
        jr z,VAI                ; sem disquete
        in a,(0A8h)
        rrca
        rrca
        rrca
        rrca
        ld d,1
        call SLOTDE2            ; página 2 = RAM do BASIC
        ld (SLOTRAM),a
        ld h,080h
        call ENASLT
        ld hl,SPDISCO           ; é RAM mesmo?
        ld (hl),055h
        ld a,(hl)
        cp 055h
        jr nz,VAI
        ld (hl),0AAh
        ld a,(hl)
        cp 0AAh
        jr nz,VAI
        ld a,1
        ld (TEMDISCO),a
        ld hl,0C000h
        ld de,IMAGEM
        ld bc,TAM
        ldir
        ld (SPDISCO),sp
        ld hl,HTIMI
        ld de,TIMIDSK
        ld bc,5
        ldir
VAI:    ld hl,INICIO
        push hl
        ld a,1
        jp POEBANCO
; A = slot primário nos bits 0-1; devolve o número do slot (D: 0 = página 1, 1 = página 2)
SLOTDE: ld d,0
SLOTDE2:and 3
        ld c,a
        ld b,0
        ld hl,EXPTBL
        add hl,bc
        bit 7,(hl)
        ret z
        ld a,c
        ld hl,SLTTBL
        add hl,bc
        or 080h
        ld c,a
        ld a,(hl)
        bit 0,d
        jr z,SDE3
        rrca
        rrca
SDE3:   and 0Ch
        or c
        ret
; ---------------------------------------------------------------- pedido do jogo
; Pilha: [volta ao banco 0] [volta ao banco 15]. Trocamos a segunda pelo destino certo.
OPERA:  ld a,(0C6A1h)
        cp 2
        jr nz,DENOVO
        ld a,(TEMDISCO)
        or a
        jr nz,COMDISCO
        ld a,(0C6A0h)
        dec a
        jr z,FITACARR
        ld a,1
        jp TAPOON               ; sem disquete: fita, como no original
DENOVO: ld a,5                  ; "outra?" = sim: espera soltar a tecla S e volta a pedir o nome
        call SNSMAT
        rrca
        jr nc,DENOVO
        ld a,(JIFFY)
        add a,6
        ld b,a
DN1:    ld a,(JIFFY)
        cp b
        jr nz,DN1
        call KILBUF
        ld hl,MLIMPA
        call IMPRIME
        ld hl,MLIMPAERRO
        call IMPRIME
        ld hl,0C6A8h            ; apaga o nome anterior, na memória e na tela
        ld b,6
DN2:    ld (hl),0
        inc hl
        djnz DN2
        ld de,03050h
        ld bc,0601h
DN3:    xor a
        call LETRA
        ld a,d
        add a,8
        ld d,a
        djnz DN3
        ld a,1
        ld (0C6A1h),a
        ret
FITACARR:
        pop hl
        ld hl,PROCURA
        push hl
        ld a,1
        jp POEBANCO
COMDISCO:
        ld hl,MLIMPA
        call IMPRIME
        ld hl,MESPERE
        call IMPRIME
        di
        ld a,(SLOTRAM)
        ld h,080h
        call ENASLT
        di
        ld (SPJOGO),sp
        call TROCAQ
        ; aqui a pilha já é a do disquete
        ld hl,HTIMI
        ld de,TIMIJOG
        ld bc,5
        ldir
        ld hl,TIMIDSK
        ld de,HTIMI
        ld bc,5
        ldir
        ei
        call TRABALHA
        di
        ld (RESULT),a
        ld hl,TIMIJOG
        ld de,HTIMI
        ld bc,5
        ldir
        call TROCAV
        ld a,(RESULT)
        push af
        ld a,(SLOTCART)
        ld h,080h
        call ENASLT
        ; A troca segurou as interrupções por vários quadros. A que ficou pendente chegaria no meio do quadro e a
        ; seguinte entraria dentro da rotina de som, que não é reentrante: descarta a pendente (lê S#0 do VDP).
        xor a
        out (099h),a
        ld a,08Fh
        out (099h),a
        in a,(099h)
        pop af
        ei
        push af
        ld hl,MLIMPA
        call IMPRIME
        pop af
        or a
        jr z,DEUCERTO
        cp 5
        jr z,SEMDISCO
        ld b,a
        ld a,(0C6A0h)
        dec a
        ld de,ERROSALV
        jr nz,E1
        ld de,ERROCARR
E1:     ld a,b
        dec a
        ld hl,MERRO1
        jr z,E2
        dec a
        ld hl,MERRO2
        jr z,E2
        dec a
        ld hl,MERRO4
        jr nz,E2
        ld a,(0C6A0h)
        dec a
        ld hl,MERRO3C
        jr z,E2
        ld hl,MERRO3S
E2:     push de
        call IMPRIME
        pop de
        jr DESVIA
SEMDISCO:
        ld hl,MFITA
        call IMPRIME
        ld a,(0C6A0h)
        dec a
        jp z,FITACARR
        ld a,1
        jp TAPOON
DEUCERTO:
        ld a,(0C6A0h)
        dec a
        ld de,CARREGOU
        jr z,DESVIA
        ld hl,MSALVO
        call IMPRIME
        ei
        ld hl,JIFFY
        ld b,100
D1:     ld a,(hl)
D2:     cp (hl)
        jr z,D2
        djnz D1
        ld de,SAIDA
DESVIA: pop hl                  ; volta ao banco 0
        pop bc                  ; descarta a volta ao banco 15
        push de
        jp (hl)
; troca C000-F37F com a página 2, sem usar a pilha
TROCAQ: pop ix
        ld hl,0C000h
        ld de,IMAGEM
        ld bc,TAM
T1:     ld a,(de)
        ex af,af'
        ld a,(hl)
        ld (de),a
        ex af,af'
        ld (hl),a
        inc hl
        inc de
        dec bc
        ld a,b
        or c
        jr nz,T1
        ld sp,(SPDISCO)
        jp (ix)
TROCAV: pop ix
        ld hl,0C000h
        ld de,IMAGEM
        ld bc,TAM
T2:     ld a,(de)
        ex af,af'
        ld a,(hl)
        ld (de),a
        ex af,af'
        ld (hl),a
        inc hl
        inc de
        dec bc
        ld a,b
        or c
        jr nz,T2
        ld sp,(SPJOGO)
        jp (ix)
; ---------------------------------------------------------------- disquete
; devolve A: 0 certo, 1 erro de leitura, 2 falta MGSAVE.DAT, 3 cheio ou nome não achado, 4 erro ao gravar,
; 5 sem disquete no drive (o primeiro setor não pôde ser lido)
LESET:   or a
        jr FIS
GRAVA:  scf
FIS:    ld a,(MIDIA)
        ld c,a
        ld a,0
        push ix
        push iy
        call HPHYD
        pop iy
        pop ix
        ei
        ret
TRABALHA:
        ld a,0F9h
        ld (MIDIA),a
        call LEBOOT
        jr nc,W0
        call LEBOOT             ; a troca de disquete pode falhar uma vez
W0:     ld a,5                  ; sem disquete no drive: a gravação volta para a fita
        ret c
        ld hl,(BUF+11)
        ld de,512
        or a
        sbc hl,de
        ld a,1
        ret nz
        ld a,(BUF+21)
        ld (MIDIA),a
        ld a,(BUF+13)
        ld (SPC),a
        ld hl,(BUF+14)
        ld de,(BUF+22)
        ld a,(BUF+16)
        or a
        jp z,FALTA
        ld b,a
W1:     add hl,de
        djnz W1
        ld (RAIZ),hl
        ld hl,(BUF+17)
        ld b,4
W2:     srl h
        rr l
        djnz W2
        ld (NRAIZ),hl
        ld a,h
        or a
        jp nz,FALTA
        ld a,l
        or a
        jp z,FALTA
        ld b,a
        ld de,(RAIZ)
W3:     push bc
        push de
        ld hl,BUF
        ld b,1
        call LESET
        pop de
        pop bc
        ld a,1
        ret c
        ld hl,BUF
        ld c,16
W4:     push hl
        push de
        push bc
        ld de,ARQUIVO
        ld b,11
W5:     ld a,(de)
        cp (hl)
        jr nz,W6
        inc hl
        inc de
        djnz W5
W6:     pop bc
        pop de
        pop hl
        jr z,ACHOU
        push de
        ld de,32
        add hl,de
        pop de
        dec c
        jr nz,W4
        inc de
        djnz W3
FALTA:  ld a,2
        ret
ACHOU:  ld de,26
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        dec de
        dec de                  ; cluster - 2
        ld a,(SPC)
        ld b,a
        ld hl,(RAIZ)
        push de
        ld de,(NRAIZ)
        add hl,de
        pop de
W7:     add hl,de
        djnz W7
        ld (POSARQ),hl
; percorre as vagas
        ld a,0FFh
        ld (LIVRE),a
        xor a
V1:     ld (VAGA),a
        call SETOR
        ld hl,BUF
        ld b,1
        call LESET
        ld a,1
        ret c
        ld hl,BUF               ; a marca protege outros arquivos se MGSAVE.DAT estiver em pedaços
        ld de,MARCA
        ld b,4
V2:     ld a,(de)
        cp (hl)
        jr nz,FALTA
        inc hl
        inc de
        djnz V2
        ld a,(VAGA)
        cp (hl)
        jr nz,FALTA
        inc hl
        ld a,(hl)
        inc hl
        or a
        jr nz,V3
        ld a,(LIVRE)
        inc a
        jr nz,V5
        ld a,(VAGA)
        ld (LIVRE),a
        jr V5
V3:     ld de,NOME
        ld b,6
V4:     ld a,(de)
        cp (hl)
        jr nz,V5
        inc hl
        inc de
        djnz V4
        ld a,(MODO)
        dec a
        jr z,CARREGA
        ld a,(VAGA)
        ld (LIVRE),a
        jr SALVA
V5:     ld a,(VAGA)
        inc a
        cp 16
        jr nz,V1
        ld a,(MODO)
        dec a
        jr z,CHEIO
        ld a,(LIVRE)
        inc a
        jr nz,SALVA
CHEIO:  ld a,3
        ret
CARREGA:call SETOR0
        ld hl,BUF
        ld b,2
        call LESET
        ld a,1
        ret c
        ld hl,BUF
        call SOMA
        ld hl,(BUF+1022)
        or a
        sbc hl,de
        ld a,1
        ret nz
        ld hl,BUF+16
        ld de,COPIA
        ld bc,0300h
        ldir
        ld a,(hl)
        ld (CAUDA),a
        xor a
        ret
SALVA:  ld hl,BUF
        ld de,BUF+1
        ld bc,1023
        ld (hl),0
        ldir
        ld hl,MARCA
        ld de,BUF
        ld bc,4
        ldir
        ld a,(LIVRE)
        ld (VAGA),a
        ld (de),a
        inc de
        ld a,1
        ld (de),a
        inc de
        ld hl,NOME
        ld bc,6
        ldir
        ld hl,DADOS
        ld de,BUF+16
        ld bc,0300h
        ldir
        ld a,(CAUDA)
        ld (de),a
        ld hl,BUF
        call SOMA
        ld (BUF+1022),de
        call SETOR0
        ld hl,BUF
        ld b,2
        call GRAVA
        ld a,4
        ret c
        call SETOR0             ; lê de volta e compara
        ld hl,BUF2
        ld b,2
        call LESET
        ld a,4
        ret c
        ld hl,BUF
        ld de,BUF2
        ld bc,1024
S1:     ld a,(de)
        cp (hl)
        jr nz,S2
        inc de
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,S1
        ret
S2:     ld a,4
        ret
SETOR0: ld a,(VAGA)
SETOR:  add a,a
        ld e,a
        ld d,0
        ld hl,(POSARQ)
        add hl,de
        ex de,hl
        ret
LEBOOT: ld de,0
        ld hl,BUF
        ld b,1
        jp LESET
SOMA:   ld bc,1022              ; soma de 16 bits em DE
        ld de,0
S3:     ld a,(hl)
        add a,e
        ld e,a
        jr nc,S4
        inc d
S4:     inc hl
        dec bc
        ld a,b
        or c
        jr nz,S3
        ret
ARQUIVO:db "MGSAVE  DAT"
MARCA:  db "MGSV"
        include "disco_textos.inc"
MLIMPAERRO: db 028h,060h,0,0,0,0,0,0,0,0,0,0,0,0FFh   ; apaga "NÃO ABRIU" / "NÃO SALVOU"
