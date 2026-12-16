#!/bin/bash
# Abertura do terminal: um desenho por instancia do WSL, para saber de longe qual Linux abriu.
#   Ubuntu-26-Matrix  -> chuva de codigo e o letreiro MATRIX
#   Ubuntu-26-Batcave -> a silhueta do morcego revelada por um relampago
# Chamado pelo ~/.profile, antes do info.sh. Em outras instancias nao mostra nada.
#
# Uso: abertura.sh [matrix|batcave] [--fixa]
#   --fixa (ou ABERTURA=fixa no ambiente): so o desenho, sem animacao
#   ABERTURA=nao: desliga
# Qualquer tecla pula a animacao.
[ -t 1 ] || exit 0
[ "$ABERTURA" = nao ] && exit 0

TEMA=''; FIXA=0
[ "$ABERTURA" = fixa ] && FIXA=1
for a in "$@"; do
  case "$a" in
    matrix | batcave) TEMA=$a ;;
    --fixa) FIXA=1 ;;
  esac
done
if [ -z "$TEMA" ]; then
  [ -n "$TMUX" ] && exit 0            # cada painel do tmux abre um shell: nao repetir
  case "$WSL_DISTRO_NAME" in
    *[Mm]atrix*) TEMA=matrix ;;
    *[Bb]atcave*) TEMA=batcave ;;
    *) exit 0 ;;
  esac
fi
[ "$TERM_PROGRAM" = vscode ] && FIXA=1

# O bash so conta "█" como um caractere em locale UTF-8
case "${LC_ALL:-${LC_CTYPE:-$LANG}}" in *[Uu][Tt][Ff]*) ;; *) export LC_ALL=C.UTF-8 ;; esac

read -r LINHAS COLUNAS <<< "$(stty size < /dev/tty 2>/dev/null)"
[ "${LINHAS:-0}" -gt 0 ] || LINHAS=24
[ "${COLUNAS:-0}" -gt 0 ] || COLUNAS=80

R=$'\e[0m'
cor() { printf -v "$1" '\e[38;2;%d;%d;%dm' "$2" "$3" "$4"; }

TELA_ALT=0
sair() {
  [ "$TELA_ALT" = 1 ] && printf '\e[?1049l'
  printf '%s\e[?25h' "$R"
}
trap sair EXIT
trap 'exit 0' INT TERM

# quadro SEGUNDOS : espera; devolve 1 se uma tecla foi apertada
quadro() {
  if [ -t 0 ]; then
    ! IFS= read -rsn1 -t "$1" _
  else
    sleep "$1"
  fi
}

