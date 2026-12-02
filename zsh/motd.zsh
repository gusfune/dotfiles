# Login MOTD: a rubber duck, drawn in the filled-silhouette style of
# https://ascii.rest/apple/ (solid 8s, edge glyphs on the outline), plus a few
# facts about the box you just landed on. The full duck shows on the first
# login of the day; later logins get a one-line summary. Sourced from zshrc.sh
# for login shells only, so subshells and `zsh -c` stay quiet. Quack
# responsibly.

_motd_duck() {
  emulate -L zsh
  local y=$'\e[38;5;220m' o=$'\e[38;5;208m' w=$'\e[1;97m' d=$'\e[2m' r=$'\e[0m'
  local c=$'\e[36m'

  # Body glyphs render yellow; `=` and `<` are the beak (orange), `@` the eye.
  # Read from a heredoc so the quotes in the outline need no escaping.
  local -a art
  local l
  while IFS= read -r l; do
    art+=("$l")
  done <<'DUCK'
      _pp88pp_
    d8888888888b
    888 @ 888888
 <==Y8888888888P
   '"Y88888P'        _p
      d8888b     _pp8P
   _pp8888888888888888P
  d8888888888888888888P
  Y888888888888888888P
   "Y88888888888888P"
      '"Y88888888P"'
DUCK

  # A rubber duck is a debugger with excellent uptime.
  local -a tips=(
    "Explain it to the duck. Slowly."
    "The bug is in the line you're sure is fine."
    "Read the error message. All of it."
    "It works on my machine. Which one is this?"
    "Have you tried printing it?"
    "The duck has seen worse code. Probably."
    "Quack first, refactor later."
  )

  local os="$(sw_vers -productName 2>/dev/null) $(sw_vers -productVersion 2>/dev/null)"
  [[ $os == " " ]] && os="$(uname -sr)"
  local up="${$(uptime)#*up }"; up="${up%%,*user*}"; up="${up%,*}"
  local via="local"; [[ -n $SSH_CONNECTION ]] && via="ssh from ${SSH_CONNECTION%% *}"

  local -a info=(
    ""
    ""
    "${c}${USER}@${HOST%%.*}${r}"
    "${d}${os}${r}"
    ""
    "${d}date${r}    $(date '+%a %d %b %Y, %H:%M')"
    "${d}uptime${r}  ${up## }"
    "${d}via${r}     ${via}"
    ""
    "${y}🦆 ${tips[RANDOM % $#tips + 1]}${r}"
  )

  # Full duck once a day; every later login gets one line. The stamp is
  # machine state, so it lives in XDG_STATE_HOME, not in the repo.
  zmodload -F zsh/datetime b:strftime
  local today stamp="${XDG_STATE_HOME:-$HOME/.local/state}/motd-day"
  strftime -s today '%F' $EPOCHSECONDS
  if [[ -r $stamp && "$(<$stamp)" == $today ]]; then
    print -r -- "${y}🦆${r} ${c}${USER}@${HOST%%.*}${r} ${d}·${r} up ${up## } ${d}·${r} ${via}"
    return
  fi
  mkdir -p "${stamp:h}" && print -r -- "$today" >| "$stamp"

  local i line
  print
  for (( i = 1; i <= $#art; i++ )); do
    line="${y}${art[i]}"
    line="${line//</${o}<${y}}"
    line="${line//=/${o}=${y}}"
    line="${line//@/${w}@${y}}"
    print -r -- "${line}${r}${(l:$((26 - ${#art[i]})):: :)}${info[i]}"
  done
  print
}

_motd_duck
unfunction _motd_duck
