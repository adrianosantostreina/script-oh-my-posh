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
# Silhueta preta contra a nevoa. Cada digito hexadecimal e um caractere da tela dividido em 2x2:
#   1 = cima/esquerda, 2 = cima/direita, 4 = baixo/esquerda, 8 = baixo/direita (f = cheio, . = nevoa)
MORCEGO=(
  '............................................................................'
  '............................................................................'
  '......33bffffffffffffffffff4........4..8........8ffffffffffffffffff733......'
  '..........3bffffffffffffffff........fccf........ffffffffffffffff73..........'
  '............2bfffffffffffffffccc4.8cffffc4.8cccfffffffffffffff71............'
  '..............bffffffffffffffffffffffffffffffffffffffffffffff7..............'
  '...............ffffffffffffffffffffffffffffffffffffffffffffff...............'
  '...............affffffffffffffffffffffffffffffffffffffffffff5...............'
  '...............effffffffffffffffffffffffffffffffffffffffffffd...............'
  '...........................333ffffffffffffffff333...........................'
  '................................2bffffffff71................................'
  '...................................bffff7...................................'
  '....................................2ff1....................................'
  '.....................................21.....................................'
  '............................................................................'
  '............................................................................'
)

# fundo : pergunta ao terminal a cor de fundo (OSC 11), para a nevoa se dissolver nela.
# O pedido \e[c vem junto porque todo terminal responde a ele: se a cor nao vier, nao ficamos esperando.
FUNDO='13 13 15'
fundo() {
  local antes resp='' ch
  [ -t 0 ] || return
  antes=$(stty -g) || return
  stty -echo -icanon min 0 time 0
  printf '\e]11;?\e\\\e[c'
  while IFS= read -rsn1 -t 0.5 ch; do
    resp+=$ch
    [[ $resp == *$'\e[?'*c ]] && break
  done
  stty "$antes"
  if [[ $resp =~ rgb:([0-9a-fA-F]{2})[0-9a-fA-F]*/([0-9a-fA-F]{2})[0-9a-fA-F]*/([0-9a-fA-F]{2}) ]]; then
    FUNDO="$((16#${BASH_REMATCH[1]})) $((16#${BASH_REMATCH[2]})) $((16#${BASH_REMATCH[3]}))"
  fi
}

# cenas INTENSIDADE:R:G:B ... : um quadro por argumento, separados por \x1e.
# A intensidade (0 a 100) e a cor da nevoa fazem o relampago.
cenas() {
  local IFS=$'\n'
  printf '%s\n' "${MORCEGO[@]}" | awk -v cenas="$*" -v fundo="$FUNDO" '
    function luz(x, y,   dx, dy, r) {
      dx = (x - (W + 1) / 2) / (W / 2); if (dx < 0) dx = -dx
      dy = (y - (H + 1) / 2) / (H / 2); if (dy < 0) dy = -dy
      r = (dx ^ 2.8 + dy ^ 2.8) ^ (1 / 2.8)
      return r >= 1 ? 0 : (1 - r) ^ 0.95
    }
    function rgb(f) {
      f = f * k
      return int(b0[1] + (cr - b0[1]) * f) ";" int(b0[2] + (cg - b0[2]) * f) ";" int(b0[3] + (cb - b0[3]) * f)
    }
    { l[NR] = $0; W = length($0) }
    END {
      split(fundo, b0, " "); split("▘ ▝ ▀ ▖ ▌ ▞ ▛ ▗ ▚ ▐ ▜ ▄ ▙ ▟ █", g, " ")
      H = NR * 2; n = split(cenas, q, "\n")
      for (y = 1; y <= NR; y++) for (x = 1; x <= W; x++) {
        m[y, x] = index("123456789abcdef", substr(l[y], x, 1))
        a[y, x] = luz(x, 2 * y - 1); b[y, x] = luz(x, 2 * y)
      }
      for (i = 1; i <= n; i++) {
        split(q[i], p, ":"); k = p[1] / 100; cr = p[2]; cg = p[3]; cb = p[4]
        for (y = 1; y <= NR; y++) {
          s = "\033[0m\033[2K"; ant = ""
          for (x = 1; x <= W; x++) {
            t = m[y, x]; c = a[y, x]; e = b[y, x]
            if (k == 0 || (t == 0 && c == 0 && e == 0)) { cel = "\033[0m"; ch = " " }
            else if (t == 0) { cel = "\033[38;2;" rgb(c) ";48;2;" rgb(e) "m"; ch = "▀" }
            else {
              f = t == 3 ? e : t == 12 ? c : (c + e) / 2
              cel = "\033[38;2;0;0;0;48;2;" rgb(f) "m"; ch = g[t]
            }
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
  local i c alt=${#MORCEGO[@]} larg=${#MORCEGO[0]} final=100:118:136:160 f
  local -a quadros tempo=(0.25 0.05 0.05 0.16 0.05 0.06 0.07 0.08 0.1 0.06 0.06 0.06 0.06)
  if [ "$COLUNAS" -le "$larg" ] || [ "$LINHAS" -lt $((alt + 4)) ]; then
    cor c 118 136 160; printf '%sBATCAVE%s\n' "$c" "$R"; return
  fi
  fundo
  if [ "$FIXA" = 1 ]; then
    f=$(cenas "$final"); printf '%s\n' "${f%$'\n\x1e'}"
  else
    # escuro, relampago, escuro, segundo relampago, e a nevoa volta devagar
    mapfile -d $'\x1e' -t quadros < <(cenas 0:0:0:0 100:215:225:240 45:170:185:205 0:0:0:0 \
      100:215:225:240 70:190:200:220 45:150:165:185 25:130:145:165 12:118:136:160 \
      30:118:136:160 48:118:136:160 66:118:136:160 84:118:136:160 "$final")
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
