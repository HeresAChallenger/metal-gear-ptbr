# Metal Gear (MSX2): tradução não oficial para português do Brasil

Tradução de fãs do primeiro **Metal Gear** (Konami, 1987, MSX2), feita a partir da versão japonesa, com acentos, cedilha e letras minúsculas. Esta versão também **salva o jogo em disquete**.

> **Status: beta 3.** O jogo está traduzido do começo ao fim, mas ainda não foi jogado inteiro em português, e o save em disquete ainda não foi testado num MSX real nem no MiSTer. Se você jogar, [relate o que encontrar](../../issues/new/choose).

## Save em disquete ou em fita

O jogo original só salva em fita cassete. Nesta versão:

| Situação | Onde o jogo salva e carrega |
|---|---|
| Disquete de save no drive | **No disquete** |
| Drive sem disquete | **Na fita cassete**, como no original. A tela avisa: `SEM DISQUETE: FITA` |
| MSX sem drive | **Na fita cassete**, como no original |

Para usar o disquete:

1. Baixe [`patch/MG1-save.dsk`](patch/MG1-save.dsk), um disquete vazio já preparado, e guarde uma cópia.
2. Coloque-o no drive 1 (A:) antes de abrir o jogo.
3. No jogo, **F1** pausa. Na pausa, **F5** salva e **F4** carrega.
4. Digite um nome de até 6 letras ou números e tecle RETURN.

Cabem 16 jogos no disquete. Salvar com um nome que já existe regrava aquele jogo.

- Use esse disquete ou uma cópia dele. Outro disquete, mesmo formatado, dá a mensagem `FALTA MGSAVE.DAT`.
- O disquete não pode estar protegido contra gravação.
- Sem disquete e sem um gravador ligado, o jogo pode parecer que salvou, porque o MSX não percebe se a fita está gravando. Se aparecer `SEM DISQUETE: FITA` e você não usa fita, confira o drive.

## O que você precisa

Um arquivo da ROM japonesa original (RC-750), feito a partir do seu próprio cartucho. **Este repositório não contém o jogo**, e pedidos de ROM serão fechados.

| | Tamanho | SHA-256 |
|---|---|---|
| ROM japonesa original | 131.072 bytes | `e47df9bdad35adcba4e45675f632ae30b0bdde578b48c819a1e35d6c29f0a090` |
| ROM em português (beta 3) | 262.144 bytes | `c77bbd5cb681ba8824f2dfaa48e7b54dcc530b56b6d9f8048bcd33c5e35254b0` |

O patch não serve para ROMs já traduzidas para outra língua.

## Como aplicar

1. Baixe [`patch/MG1-ptbr-beta3.bps`](patch/MG1-ptbr-beta3.bps).
2. Abra o [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) no navegador ou o Floating IPS (Flips) no computador. O Lunar IPS não abre arquivos BPS.
3. Escolha a ROM japonesa original e o patch, e salve o resultado com outro nome.

Se o programa avisar que a ROM não confere, compare o SHA-256 dela com o da tabela.

## Como jogar

É preciso um MSX2. A trava de região da ROM japonesa foi removida, então a máquina não precisa ser japonesa. O texto avança com M, N ou RETURN.

**openMSX e blueMSX:** abra a ROM nova como cartucho e escolha o mapper **Konami** (sem SCC). Para o disquete, escolha uma máquina MSX2 com drive.

**MiSTer FPGA (core MSX):** copie a ROM nova para a pasta de jogos do core e use as mesmas opções da original. Para o disquete, escolha uma máquina com drive e monte o `MG1-save.dsk` em **Mount Drive 1**. Ainda não testado.

**Cartucho flash:** ainda não testado. A ROM traduzida tem 256 KB, mais que os 128 KB da original, e o cartucho precisa aceitar esse tamanho com o mapper Konami.

O CRC32 da ROM em português é igual ao da original (`FAFE1303`). Isso é proposital, porque o MiSTer usa esse número para reconhecer o jogo. Para distinguir as duas, use o tamanho ou o SHA-256.

## O que já foi conferido

| Parte | Situação |
|---|---|
| Todas as falas (271 páginas de texto) | Abertas uma a uma no emulador e comparadas letra por letra |
| Título, armas, equipamento, pausa, rádio e final | Vistos no emulador, indo direto para eles |
| Salvar, regravar e carregar em disquete | Testados no emulador com um **drive simulado** |
| Volta para a fita, sem drive ou sem disquete | O jogo chama a rotina de fita original; não foi feita uma gravação completa em fita |
| **MSX real, MiSTer e cartucho flash** | **Ainda não testados** |

Continuam em inglês, como no original japonês, RECV e SEND no rádio e GAME OVER.

## Encontrou um erro?

[Abra um relato](../../issues/new/choose) se vir erro de português, texto cortado, travamento ou problema ao salvar. Mande uma foto da tela e diga em que parte do jogo estava. Para propor a correção você mesmo, leia o [CONTRIBUTING.md](CONTRIBUTING.md).

## Créditos e aviso legal

**Projeto e curadoria:** Rafael "Riris" Barbosa ([@HeresAChallenger](https://github.com/HeresAChallenger)).

**Coautoria:** Claude (Anthropic), que fez a maior parte do trabalho técnico e da tradução.

**Agradecimentos:** Manuel Pazos ([GuillianSeed/MetalGear](https://github.com/GuillianSeed/MetalGear)) e [antxiko/MetalGear-disassembly](https://github.com/antxiko/MetalGear-disassembly), estudos comentados do código do jogo que mostraram como os textos e o save funcionam.

Metal Gear pertence à Konami. Este é um projeto de fãs, gratuito, sem fins comerciais e sem vínculo com a Konami nem apoio dela.

As ferramentas têm [licença MIT](LICENSE). A licença não cobre o jogo, nem a tradução dos textos dele.
