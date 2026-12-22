# Como contribuir

## Relatar um erro

Use um dos [formulários](../../issues/new/choose). Um erro por relato facilita a correção.

**Não envie ROMs, links para ROMs nem o texto japonês extraído do jogo**, em relatos ou em pull requests. Capturas de tela podem.

## Corrigir um texto

Os textos em português ficam em `ferramentas/`:

- `textos.txt`: as falas, uma por linha. `|` muda de linha e `//` abre outra página.
- `nomes.txt`: armas e itens dos menus.

Não altere o número no começo da linha, o tipo de janela entre colchetes nem marcas como `{obtido}`. A quebra de linha é automática. Basta editar o arquivo e abrir um pull request.

## Gerar a ROM, o patch e o disquete

Com Python 3, o montador `pasmo` e a sua ROM japonesa original:

```sh
cd ferramentas
python3 monta.py original.rom saida.rom
python3 bps.py original.rom saida.rom novo.bps
python3 cria_disquete.py save.dsk
```

O `monta.py` para com um erro se um texto usar letra que não existe na fonte ou não couber na janela. Os detalhes estão em [docs/notas-tecnicas.md](docs/notas-tecnicas.md).