# escrever COR FRASE RECUO : frase letra por letra (de uma vez se a abertura for fixa ou se uma tecla for apertada)
escrever() {
  local i l=$2
  printf '%*s%s' "$3" '' "$1"
  if [ "$FIXA" = 1 ]; then
    printf '%s' "$l"
  else
    for ((i = 0; i < ${#l}; i++)); do
      printf '%s' "${l:i:1}"
      quadro 0.03 || { printf '%s' "${l:i+1}"; break; }
    done
  fi
  printf '%s\n\n' "$R"
}

# ---------------------------------------------------------------- Matrix
MATRIX=(
  '███╗   ███╗ █████╗ ████████╗██████╗ ██╗██╗  ██╗'
  '████╗ ████║██╔══██╗╚══██╔══╝██╔══██╗██║╚██╗██╔╝'
  '██╔████╔██║███████║   ██║   ██████╔╝██║ ╚███╔╝ '
  '██║╚██╔╝██║██╔══██║   ██║   ██╔══██╗██║ ██╔██╗ '
  '██║ ╚═╝ ██║██║  ██║   ██║   ██║  ██║██║██╔╝ ██╗'
  '╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝'
)
GLIFOS='ｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜ0123456789:=*+<>'

chuva() {
  local quadros=44 revelar=20 q c y x i s ch n=${#GLIFOS} topo esq larg=${#MATRIX[0]} alt=${#MATRIX[@]}
  local branco verde medio escuro
  local -a pos vel rastro
  cor branco 215 255 225; cor verde 0 255 65; cor medio 0 160 45; cor escuro 0 75 25
  topo=$(( (LINHAS - alt) / 2 )); esq=$(( (COLUNAS - larg) / 2 ))
  for ((c = 1; c <= COLUNAS; c++)); do
    pos[c]=$(( -(RANDOM % LINHAS) )); vel[c]=$((1 + RANDOM % 2)); rastro[c]=$((6 + RANDOM % 12))
  done

  TELA_ALT=1
  printf '\e[?1049h\e[?25l\e[2J'
  for ((q = 0; q < quadros; q++)); do
    s=''
    for ((c = 1; c <= COLUNAS; c++)); do
      for ((i = 0; i < vel[c]; i++)); do
        y=$((++pos[c]))
        ch=${GLIFOS:RANDOM % n:1}
        ((y >= 1 && y <= LINHAS)) && s+=$'\e['"$y;${c}H$branco$ch"
        ((y - 1 >= 1 && y - 1 <= LINHAS)) && s+=$'\e['"$((y - 1));${c}H$verde${GLIFOS:RANDOM % n:1}"
        x=$((y - rastro[c] / 2)); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H$medio${GLIFOS:RANDOM % n:1}"
        x=$((y - rastro[c] + 2)); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H$escuro${GLIFOS:RANDOM % n:1}"
        x=$((y - rastro[c])); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H "
        ((y - rastro[c] > LINHAS)) && pos[c]=$(( -(RANDOM % 6) ))
      done
    done
    # o letreiro se forma no meio da chuva, coluna por coluna em ordem aleatoria
    if ((q >= revelar)); then
      for ((y = 0; y < alt; y++)); do
        for ((x = 0; x < larg; x++)); do
          if (( (x * 37 + y * 17) % 20 <= q - revelar )); then
            ch=${MATRIX[y]:x:1}
            s+=$'\e['"$((topo + y + 1));$((esq + x + 1))H$verde$ch"
          fi
        done
      done
    fi
    printf '%s' "$s"
    quadro 0.03 || break
    ((q == quadros - 1)) && quadro 0.3     # segura o letreiro completo por um instante
  done
  printf '\e[?1049l'
  TELA_ALT=0
}

matrix() {
  local i c
  if [ "$COLUNAS" -lt 50 ]; then cor c 0 255 65; printf '%sMATRIX%s\n' "$c" "$R"; return; fi
  [ "$FIXA" = 1 ] || chuva
  echo
  for i in "${!MATRIX[@]}"; do
    cor c 0 $((255 - i * 25)) $((65 - i * 6))
    printf '  %s%s%s\n' "$c" "${MATRIX[i]}" "$R"
  done
  cor c 0 160 45
  escrever "$c" 'Wake up, Neo...' 2
}

# ---------------------------------------------------------------- Batcave
# Silhueta preta contra a nevoa. Cada caractere vale 2 pixels empilhados (ASCII por causa do mawk):
#   # = os dois   ^ = so o de cima   _ = so o de baixo
MORCEGO=(
  '                                                                            '
  '      _____________________                      _____________________      '
  '        ^^#################_        #  #        _#################^^        '
  '           ^################_       ####       _################^           '
  '             ^##################___######___##################^             '
  '               ##############################################               '
  '               ##############################################               '
  '               ##############################################               '
  '               ^^^^^^^^^^^^######################^^^^^^^^^^^^               '
  '                              ^^############^^                              '
  '                                  ^######^                                  '
  '                                    ####                                    '
  '                                     ##                                     '
  '                                                                            '
  '                                                                            '
)

# cenas INTENSIDADE:R:G:B ... : um quadro por argumento, separados por \x1e.
# A nevoa clareia em volta do morcego; a intensidade (0 a 100) e a cor fazem o relampago.
cenas() {
  local IFS=$'\n'
  printf '%s\n' "${MORCEGO[@]}" | awk -v cenas="$*" '
    function luz(x, y,   dx, dy, r) {
      dx = (x - (W + 1) / 2) / (W / 2); if (dx < 0) dx = -dx
      dy = (y - (H + 1) / 2) / (H / 2); if (dy < 0) dy = -dy
      r = (dx ^ 2.6 + dy ^ 2.6) ^ (1 / 2.6)
      return r >= 1 ? 0 : (1 - r) ^ 0.6
    }
    function rgb(f, k) {      # f < 0 = morcego
      if (f < 0) return "0;0;0"
      f = f * k
      return int(13 + (cr - 13) * f) ";" int(13 + (cg - 13) * f) ";" int(15 + (cb - 15) * f)
    }
    { l[NR] = $0; if (length($0) > W) W = length($0) }
    END {
      H = NR * 2; n = split(cenas, q, "\n")
      for (y = 1; y <= NR; y++) for (x = 1; x <= W; x++) {
        c = substr(l[y], x, 1)
        a[y, x] = (c == "#" || c == "^") ? -1 : luz(x, 2 * y - 1)
        b[y, x] = (c == "#" || c == "_") ? -1 : luz(x, 2 * y)
      }
      for (i = 1; i <= n; i++) {
        split(q[i], p, ":"); k = p[1] / 100; cr = p[2]; cg = p[3]; cb = p[4]
        for (y = 1; y <= NR; y++) {
          s = "\033[0m\033[2K"; ant = ""
          for (x = 1; x <= W; x++) {
            if (k == 0 || (a[y, x] == 0 && b[y, x] == 0)) { cel = "\033[0m"; ch = " " }
            else { cel = "\033[38;2;" rgb(a[y, x], k) ";48;2;" rgb(b[y, x], k) "m"; ch = "▀" }
            if (cel != ant) { s = s cel; ant = cel }
            s = s ch
          }
          printf "%s\033[0m\n", s
        }
        printf "\036"
      }
    }'
}

batcave() {
  local i c l alt=${#MORCEGO[@]} larg=${#MORCEGO[0]} final=85:105:122:145 f
  local -a quadros tempo=(0.25 0.05 0.05 0.16 0.05 0.06 0.07 0.08 0.1 0.06 0.06 0.06 0.06)
  if [ "$COLUNAS" -le "$larg" ] || [ "$LINHAS" -lt $((alt + 4)) ]; then
    cor c 105 122 145; printf '%sBATCAVE%s\n' "$c" "$R"; return
  fi
  if [ "$FIXA" = 1 ]; then
    f=$(cenas "$final"); printf '%s\n' "${f%$'\n\x1e'}"
  else
    # escuro, relampago, escuro, segundo relampago, e a nevoa volta devagar
    mapfile -d $'\x1e' -t quadros < <(cenas 0:0:0:0 100:215:225:240 45:170:185:205 0:0:0:0 \
      100:215:225:240 70:190:200:220 45:150:165:185 25:120:135:155 12:105:122:145 \
      25:105:122:145 40:105:122:145 55:105:122:145 70:105:122:145 "$final")
    printf '\e[?25l'
    for i in "${!tempo[@]}"; do
      printf '%s\e[%dA' "${quadros[i]}" "$alt"
      quadro "${tempo[i]}" || break
    done
    printf '%s' "${quadros[${#quadros[@]} - 1]}"
  fi
  cor c 90 100 115
  escrever "$c" "I'm Batman." $(( (larg - 11) / 2 ))
}

"$TEMA"
