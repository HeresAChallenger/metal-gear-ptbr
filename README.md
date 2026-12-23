# Metal Gear (MSX2): tradução não oficial para português do Brasil

Tradução de fãs do primeiro **Metal Gear** (Konami, 1987, MSX2), feita a partir da versão japonesa, com acentos, cedilha e letras minúsculas. Esta versão também **salva o jogo em disquete**.

> **Status: beta 6.** O jogo está traduzido do começo ao fim, mas ainda não foi jogado inteiro em português. O save em disquete funciona no MiSTer, mas ainda não foi testado num MSX real. Se você jogar, [relate o que encontrar](../../issues/new/choose).

## Save em disquete ou em fita

O jogo original só salva em fita cassete. Nesta versão:

| Situação | Onde o jogo salva e carrega |
|---|---|
| Disquete de save no drive | **No disquete** |
| Drive sem disquete | **Na fita cassete**, como no original. A tela avisa `SEM DISQUETE`, um código e `FITA` |
| MSX sem drive | **Na fita cassete**, como no original. A tela avisa: `SEM DRIVE: FITA` |

Para usar o disquete:

1. Baixe [`patch/MG1-save.dsk`](patch/MG1-save.dsk), um disquete vazio já preparado, e guarde uma cópia.
2. Coloque-o no drive 1 (A:) antes de abrir o jogo.
3. No jogo, **F1** pausa. Na pausa, **F5** salva e **F4** carrega.
4. A tela mostra a lista dos jogos salvos. Para carregar ou regravar um deles, escolha com as setas para cima e para baixo e tecle RETURN. Para um save novo, digite um nome de até 6 letras ou números e tecle RETURN.

Cada linha da lista traz o nome, o local de onde a partida volta e o maior cartão obtido. Como no original, a partida volta do último ponto de retorno (um elevador ou a entrada de uma área), e não do lugar exato onde você pausou.

Cabem 16 jogos no disquete. Salvar com um nome que já existe regrava aquele jogo, sem pedir confirmação.

- Use esse disquete ou uma cópia dele. Outro disquete, mesmo formatado, dá a mensagem `FALTA MGSAVE.DAT`.
- O disquete não pode estar protegido contra gravação.
- Sem disquete e sem um gravador ligado, o jogo pode parecer que salvou, porque o MSX não percebe se a fita está gravando. Se aparecer `FITA` na mensagem e você não usa fita, confira o drive.
- O MSX Turbo R não tem entrada de fita. Nele, sem disquete, não há como salvar.
- Se aparecer `DRIVE INATIVO` e cinco caracteres, a máquina tem drive, mas não o ativou. Mande esse código num relato.

## O que você precisa

Um arquivo da ROM japonesa original (RC-750), feito a partir do seu próprio cartucho. **Este repositório não contém o jogo**, e pedidos de ROM serão fechados.

| | Tamanho | SHA-256 |
|---|---|---|
| ROM japonesa original | 131.072 bytes | `e47df9bdad35adcba4e45675f632ae30b0bdde578b48c819a1e35d6c29f0a090` |
| ROM em português (beta 6) | 262.144 bytes | `929eedb516ea9e78ca95998a5d86c3fde560138d560aecaf6c74f50d6106329d` |

O patch não serve para ROMs já traduzidas para outra língua.

## Como aplicar

1. Baixe [`patch/MG1-ptbr-beta6.bps`](patch/MG1-ptbr-beta6.bps).
2. Abra o [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) no navegador ou o Floating IPS (Flips) no computador. O Lunar IPS não abre arquivos BPS.
3. Escolha a ROM japonesa original e o patch, e salve o resultado com outro nome.

Se o programa avisar que a ROM não confere, compare o SHA-256 dela com o da tabela.

## Como jogar

É preciso um MSX2. A trava de região da ROM japonesa foi removida, então a máquina não precisa ser japonesa. O texto avança com M, N ou RETURN.

**openMSX e blueMSX:** abra a ROM nova como cartucho e escolha o mapper **Konami** (sem SCC). Para o disquete, escolha uma máquina MSX2 com drive.

**MiSTer FPGA (core MSX):** copie a ROM nova para a pasta de jogos do core e use as mesmas opções da original. Para o disquete, escolha uma máquina com drive e monte o `MG1-save.dsk` em **Mount Drive 1** antes de abrir o jogo. O save foi testado com a máquina Panasonic FS-A1GT.

**Cartucho flash:** ainda não testado. A ROM traduzida tem 256 KB, mais que os 128 KB da original, e o cartucho precisa aceitar esse tamanho com o mapper Konami.

O CRC32 da ROM em português é igual ao da original (`FAFE1303`). Isso é proposital, porque o MiSTer usa esse número para reconhecer o jogo. Para distinguir as duas, use o tamanho ou o SHA-256.

## O que já foi conferido

| Parte | Situação |
|---|---|
| Todas as falas (271 páginas de texto) | Abertas uma a uma no emulador e comparadas letra por letra |
| Título, armas, equipamento, pausa, rádio e final | Vistos no emulador, indo direto para eles |
| Salvar, escolher na lista e carregar em disquete | Testados no **MiSTer** (Panasonic FS-A1GT) e no emulador, com um drive simulado |
| Volta para a fita, sem drive ou sem disquete | O jogo chama a rotina de fita original; não foi feita uma gravação completa em fita |
| **MSX real, cartucho flash e outras máquinas do MiSTer** | **Ainda não testados** |

Continuam em inglês, como no original japonês, RECV e SEND no rádio e GAME OVER.

## Encontrou um erro?

[Abra um relato](../../issues/new/choose) se vir erro de português, texto cortado, travamento ou problema ao salvar. Mande uma foto da tela e diga em que parte do jogo estava. Para propor a correção você mesmo, leia o [CONTRIBUTING.md](CONTRIBUTING.md).

## Créditos e aviso legal

**Projeto e curadoria:** Rafael "Riris" Barbosa ([@HeresAChallenger](https://github.com/HeresAChallenger)).

**Coautoria:** Claude (Anthropic), que fez a maior parte do trabalho técnico e da tradução.

**Agradecimentos:** Manuel Pazos ([GuillianSeed/MetalGear](https://github.com/GuillianSeed/MetalGear)) e [antxiko/MetalGear-disassembly](https://github.com/antxiko/MetalGear-disassembly), estudos comentados do código do jogo que mostraram como os textos e o save funcionam.

Metal Gear pertence à Konami. Este é um projeto de fãs, gratuito, sem fins comerciais e sem vínculo com a Konami nem apoio dela.

As ferramentas têm [licença MIT](LICENSE). A licença não cobre o jogo, nem a tradução dos textos dele.
