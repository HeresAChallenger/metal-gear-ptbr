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
VERSAO  equ 0002Dh              ; 3 = Turbo R
CHGCPU  equ 00180h
SLTTBL  equ 0FCC5h
INICIO  equ 041F3h              ; início original do jogo
STUBL   equ 05316h              ; entrada fixa no banco 0, usada por H.READ
STUB    equ 05317h              ; a mesma entrada, usada por INIT e H.STKE; IX diz qual foi
RDSLT   equ 0000Ch
CALSLT  equ 0001Ch
CALBAS  equ 00159h
BASIC   equ 07D17h              ; BASIC: continua a partida depois das extensões
HIMEM   equ 0FC4Ah
DEVICE  equ 0FD99h
HREAD   equ 0FF07h              ; BASIC pronto para receber comandos
VERDOS  equ 0F313h              ; versão do sistema de disquete, escrita pela ROM dele
HOKVLD  equ 0FB20h
; bytes livres de H.CRUN (o gancho só tem um RET): valem até o jogo começar
TENTOU  equ 0FF21h              ; A5h = o disquete já foi iniciado de novo por nós
DIAG    equ 0FF22h              ; estado na primeira falha: sinais e HIMEM
POEBANCO equ 0530Fh             ; põe o banco A em 0x6000 e retorna
; área livre do jogo
LETRA   equ 05135h              ; desenha A em D,E (C = 1); o desvio em 40E6 trocaria o banco de 0x6000
TEMDISCO equ 0F100h
SLOTCART equ 0F101h
SLOTRAM  equ 0F102h
MOTIVO   equ 0F103h             ; letra ou algarismo mostrado depois da mensagem
SPJOGO  equ 0F104h
DIAGJ   equ 0F106h              ; cópia de DIAG; sinais = FFh: não há ROM de disquete
FAZLISTA equ 0F109h             ; 1 = o acesso só lê a lista
TECLOU   equ 0F10Ah             ; tecla para a rotina de digitação do jogo
ESCOLHA  equ 0F10Bh             ; linha marcada na lista (FFh = nenhuma)
TABELA   equ 0F110h             ; 16 linhas de 9 bytes: uso, nome (6), lugar, cartão
CHGET    equ 0009Fh
CLIKFL   equ 0FCACh
CAIXA    equ 04F91h             ; enche: H,L = x,y; B,C = largura, altura; D = cor
NOMEJ    equ 0C6A8h             ; nome digitado e, em C6AEh, a posição do cursor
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
ERRO    equ VARS+10             ; último código de erro do disquete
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
BOOT:   push hl
        push de
        push bc
        in a,(0A8h)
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
        ld de,STUB
        call GANCHO
        xor a
        ld (TENTOU),a
        ld a,(DEVICE)           ; nenhuma ROM de disquete rodou ainda: apaga o que sobrou de antes do reset
        or a
        jr nz,ESPERA
        ld (VERDOS),a
ESPERA: pop bc
        pop de
        pop hl
        ei
        ret
; põe em HL um gancho que chama DE no slot B
GANCHO: ld (hl),0F7h
        inc hl
        ld (hl),b
        inc hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld (hl),0C9h
        ret
SEGUNDA:
        di
        ld a,(HPHYD)
        cp 0C9h
        jp nz,PRONTO            ; há drive ativo
        push ix
        push bc
        call ACHADISCO
        pop bc
        pop ix
        jp nc,PRONTO            ; a máquina não tem drive: fita
        ; Há ROM de disquete, mas ela ainda não ativou o drive. O jogo não pode começar agora.
        ld d,a                  ; D = slot dela
        ld a,ixl
        cp low STUBL
        jr z,NOPRONTO
        ld hl,HREAD             ; espera o próximo H.STKE; se ele não vier, H.READ chama
        push de
        ld de,STUBL
        call GANCHO
        pop de
        jr ESPERA
NOPRONTO:                       ; o BASIC já terminou a partida e o drive continua parado
        ld a,(TENTOU)
        cp 0A5h
        jp z,PRONTO             ; nem na segunda vez: fita, com o código na mensagem
        ld a,0A5h
        ld (TENTOU),a
        ld a,(VERDOS)           ; sinais: 1 = pediu H.RUNC, 2 = passou do teste de MSX2, 4 = DEVICE não é 0
        or a
        ld e,0
        jr z,N1
        set 0,e
N1:     ld a,(HOKVLD)
        rrca
        jr nc,N2
        set 1,e
N2:     ld a,(DEVICE)
        or a
        jr z,N3
        set 2,e
