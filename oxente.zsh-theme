# oxente: tema powerline para zsh, derivado do agnoster (https://github.com/agnoster/agnoster-zsh-theme).
# Funciona com e sem oh-my-zsh. Configuração: ver README.md.

zmodload zsh/parameter zsh/terminfo 2>/dev/null
setopt prompt_subst

typeset -gA _oxente_default_colors=(
  status_bg   black
  err         red
  root        yellow
  jobs        cyan
  time_bg     black
  time        250
  bracket     white
  flag_end    white
  context_bg  white
  user        black
  user_root   yellow
  at          black
  host        052
  dir_bg      027
  dir         black
  git_clean_bg green
  git_clean   black
  git_dirty_bg yellow
  git_dirty   black
  venv_bg     blue
  venv        black
)

typeset -gA _oxente_country_colors=(
  br 'time=011 user=022'
  pt 'time=196 user=160'
  es 'time=011 user=160'
)

typeset -gA _oxente_symbols_unicode=(
  sep      $''
  branch   $''
  diverged $'⇅'
  ahead    $'↱'
  behind   $'↰'
  tag      '◈'
  detached '➦'
  staged   '✚'
  unstaged '±'
  err      '✘'
  root     '⚡'
  jobs     '⚙'
)

typeset -gA _oxente_symbols_ascii=(
  sep      ''
  branch   ''
  diverged '^v'
  ahead    '^'
  behind   'v'
  tag      'tag:'
  detached '@'
  staged   '+'
  unstaged '*'
  err      'x'
  root     '#'
  jobs     '&'
)

typeset -gA _oxente_flags_unicode=(
  br      'green,011,◀;green,blue,●;green,011,▶'
  pt      'green,011,(;red,011,);red,red, '
  es      '196,196, ;011,011,  ;196,196, '
  fr      'blue,blue, ;white,white, ;red,red, '
  it      'green,green, ;white,white, ;red,red, '
  de      'black,black, ;red,red, ;011,011, '
  default 'blue,black, *●* '
)

typeset -gA _oxente_flags_ascii=(
  br      'green,011,<;green,blue,o;green,011,>'
  default 'blue,black, *o* '
)

typeset -gA _oxente_os_unicode=(
  slackware '004,white,(Ȿ)'
  rocky     '002,white,(ꜥ)'
  fedora    '12,white,(ꝼ)'
  ol        '167,white, ⊂⊃ '
  raspbian  'black,green,˚;black,red,⁜;black,green,˚'
  alpine    'black,green,˚;black,red,⁜;black,green,˚'
  default   'blue,black, *●* '
)

typeset -gA _oxente_os_ascii=(
  slackware '004,white,(S)'
  rocky     '002,white,(R)'
  fedora    '12,white,(F)'
  ol        '167,white,(O)'
  raspbian  'black,green,.;black,red,*;black,green,.'
  alpine    'black,green,.;black,red,*;black,green,.'
  default   'blue,black, *o* '
)

