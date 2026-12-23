# Metal Gear (MSX2, 1987) em português: notas técnicas

Pesquisa de 2026-12-22 em fontes públicas.

Fontes:
- https://github.com/GuillianSeed/MetalGear (Manuel Pazos; monta as versões japonesa e inglesa; sem licença declarada: só consulta)
- https://github.com/antxiko/MetalGear-disassembly (análise e ferramentas MIT; docs/THE-TEXTS.md)
- https://github.com/MiSTer-devel/MSX_MiSTer (mapper e base de CRC)
- softwaredb.xml do openMSX (somas SHA-1)

## ROM
- RC-750, 128 KB, 16 bancos de 8 KB, mapper Konami sem SCC.
- Japonesa: CRC32 FAFE1303, SHA-1 a52021f1b257c7c35d626d5d642134091c45e4f4
- Inglesa oficial: CRC32 E85C5731, SHA-1 b656bd19df58fc1ba4628342b87beeec5948e0b3
- A japonesa tem trava de região (p00:5322, chamada em p00:4226 e p01:66FA): reinicia em MSX com BIOS não japonesa. Trocar por `ret` remove a trava.

## Textos
- 159 ponteiros em p12:A37D. 155 com texto na japonesa; a inglesa oficial esvazia mais 69. Base da tradução: a japonesa.
- Primeiro byte: tipo de janela (nibble baixo) e ícone de continuar (nibble alto). 0xFE nova linha, 0xFD nova página, 0xFF fim, >= 0xA1 trecho do dicionário (p12:BBCA na japonesa).
- Textos, ponteiros e dicionário japoneses: 7.225 bytes, contados no código-fonte. Banco 12 quase cheio.
- Referência: a retradução inglesa Remix 1.995 tem 12.210 bytes sem compressão e 6.693 comprimida (readme do autor).
- Nomes de armas p06:B865 e de itens p06:B8FD (japonesa). Chamadas de rádio por sala: banco 15.
- 0xD9 (trecho "obteve") liga 0xCF02: mensagem de item sai de uma vez. Preservar esse comportamento.
- Rótulos de menu, título e fita são em inglês também na japonesa.

## Janelas (medidas na versão inglesa; conferir na japonesa)
Letras de 8 pontos, linhas de 12 pontos.
tipo 0: 7 letras. tipo 1: 19 x 3 linhas. tipo 2: 16 x 5. tipo 3 (transceptor): 23 x 5. tipo 4: 17 x 2.

## Fonte
- 8x8, 108 caracteres em p09:B0B2; caractere c = ficha c+0x10 da página 1 da VRAM.
- Só maiúsculas. Códigos 0x60-0x96 são katakana (55) e 0x97/0x98 os sinais de sonoridade (avançam só 4 pontos).
- Português: 26 minúsculas + 12 minúsculas acentuadas + maiúsculas acentuadas (cerca de 9) = 47. Cabe nos 55 do katakana.

## MiSTer
- vampier.db contém o CRC32 da japonesa e o da inglesa. Repetir a técnica `iguala_crc()` do MG2.
- O mapper Konami do core usa o tamanho real da ROM e aceita até 32 bancos (256 KB). Lido no código, não testado no aparelho.

## Beta 1
- `monta.py ROM_JP SAIDA.rom`, com `textos.txt`, `nomes.txt` e `fonte.py`. ROM de 256 KB; textos sem compressão nos bancos 16-18 (vistos em 0x6000-0xBFFF), 13 KB de 24 KB.
- A trava de região (p00:5322) virou `ret` e guarda a rotina que põe os bancos 16-18. GetText e DecodeText apontam para ela.
- 0xD9 continua ligando o modo "obtido"; as outras entradas do dicionário ficam vazias.
- Maiúsculas e algarismos subiram uma linha para caberem as descidas de g, p e ç. 0x97 e 0x98 são "t" e "r" de meia largura, para os menus.
- Banco 6: entre os nomes de armas e itens há tabelas de posição dos desenhos. Não gravar nomes por cima.
- Conferência: um script abre os 155 textos no openMSX e compara a VRAM com o esperado: 271 páginas de 271 iguais.
- A ordem das bombas (texto 7D) usa D = direita e E = esquerda.