N3:     ld a,e
        ld (DIAG),a
        ld hl,(HIMEM)
        ld (DIAG+1),hl
        xor a                   ; o jogo toma a máquina toda: pode devolver a memória do topo e tentar de novo
        ld (DEVICE),a
        ld hl,0F380h
        ld (HIMEM),hl
        call Z80
        push de
        ld a,d
        ld hl,04002h
        call RDSLT
        pop de
        push de
        push af
        ld a,d
        ld hl,04003h
        call RDSLT
        pop bc
        ld h,a
        ld l,b
        push hl
        pop ix                  ; INIT da ROM de disquete
        pop hl
        push hl
        pop iy                  ; IYH = slot
        call CALSLT
        ld ix,BASIC             ; refaz a partida do BASIC: H.RUNC termina o disquete, e H.STKE volta para cá
        jp CALBAS
; Procura uma ROM de disquete. CY: achou, A = slot
ACHADISCO:
        ld b,0
AD1:    ld hl,EXPTBL
        ld d,0
        ld e,b
        add hl,de
        ld a,(hl)
        and 080h
        or b
        ld c,a
AD2:    push bc
        ld hl,ASSINA
AD3:    ld e,(hl)
        inc hl
        ld a,e
        or a
        jr z,AD5                ; conferiu tudo
        ld d,040h
        ld b,(hl)               ; B = valor esperado
        inc hl
        push hl
        push bc
        ld l,e
        dec l
        ld h,d
        ld a,c
        call RDSLT
        pop bc
        pop hl
        cp b
        jr z,AD3
        pop bc
        bit 7,c
        jr z,AD4
        ld a,c
        add a,4
        ld c,a
        bit 4,a
        jr z,AD2
AD4:    inc b
        ld a,b
        cp 4
        jr c,AD1
        or a
        ret
AD5:    pop bc
        ld a,c
        scf
        ret
ASSINA: db 1,041h,2,042h,011h,0C3h,014h,0C3h,017h,0C3h,01Ah,0C3h,0      ; (endereço baixo + 1, valor)
; No Turbo R, passa para o Z80. Preserva BC e DE.
Z80:    ld a,(VERSAO)
        cp 3
        ret c
        ld a,080h
        call CHGCPU
        di
        ret
PRONTO: ld a,0C9h
        ld (HSTKE),a
        ld hl,(HREAD+2)
        ld de,STUBL
        or a
        sbc hl,de
        jr nz,P1
        ld (HREAD),a
P1:     push bc                 ; guardado longe da área que o disquete usa
        ld b,0FFh
        ld a,(HPHYD)
        cp 0C9h
        jr nz,P2
        ld a,(TENTOU)
        cp 0A5h
        jr nz,P2
        ld a,(DIAG)
        ld b,a
P2:     ld a,b
        ld (DIAG),a
        pop bc
        ; No Turbo R, a ROM de disquete já passou para o R800. O jogo original roda no Z80: volta para ele.
        call Z80
        ld c,0                  ; C: 0 = sem drive, 1 = com drive, 2 = sem RAM na página 2
        ld a,(HPHYD)
        cp 0C9h
        jr z,ANOTA              ; sem drive
        push bc
        in a,(0A8h)
        rrca
        rrca
        rrca
        rrca
        ld d,1
        call SLOTDE2            ; página 2 = RAM do BASIC
        push af
        ld h,080h
        call ENASLT
        di
        pop af
        pop bc
        ld e,a                  ; E = slot da RAM
        ld c,2
        ld hl,SPDISCO           ; é RAM mesmo?
        ld (hl),055h
        ld a,(hl)
        cp 055h
        jr nz,ANOTA
        ld (hl),0AAh
        ld a,(hl)
        cp 0AAh
        jr nz,ANOTA
        ld c,1
        ld (SPDISCO),sp
        push bc
        push de
        ld hl,0C000h            ; copia antes de anotar: F100-F105 também é do disquete neste momento
        ld de,IMAGEM
        ld bc,TAM
        ldir
        ld hl,HTIMI
        ld de,TIMIDSK
        ld bc,5
        ldir
        pop de
        pop bc
ANOTA:  ld a,b
        ld (SLOTCART),a
        ld a,e
        ld (SLOTRAM),a
        ld a,c
        ld (TEMDISCO),a
        ld a,(DIAG)
        ld (DIAGJ),a
        ld hl,(DIAG+1)
        ld (DIAGJ+1),hl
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
        or a
        jp z,LISTA
        dec a
        jp z,TECLA
        dec a
        jr nz,DENOVO
        ld (FAZLISTA),a
        ld a,(TEMDISCO)
        dec a
        jp z,COMDISCO
        ld hl,MSEMDRIVE
        inc a
        jr z,FITA
        ld hl,MSEMRAM