oxente_reload() {
  local country=${OXENTE_COUNTRY:-${COUNTRY:-br}}
  typeset -g _OXENTE_COUNTRY=${country:l}

  local ascii=${OXENTE_ASCII:-auto}
  if [[ $ascii == auto ]]; then
    local ctype=${LC_ALL:-${LC_CTYPE:-$LANG}}
    [[ $TERM == linux || ${ctype:l} != *utf(-|)8* ]] && ascii=yes || ascii=no
  fi
  typeset -gi _OXENTE_ASCII=0
  [[ ${ascii:l} == (yes|true|1) ]] && _OXENTE_ASCII=1

  local colors=${OXENTE_256:-auto}
  typeset -gi _OXENTE_256=0
  if [[ $colors == auto ]]; then
    (( ${terminfo[colors]:-8} >= 256 )) && _OXENTE_256=1
  else
    [[ ${colors:l} == (yes|true|1) ]] && _OXENTE_256=1
  fi

  typeset -gA _OXENTE_COL=("${(@kv)_oxente_default_colors}")
  local kv
  for kv in ${=_oxente_country_colors[$_OXENTE_COUNTRY]}; do
    _OXENTE_COL[${kv%%=*}]=${kv#*=}
  done
  (( ${+OXENTE_COLORS} )) && _OXENTE_COL+=("${(@kv)OXENTE_COLORS}")

  if (( _OXENTE_ASCII )); then
    typeset -gA _OXENTE_SYM=("${(@kv)_oxente_symbols_ascii}")
    (( ${+OXENTE_SYMBOLS_ASCII} )) && _OXENTE_SYM+=("${(@kv)OXENTE_SYMBOLS_ASCII}")
  else
    typeset -gA _OXENTE_SYM=("${(@kv)_oxente_symbols_unicode}")
    (( ${+OXENTE_SYMBOLS} )) && _OXENTE_SYM+=("${(@kv)OXENTE_SYMBOLS}")
  fi

  typeset -g _OXENTE_FLAG=$(_oxente_pick _oxente_flags OXENTE_FLAGS "$_OXENTE_COUNTRY")

  local os_id=${OXENTE_OS_ID:-$( [[ -r /etc/os-release ]] && . /etc/os-release && print -r -- $ID )}
  typeset -g _OXENTE_OS=$(_oxente_pick _oxente_os OXENTE_OS "${os_id:l}")

  if (( ! ${+OXENTE_SEGMENTS} )); then
    typeset -ga OXENTE_SEGMENTS=(status time flag os virtualenv context dir git)
  fi
  typeset -gi _OXENTE_READY=1
}

# Resolve uma entrada por ordem: tabela do utilizador, tabela embutida do modo atual,
# tabela unicode (as bandeiras só de blocos de cor servem nos dois modos) e, por fim, "default".
_oxente_pick() {
  local base=$1 user=$2 wanted=$3 key t
  local -a tables
  local -A tab
  if (( _OXENTE_ASCII )); then
    tables=(${user}_ASCII ${base}_ascii $user ${base}_unicode)
  else
    tables=($user ${base}_unicode)
  fi
  for key in $wanted default; do
    for t in $tables; do
      (( ${(P)+t} )) || continue
      tab=("${(@Pkv)t}")
      if (( ${+tab[$key]} )); then
        print -r -- "$tab[$key]"
        return
      fi
    done
  done
}

_oxente_color() {
  local c=$1
  if (( _OXENTE_256 )) || [[ -z $c || $c == default ]]; then
    REPLY=$c
    return
  fi
  if [[ $c == <-> ]]; then
    local -i n=$(( 10#$c ))
    if (( n < 16 )); then
      REPLY=$(( n % 8 ))
    elif (( n >= 232 )); then
      (( n >= 244 )) && REPLY=7 || REPLY=0
    else
      local -i r=$(( (n - 16) / 36 )) g=$(( (n - 16) / 6 % 6 )) b=$(( (n - 16) % 6 ))
      local -i m=$(( r > g ? (r > b ? r : b) : (g > b ? g : b) ))
      REPLY=$(( (m && 2*r >= m) + 2*(m && 2*g >= m) + 4*(m && 2*b >= m) ))
    fi
    return
  fi
  case $c in
    gray|grey) REPLY=white ;;
    *) REPLY=$c ;;
  esac
}

_oxente_codes() {
  _oxente_color "$1"; local bg=$REPLY
  _oxente_color "$2"; local fg=$REPLY
  local kbg='%k' kfg='%f'
  [[ -n $bg ]] && kbg="%K{$bg}"
  [[ -n $fg ]] && kfg="%F{$fg}"
  reply=("$kbg" "$kfg" "$bg")
}

oxente_segment() {
  _oxente_codes "$1" "$2"
  local kbg=$reply[1] kfg=$reply[2] bg=$reply[3]
  if [[ $_OXENTE_BG != NONE && $bg != $_OXENTE_BG ]]; then
    _OXENTE_P+=" $kbg%F{$_OXENTE_BG}$_OXENTE_SYM[sep]$kfg "
  else
    _OXENTE_P+="$kbg$kfg "
  fi
  _OXENTE_BG=$bg
  _OXENTE_P+=$3
}

oxente_part() {
  _oxente_codes "$1" "$2"
  _OXENTE_P+="$reply[1]$reply[2]$3"
  _OXENTE_BG=$reply[3]
}

_oxente_parts() {
  [[ -n $1 ]] || return
  local p
  local -a f
  for p in "${(@s:;:)1}"; do
    f=("${(@s:,:)p}")
    oxente_part "$f[1]" "$f[2]" "$f[3]"
  done
  oxente_part $_OXENTE_COL[flag_end] black ''
}

oxente_seg_status() {
  local s
  if (( _OXENTE_RET )); then _oxente_color $_OXENTE_COL[err]; s+="%F{$REPLY}$_OXENTE_SYM[err]"; fi
  if (( UID == 0 )); then _oxente_color $_OXENTE_COL[root]; s+="%F{$REPLY}$_OXENTE_SYM[root]"; fi
  if (( ${#jobstates} )); then _oxente_color $_OXENTE_COL[jobs]; s+="%F{$REPLY}$_OXENTE_SYM[jobs]"; fi
  [[ -n $s ]] && oxente_segment $_OXENTE_COL[status_bg] default "$s"
}

oxente_seg_time() {
  oxente_part $_OXENTE_COL[time_bg] $_OXENTE_COL[bracket] '['
  oxente_part $_OXENTE_COL[time_bg] $_OXENTE_COL[time] '%T'
  oxente_part $_OXENTE_COL[time_bg] $_OXENTE_COL[bracket] ']'
}

oxente_seg_flag() { _oxente_parts "$_OXENTE_FLAG"; }

oxente_seg_os() { _oxente_parts "$_OXENTE_OS"; }

oxente_seg_virtualenv() {
  [[ -n $VIRTUAL_ENV && -n $VIRTUAL_ENV_DISABLE_PROMPT ]] || return
  oxente_segment $_OXENTE_COL[venv_bg] $_OXENTE_COL[venv] "(${VIRTUAL_ENV:t:gs/%/%%})"
}

oxente_seg_context() {
  [[ $USERNAME != ${OXENTE_DEFAULT_USER:-$DEFAULT_USER} || -n $SSH_CLIENT ]] || return
  _oxente_color $_OXENTE_COL[user_root]
  oxente_segment $_OXENTE_COL[context_bg] $_OXENTE_COL[user] "%(!.%F{$REPLY}.)%n"
  oxente_part $_OXENTE_COL[context_bg] $_OXENTE_COL[at] '@'
  oxente_part $_OXENTE_COL[context_bg] $_OXENTE_COL[host] '%m'
}

oxente_seg_dir() {
  oxente_segment $_OXENTE_COL[dir_bg] $_OXENTE_COL[dir] '%~'
}

oxente_seg_git() {
  (( $+commands[git] )) || return
  local -a info
  info=(${(f)"$(git rev-parse --git-dir --is-inside-work-tree 2>/dev/null)"})
  [[ $info[2] == true ]] || return

  local gitdir=$info[1] line head oid
  local -i ahead=0 behind=0 dirty=0 staged=0 unstaged=0
  local -a ab
  for line in ${(f)"$(git status --porcelain=v2 --branch 2>/dev/null)"}; do
    case $line in
      ('# branch.oid '*)  oid=${line#'# branch.oid '} ;;
      ('# branch.head '*) head=${line#'# branch.head '} ;;
      ('# branch.ab '*)   ab=(${=${line#'# branch.ab '}}); ahead=${ab[1]#+}; behind=${ab[2]#-} ;;
      ([12]' '*)          dirty=1; [[ $line[3] != . ]] && staged=1; [[ $line[4] != . ]] && unstaged=1 ;;
      ('u '*)             dirty=1; unstaged=1 ;;
      ('? '*)             dirty=1 ;;
    esac
  done

  local ref
  if [[ $head == '(detached)' ]]; then
    if ref=$(git describe --exact-match --tags HEAD 2>/dev/null); then
      ref="$_OXENTE_SYM[tag] $ref"
    else
      ref="$_OXENTE_SYM[detached] ${oid[1,7]}"
    fi
  else
    local bc=$_OXENTE_SYM[branch]
    if (( ahead && behind )); then bc=$_OXENTE_SYM[diverged]
    elif (( ahead )); then bc=$_OXENTE_SYM[ahead]
    elif (( behind )); then bc=$_OXENTE_SYM[behind]
    fi
    ref="${bc:+$bc }$head"
  fi

  local mode
  if [[ -e $gitdir/BISECT_LOG ]]; then mode=' <B>'
  elif [[ -e $gitdir/MERGE_HEAD ]]; then mode=' >M<'
  elif [[ -e $gitdir/rebase || -e $gitdir/rebase-apply || -e $gitdir/rebase-merge || -e $gitdir/../.dotest ]]; then mode=' >R>'
  fi

  local marks
  (( unstaged )) && marks+=$_OXENTE_SYM[unstaged]
  (( staged )) && marks+=$_OXENTE_SYM[staged]

  local text="${ref//\%/%%}${marks:+ $marks}$mode"
  if (( dirty )); then
    oxente_segment $_OXENTE_COL[git_dirty_bg] $_OXENTE_COL[git_dirty] "$text"
  else
    oxente_segment $_OXENTE_COL[git_clean_bg] $_OXENTE_COL[git_clean] "$text"
  fi
}

_oxente_precmd() {
  typeset -gi _OXENTE_RET=$?
  (( _OXENTE_READY )) || oxente_reload
  typeset -g _OXENTE_P='%f%b%k' _OXENTE_BG=NONE
  local s
  for s in $OXENTE_SEGMENTS; do
    (( $+functions[oxente_seg_$s] )) && oxente_seg_$s
  done
  if [[ -n $_OXENTE_BG && $_OXENTE_BG != NONE ]]; then
    _OXENTE_P+=" %k%F{$_OXENTE_BG}$_OXENTE_SYM[sep]"
  else
    _OXENTE_P+='%k'
  fi
  _OXENTE_P+='%f'
}

typeset -gi _OXENTE_READY=0
typeset -ga precmd_functions
# Primeiro da lista: qualquer hook que corra antes altera o $? que o segmento de status mostra.
precmd_functions=(_oxente_precmd ${precmd_functions:#_oxente_precmd})
PROMPT='${_OXENTE_P} '
