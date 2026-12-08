# oxente

Tema powerline para zsh, com bandeira do país, logotipo da distribuição e estado do git.
Funciona **com ou sem oh-my-zsh** e se adapta sozinho à consola do Linux (sem X), usando
só ASCII e 8 cores quando o terminal não aguenta mais do que isso.

```
[12:00] <o> (S) user@host  ~/projeto   main ±✚
```

## Instalação

```sh
git clone https://github.com/reiserfs/oxente-zsh-theme.git ~/.oxente
~/.oxente/install.sh --country br
exec zsh
```

O `install.sh`:

- faz backup do `~/.zshrc` (`~/.zshrc.oxente-bak.<data>`);
- **com oh-my-zsh**: cria um link em `$ZSH_CUSTOM/themes/` (sobrevive aos updates do oh-my-zsh) e define `ZSH_THEME="oxente"`;
- **sem oh-my-zsh**: acrescenta `source ~/.oxente/oxente.zsh-theme` ao `~/.zshrc`;
- com `--country XX`, grava `OXENTE_COUNTRY` num bloco `# >>> oxente >>>` do `~/.zshrc`.

Em servidores sem git nem internet, basta copiar o `oxente.zsh-theme` e pôr
`source /caminho/oxente.zsh-theme` no `~/.zshrc`.

Atualizar: `git -C ~/.oxente pull`.

## Configuração

Todas as variáveis são opcionais e podem ficar em qualquer parte do `~/.zshrc`
(o tema só as lê no primeiro prompt). Depois de alterar alguma numa sessão aberta, corra `oxente_reload`.

| Variável | Padrão | Descrição |
|---|---|---|
| `OXENTE_COUNTRY` | `br` | Bandeira: `br`, `pt`, `es`, `fr`, `it`, `de` ou uma sua. Também ajusta as cores da hora e do usuário. |
| `OXENTE_SEGMENTS` | `(status time flag os virtualenv context dir git)` | Quais segmentos aparecem e em que ordem. |
| `OXENTE_COLORS` | — | Sobrepõe cores (ver chaves abaixo). |
| `OXENTE_ASCII` | `auto` | `yes`/`no`. Em `auto`, usa ASCII na consola (`TERM=linux`) ou sem locale UTF-8. |
| `OXENTE_256` | `auto` | `yes`/`no`. Em `auto`, usa 256 cores se o terminfo do terminal as anunciar. |
| `OXENTE_SYMBOLS` / `OXENTE_SYMBOLS_ASCII` | — | Sobrepõem símbolos no modo unicode / ASCII. |
| `OXENTE_FLAGS` / `OXENTE_FLAGS_ASCII` | — | Bandeiras extra ou substitutas. |
| `OXENTE_OS` / `OXENTE_OS_ASCII` | — | Logotipos por `ID` do `/etc/os-release`. |
| `OXENTE_OS_ID` | `ID` do `/etc/os-release` | Força a distribuição mostrada. |
| `OXENTE_DEFAULT_USER` | `$DEFAULT_USER` | Com este usuário e fora de SSH, o segmento `usuario@host` fica oculto. |

### Cores

Aceitam nomes (`red`, `blue`…) ou números de 0 a 255. Num terminal de 8 cores,
os números são convertidos automaticamente para a cor básica mais próxima.

```zsh
typeset -A OXENTE_COLORS=(dir_bg 130 host 088 time 220)
```

Chaves: `status_bg err root jobs time_bg time bracket flag_end context_bg user user_root at host dir_bg dir git_clean_bg git_clean git_dirty_bg git_dirty venv_bg venv`.

### Bandeiras e logotipos

Cada bandeira é uma lista de blocos `fundo,texto,caracteres` separados por `;`.
Os caracteres não podem conter `,` nem `;`, e um `%` tem de ser escrito `%%`.

```zsh
typeset -A OXENTE_FLAGS=(
  ar 'blue,blue, ;white,011,*;blue,blue, '
  jp 'white,196, ● '
)
typeset -A OXENTE_FLAGS_ASCII=(jp 'white,196, o ')
OXENTE_COUNTRY=ar
```

Uma bandeira só de blocos de cor (espaços) serve nos dois modos e não precisa de versão ASCII.
`OXENTE_OS` funciona da mesma forma, com o `ID` da distribuição como chave (`slackware`, `ol`, `fedora`…).

### Segmentos próprios

Qualquer função `oxente_seg_<nome>` vira um segmento que pode ser posto em `OXENTE_SEGMENTS`:

```zsh
oxente_seg_load() { oxente_segment 236 white "${$(</proc/loadavg)%% *}" }
OXENTE_SEGMENTS=(status time flag os context dir git load)
```

`oxente_segment fundo texto conteúdo` desenha um segmento com separador;
`oxente_part fundo texto conteúdo` acrescenta um bloco colado ao anterior.

## Desinstalar

Remova o link `$ZSH_CUSTOM/themes/oxente.zsh-theme` ou a linha `source` do `~/.zshrc`,
o bloco `# >>> oxente >>>` e a pasta `~/.oxente`.

## Créditos

Derivado do tema [agnoster](https://github.com/agnoster/agnoster-zsh-theme), distribuído com o oh-my-zsh. Licença MIT.