FITA:   push hl
        ld hl,MLIMPA
        call IMPRIME
        pop hl
        ld a,(TEMDISCO)
        or a
        jr nz,FT1
        ld a,(DIAGJ)
        inc a
        jr z,FT1
        ld hl,MINATIVO          ; há drive, mas a máquina não o ativou
        call IMPRIME
        ld d,080h
        ld a,(DIAGJ)
        call NIBBLE
        ld a,(DIAGJ+2)
        call BYTE
        ld a,(DIAGJ+1)
        call BYTE
        jr FT2
FT1:    call IMPRIME
FT2:    ld a,(0C6A0h)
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
        xor a                   ; recomeça a tela, com a lista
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
        call ACESSO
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
        push bc
        call IMPRIME
        pop bc
        ld a,b
        ld d,0A0h
        dec a                   ; erro de leitura
        call z,DIGITO
        ld a,b
        ld d,090h
        cp 4                    ; erro ao gravar
        call z,DIGITO
        pop de
        jr DESVIA
SEMDISCO:
        ld hl,MFITA
        call IMPRIME
        ld d,078h
        call DIGITO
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
; ---------------------------------------------------------------- lista
; passo 0: limpa o nome digitado, lê as 16 vagas e desenha a lista
LISTA:  ld hl,NOMEJ+6
        ld b,14
LI1:    ld (hl),0
        inc hl
        djnz LI1
        ld hl,TABELA
        ld b,16*9
LI2:    ld (hl),0
        inc hl
        djnz LI2
        ld a,0FFh
        ld (ESCOLHA),a
        ld a,(TEMDISCO)
        dec a
        ret nz                  ; sem drive: só o nome, para a fita
        ld hl,MLENDO
        call IMPRIME
        ld a,1
        ld (FAZLISTA),a
        call ACESSO
        ld c,a
        push bc
        call LIMPA
        pop bc
        ld a,c
        cp 5
        ret z                   ; sem disquete no drive: fita
        or a
        jr z,LI3
        cp 2
        ld hl,MLERRO
        jr nz,LI2B
        ld hl,MLFALTA
LI2B:   jp IMPRIME
LI3:    ld hl,TABELA
        ld b,16
        xor a
LI4:    or (hl)
        ld de,9
        add hl,de
        djnz LI4
        ld hl,MVAZIO
        jr z,LI2B
        ld hl,MCABECA
        call IMPRIME
        ld hl,MSETAS
        call IMPRIME
        ld ix,TABELA
        ld e,030h
        ld b,16
LI5:    push bc
        ld a,(ix+0)
        or a
        call nz,LINHA
        ld bc,9
        add ix,bc
        ld a,e
        add a,8
        ld e,a
        pop bc
        djnz LI5
        ret
LINHA:  push ix
        pop hl
        inc hl
        ld d,018h
        ld b,6
        call LETRAS
        ld a,(ix+7)
        ld hl,NOMELUG
        ld c,a
        ld b,0
        add hl,bc
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld d,050h
LN1:    ld a,(hl)
        inc hl
        cp 0FFh
        jr z,LN2
        call UMA
        jr LN1
LN2:    ld a,(ix+8)
        or a
        ret z
        add a,030h
        ld d,0E0h
UMA:    ld c,1
        call LETRA
        ld a,d
        add a,8
        ld d,a
        ret
LETRAS: ld a,(hl)
        inc hl
        call UMA
        djnz LETRAS
        ret
; apaga tudo abaixo do nome
LIMPA:  ld hl,00828h
        ld bc,0F090h
        ld d,0
        xor a
        jp CAIXA
; passo 1: uma tecla. Setas escolhem na lista; as outras seguem para a rotina do jogo
TECLA:  xor a
        ld (CLIKFL),a
        call CHGET
        cp 01Eh
        ld c,0FFh
        jr z,SETA
        cp 01Fh
        ld c,1
        jr z,SETA
        ld (TECLOU),a
        cp 00Dh
        jr nz,TC1
        ld a,(NOMEJ)
        or a
        jr nz,LIMPA             ; confirmou: abre espaço para as mensagens
        jr NADA                 ; sem nome não grava nem carrega
TC1:    cp 01Bh
        ret z
        ld d,0                  ; digitou: tira a marca da lista
        call MARCAR
        ld a,0FFh
        ld (ESCOLHA),a
        ret
SETA:   ld a,(ESCOLHA)
        ld b,16
        cp 16
        jr c,ST1
        bit 7,c                 ; nada marcado: começa na primeira ou na última
        ld a,0FFh
        jr z,ST1
        ld a,16