## Beta 2: gravação em disquete (2026-12-22)
- `disco.asm` (banco 19). O INIT do cartucho instala H.STKE e volta à BIOS, para a ROM de disquete iniciar; o jogo começa em H.STKE.
- A cada acesso, C000-F37F é trocado com a RAM da página 2, onde fica a área de trabalho do disquete. Setores por H.PHYD (FFA7).
- MGSAVE.DAT contíguo: 16 vagas de 1 KB, com marca "MGSV", número, uso, nome, dados (CA00, 300h bytes, e C166) e soma. A gravação é relida e comparada.
- Depois da troca é preciso ler S#0 do VDP antes do `ei`: a interrupção atrasada fazia a rotina de som entrar nela mesma e o jogo reiniciava.
- Chamar 40DC/40AF/40E6 a partir do banco 19 troca o banco de 0x6000: usar 5110 e 5135 direto.
- Testado no openMSX com C-BIOS e H.PHYD simulado: gravar, regravar, várias vagas, carregar, nome inexistente, disquete cheio, sem MGSAVE.DAT, protegido, nova tentativa e volta à fita sem disquete.
- Não testado: ROM de disquete real, controlador real, MiSTer.
- A primeira letra dobrada que aparece às vezes no openMSX vem da repetição de teclas da C-BIOS: depende do quadro em que a tecla entra.
- A ROM japonesa original só abre em máquina japonesa (C-BIOS_MSX2_JP).
- Textos e telas repetidos na beta 2: 271 páginas de 271 iguais.

## Beta 3: volta para a fita
- Se o setor 0 não pode ser lido duas vezes seguidas (código 5), o jogo mostra "SEM DISQUETE: FITA" e segue pela rotina de fita original.
- Testado com H.PHYD simulado devolvendo "drive sem disquete": TAPOON ao salvar e TAPION ao carregar são chamados. Sem gravador simulado.
- Repetidos na beta 3: gravar, regravar, carregar, disquete protegido e as 271 páginas de texto.

## Beta 4 (teste no FS-A1GT do MiSTer)
- Relato na beta 3: "NÃO SALVOU" no Panasonic FS-A1GT. O Turbo R não tem fita: TAPOON sempre devolve erro.
- A ROM de disquete do Turbo R passa para o R800 antes de H.STKE. A beta 4 volta ao Z80 (CHGCPU 80h), como no jogo original.
- F100-F105 pertence ao disquete em H.STKE: agora só é escrito depois da cópia para a página 2.
- Leitura do setor 0 tentada 4 vezes. A última linha mostra o motivo: SEM DRIVE, SEM RAM, SEM DISQUETE n, ERRO NO DISQUETE n, ERRO AO GRAVAR n (n = código de H.PHYD; V = verificação).
- Causa no FS-A1GT ainda não confirmada. Sem ROM de Turbo R aqui, só foi simulado: a chamada CHGCPU com versão 3.

## Beta 5: drive ainda inativo em H.STKE
- No FS-A1GT, a beta 4 mostrou SEM DRIVE: H.PHYD ainda valia C9 em H.STKE. A causa exata não está confirmada.
- Agora, com H.PHYD = C9, procura uma ROM de disquete em todos os slots (AB em 4000h e C3 em 4010h, 4013h, 4016h e 4019h).
  Sem ROM, começa logo, com fita. Com ROM, devolve o controle à BIOS e espera o próximo H.STKE.
- H.READ (BASIC pronto) é a garantia de que o jogo começa. Se o drive continua parado, HIMEM volta a F380h, DEVICE a 0,
  chama o INIT da ROM de disquete e refaz a partida em 7D17h, uma única vez.
- Se nem assim: DRIVE INATIVO nHHHH. HHHH = HIMEM antes da segunda tentativa; n soma 1 (F313h não é 0: a ROM de disquete
  pediu H.RUNC), 2 (HOKVLD ligado: passou do teste de MSX2) e 4 (DEVICE não é 0).
- Testado só com ROM de disquete simulada: espera, segunda tentativa que dá certo, segunda que falha e máquina sem drive.

## Beta 6: lista de saves
- Gravação da beta 5 confirmada no MiSTer (FS-A1GT).
- C6A1h = 0 (LISTA) lê as 16 vagas para F110h-F19Fh; 1 (TECLA) recebe cada tecla, e as setas copiam o nome para C6A8h.
- Local: sala (+0) e sala anterior (+6) dos dados salvos, comparadas com os 31 pontos de retorno do jogo (banco 6, BE73h).
- Cartão: maior item de 14 a 21 em +168h (25 itens de 4 bytes). O formato do MGSAVE.DAT não mudou.
- Beta 6 confirmada no MiSTer (FS-A1GT) em 2026-12-22: salvar, lista e carregar.
