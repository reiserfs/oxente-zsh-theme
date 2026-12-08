#!/bin/sh
set -eu

REPO_URL=${OXENTE_REPO:-https://github.com/reiserfs/oxente-zsh-theme.git}

usage() {
  echo "uso: $0 [--country CODIGO] [--dir DESTINO]" >&2
  exit 1
}

country=
dest=${OXENTE_DIR:-$HOME/.oxente}
while [ $# -gt 0 ]; do
  case $1 in
    --country) [ $# -ge 2 ] || usage; country=$2; shift 2 ;;
    --dir) [ $# -ge 2 ] || usage; dest=$2; shift 2 ;;
    *) usage ;;
  esac
done
case $country in
  *[!A-Za-z]*) echo "código de país inválido: $country" >&2; exit 1 ;;
esac

command -v zsh >/dev/null 2>&1 || echo "aviso: zsh não está instalado nesta máquina" >&2

here=$(cd "$(dirname "$0")" && pwd)
if [ -f "$here/oxente.zsh-theme" ]; then
  src=$here
elif [ -d "$dest/.git" ]; then
  git -C "$dest" pull --ff-only
  src=$dest
else
  [ -n "$REPO_URL" ] || { echo "defina OXENTE_REPO com o URL do repositório" >&2; exit 1; }
  git clone --depth 1 "$REPO_URL" "$dest"
  src=$dest
fi

zshrc=${ZDOTDIR:-$HOME}/.zshrc
touch "$zshrc"
if [ -s "$zshrc" ]; then
  cp "$zshrc" "$zshrc.oxente-bak.$(date +%Y%m%d%H%M%S)"
fi

tmp=$(mktemp)
trap 'rm -f "$tmp" "$tmp.2"' EXIT

omz=${ZSH:-$HOME/.oh-my-zsh}
if [ -f "$omz/oh-my-zsh.sh" ]; then
  themes=${ZSH_CUSTOM:-$omz/custom}/themes
  mkdir -p "$themes"
  ln -sfn "$src/oxente.zsh-theme" "$themes/oxente.zsh-theme"
  if grep -q '^ZSH_THEME=' "$zshrc"; then
    sed 's/^ZSH_THEME=.*/ZSH_THEME="oxente"/' "$zshrc" > "$tmp"
  else
    awk '!done && /^[[:space:]]*(source|\.)[[:space:]].*oh-my-zsh\.sh/ { print "ZSH_THEME=\"oxente\""; done = 1 } { print }' "$zshrc" > "$tmp"
  fi
  echo "oh-my-zsh: tema ligado em $themes/oxente.zsh-theme"
else
  line="source \"$src/oxente.zsh-theme\""
  cp "$zshrc" "$tmp"
  grep -qxF "$line" "$tmp" || printf '\n%s\n' "$line" >> "$tmp"
  echo "sem oh-my-zsh: tema carregado com source no $zshrc"
fi

if [ -n "$country" ]; then
  sed '/^# >>> oxente >>>$/,/^# <<< oxente <<<$/d' "$tmp" > "$tmp.2"
  printf '# >>> oxente >>>\nOXENTE_COUNTRY=%s\n# <<< oxente <<<\n' "$country" >> "$tmp.2"
  mv "$tmp.2" "$tmp"
fi

# cat e não mv: mantém permissões e um .zshrc que seja link para um repositório de dotfiles.
cat "$tmp" > "$zshrc"
echo "pronto: abra um novo zsh ou corra 'exec zsh'"