ST1:    add a,c
        and 15
        push af
        call LINHAIX
        ld a,(ix+0)
        or a
        jr nz,ST2
        pop af
        djnz ST1
NADA:   ld a,1                  ; código que o jogo ignora
        ld (TECLOU),a
        ret
ST2:    ld d,0
        call MARCAR
        pop af
        ld (ESCOLHA),a
        ld d,MARCADOR
        call MARCAR
        ld a,(ESCOLHA)
        call LINHAIX
        push ix
        pop hl
        inc hl
        ld de,NOMEJ
        ld bc,6
        ldir
        ld hl,NOMEJ
        ld b,5
        ld c,0
ST3:    ld a,(hl)               ; cursor depois da última letra (no máximo 5)
        or a
        jr z,ST4
        inc hl
        inc c
        djnz ST3
ST4:    ld a,c
        ld (NOMEJ+6),a
        ld hl,NOMEJ
        ld de,09818h
        ld b,6
        call LETRAS
        jr NADA
; D = desenho na coluna da marca da linha escolhida (0 apaga)
MARCAR: ld a,(ESCOLHA)
        cp 16
        ret nc
        add a,a
        add a,a
        add a,a
        add a,030h
        ld e,a
        ld a,d
        ld d,010h
        jp UMA
LINHAIX:push bc
        ld c,a
        add a,a
        add a,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld ix,TABELA
        add ix,bc
        pop bc
        ret
; acesso ao disquete com a memória trocada; A = resultado de TRABALHA
ACESSO:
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
        ld a,(ERRO)
        ld (MOTIVO),a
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
        ret
; desenha MOTIVO em D,A0h (0 a 12 em hexadecimal, ou uma letra)
DIGITO: push bc
        ld e,0A0h
        ld c,1
        ld a,(MOTIVO)
        cp 10
        jr c,DG1
        cp 16
        jr nc,DG2
        add a,7
DG1:    add a,030h
DG2:    call LETRA
        pop bc
        ret
BYTE:   push af
        rrca
        rrca
        rrca
        rrca
        call NIBBLE
        pop af
NIBBLE: and 0Fh
        ld (MOTIVO),a
        call DIGITO
        ld a,d
        add a,8
        ld d,a
        ret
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
        ret nc
        ld (ERRO),a
        ret
TRABALHA:
        ld a,0F9h
        ld (MIDIA),a
        ld b,4                  ; a troca de disquete ou o motor parado podem falhar nas primeiras vezes
LB1:    push bc
        call LEBOOT
        pop bc
        jr nc,W0
        ld a,(JIFFY)
        add a,20
        ld c,a
LB2:    ld a,(JIFFY)
        cp c
        jr nz,LB2
        djnz LB1
        scf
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
        jp nz,V3
        ld a,(LIVRE)
        inc a
        jr nz,V5
        ld a,(VAGA)
        ld (LIVRE),a
        jr V5
V3:     ld a,(FAZLISTA+SHADOW)
        or a
        jp nz,ANOTALINHA
        ld de,NOME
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
        jp nz,V1
        ld a,(FAZLISTA+SHADOW)
        or a
        ld a,0
        ret nz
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
        ld a,056h               ; V: gravou, mas a leitura de volta falhou ou veio diferente
        ld (ERRO),a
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
; copia para TABELA o nome (HL), o lugar e o cartão desta vaga
ANOTALINHA:
        push hl
        ld a,(VAGA)
        ld c,a
        add a,a
        add a,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,TABELA+SHADOW
        add hl,bc
        ex de,hl
        pop hl
        ld a,1
        ld (de),a
        inc de
        ld bc,6
        ldir
        ld hl,(BUF+16)          ; sala
        ld a,(BUF+16+6)         ; sala anterior
        ld h,a
        push de
        ld de,LUGARES
        ld b,31
AL1:    ld a,(de)
        inc de
        cp l
        ld a,(de)
        inc de
        jr nz,AL2
        cp h
        jr z,AL3
AL2:    inc de
        djnz AL1
        xor a
        jr AL4
AL3:    ld a,(de)
AL4:    pop de
        ld (de),a
        inc de
        push de
        ld hl,BUF+16+0168h      ; itens carregados, 4 bytes cada; 14 a 21 = cartões 1 a 8
        ld de,4
        ld bc,01900h
AL5:    ld a,(hl)
        sub 13
        jr c,AL6
        cp 9
        jr nc,AL6
        cp c
        jr c,AL6
        ld c,a
AL6:    add hl,de
        djnz AL5
        pop de
        ld a,c
        ld (de),a
        jp V5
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
