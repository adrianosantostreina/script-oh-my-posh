#!/bin/bash
# Abertura do terminal: um desenho por instancia do WSL, para saber de longe qual Linux abriu.
#   Ubuntu-26-Matrix  -> chuva de codigo e o letreiro MATRIX
#   Ubuntu-26-Batcave -> a silhueta do morcego revelada por um relampago
# Chamado pelo ~/.profile, antes do info.sh. Em outras instancias nao mostra nada.
#
# Uso: abertura.sh [matrix|batcave] [--fixa]
#   Chamado pelos links /usr/local/bin/matrix e /usr/local/bin/batsinal, vira protecao de tela:
#   ocupa a janela inteira ate uma tecla ser apertada.
#   --fixa (ou ABERTURA=fixa no ambiente): so o desenho, sem animacao
#   ABERTURA=nao: desliga
#   BATMAN_COR=vermelho ou bronze: troca a cor do morcego (o padrao e aco)
# Qualquer tecla pula a animacao.
[ -t 1 ] || exit 0

TEMA=''; FIXA=0; TELA=''
case "${0##*/}" in
  matrix) TEMA=matrix; TELA=chuva_sem_fim ;;
  batsinal) TEMA=batcave; TELA=batsinal ;;
esac
[ "$ABERTURA" = nao ] && [ -z "$TELA" ] && exit 0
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

medir() {
  read -r LINHAS COLUNAS <<< "$(stty size < /dev/tty 2>/dev/null)"
  [ "${LINHAS:-0}" -gt 0 ] || LINHAS=24
  [ "${COLUNAS:-0}" -gt 0 ] || COLUNAS=80
}
medir

R=$'\e[0m'
cor() { printf -v "$1" '\e[38;2;%d;%d;%dm' "$2" "$3" "$4"; }

TELA_ALT=0
sair() {
  [ "$TELA_ALT" = 1 ] && printf '\e[?1049l'
  printf '%s\e[?25h' "$R"
}
trap sair EXIT
trap 'exit 0' INT TERM

abrir_tela() { TELA_ALT=1; printf '\e[?1049h\e[?25l\e[2J'; }
fechar_tela() { printf '%s\e[?1049l' "$R"; TELA_ALT=0; }

# quadro SEGUNDOS : espera; devolve 1 se uma tecla foi apertada
quadro() {
  if [ -t 0 ]; then
    ! IFS= read -rsn1 -t "$1" _
  else
    sleep "$1"
  fi
}

# Uma frase sorteada por abertura
FRASES_matrix=(
  'Wake up, Neo...'
  'Siga o coelho branco.'
  'Não existe colher.'
  'Eu sei kung fu. — Neo'
  'Liberte sua mente. — Morpheus'
  'Bem-vindo ao deserto do real. — Morpheus'
  'Eu só posso lhe mostrar a porta. É você quem tem de atravessá-la. — Morpheus'
  'Conhecer o caminho não é o mesmo que percorrer o caminho. — Morpheus'
  'Ignorância é uma bênção. — Cypher'
  'Desvie disto. — Trinity'
  'Está ouvindo, Sr. Anderson? É o som da inevitabilidade. — Agente Smith'
)
FRASES_batcave=(
  "I'm Batman."
  'Por que caímos? Para aprender a nos levantar. — Thomas Wayne'
  'Não é quem eu sou por dentro, é o que eu faço que me define. — Batman'
  'Alguns homens só querem ver o mundo pegar fogo. — Alfred'
  'Por que tão sério? — Coringa'
  'Se você é bom em alguma coisa, nunca faça de graça. — Coringa'
  'A noite é mais escura pouco antes do amanhecer. — Harvey Dent'
  'Ele é o herói que Gotham merece, mas não o que ela precisa agora. — Gordon'
  'O treinamento não é nada. A vontade é tudo. — Ra'"'"'s al Ghul'
)

# frase COR [LARGURA] : sorteia e escreve letra por letra; com LARGURA, centraliza nela.
# Sai de uma vez se a abertura for fixa ou se uma tecla for apertada.
frase() {
  local -n lista=FRASES_$TEMA
  local l=${lista[RANDOM % ${#lista[@]}]} i recuo=2 espera
  [ -n "$2" ] && recuo=$(( ($2 - ${#l}) / 2 ))
  [ "$recuo" -lt 0 ] && recuo=0
  i=$((350 / ${#l})); [ "$i" -gt 25 ] && i=25      # frase longa nao demora mais que 0,35 s
  printf -v espera '0.%03d' "$i"
  printf '%*s%s' "$recuo" '' "$1"
  if [ "$FIXA" = 1 ]; then
    printf '%s' "$l"
  else
    for ((i = 0; i < ${#l}; i++)); do
      printf '%s' "${l:i:1}"
      quadro "$espera" || { printf '%s' "${l:i+1}"; break; }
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

# preparar_chuva : sorteia posicao, velocidade e rastro de cada coluna
preparar_chuva() {
  local c
  pos=(); vel=(); rastro=()
  for ((c = 1; c <= COLUNAS; c++)); do
    pos[c]=$(( -(RANDOM % LINHAS) )); vel[c]=$((1 + RANDOM % 2)); rastro[c]=$((6 + RANDOM % 12))
  done
}

# gotas : desce um passo em todas as colunas e guarda o desenho em "s"
gotas() {
  local c i y x n=${#GLIFOS}
  s=''
  for ((c = 1; c <= COLUNAS; c++)); do
    for ((i = 0; i < vel[c]; i++)); do
      y=$((++pos[c]))
      ((y >= 1 && y <= LINHAS)) && s+=$'\e['"$y;${c}H$branco${GLIFOS:RANDOM % n:1}"
      ((y - 1 >= 1 && y - 1 <= LINHAS)) && s+=$'\e['"$((y - 1));${c}H$verde${GLIFOS:RANDOM % n:1}"
      x=$((y - rastro[c] / 2)); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H$medio${GLIFOS:RANDOM % n:1}"
      x=$((y - rastro[c] + 2)); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H$escuro${GLIFOS:RANDOM % n:1}"
      x=$((y - rastro[c])); ((x >= 1 && x <= LINHAS)) && s+=$'\e['"$x;${c}H "
      ((y - rastro[c] > LINHAS)) && pos[c]=$(( -(RANDOM % 6) ))
    done
  done
}

chuva() {
  local quadros=32 revelar=12 q y x s topo esq larg=${#MATRIX[0]} alt=${#MATRIX[@]}
  local branco verde medio escuro
  local -a pos vel rastro
  cor branco 215 255 225; cor verde 0 255 65; cor medio 0 160 45; cor escuro 0 75 25
  topo=$(( (LINHAS - alt) / 2 )); esq=$(( (COLUNAS - larg) / 2 ))
  preparar_chuva

  abrir_tela
  for ((q = 0; q < quadros; q++)); do
    gotas
    # o letreiro se forma no meio da chuva, coluna por coluna em ordem aleatoria
    if ((q >= revelar)); then
      for ((y = 0; y < alt; y++)); do
        for ((x = 0; x < larg; x++)); do
          (( (x * 37 + y * 17) % 18 <= q - revelar )) &&
            s+=$'\e['"$((topo + y + 1));$((esq + x + 1))H$verde${MATRIX[y]:x:1}"
        done
      done
    fi
    printf '%s' "$s"
    quadro 0.03 || break
    ((q == quadros - 1)) && quadro 0.25    # segura o letreiro completo por um instante
  done
  fechar_tela
}

# comando "matrix"
chuva_sem_fim() {
  local s branco verde medio escuro mudou=0
  local -a pos vel rastro
  cor branco 215 255 225; cor verde 0 255 65; cor medio 0 160 45; cor escuro 0 75 25
  trap 'mudou=1' WINCH
  preparar_chuva
  abrir_tela
  while :; do
    if [ "$mudou" = 1 ]; then mudou=0; medir; preparar_chuva; printf '%s\e[2J' "$R"; fi
    gotas
    printf '%s' "$s"
    quadro 0.05 || break
  done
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
  frase "$c"
}

# ---------------------------------------------------------------- Batcave
# So o morcego, sem nada em volta. Cada digito hexadecimal e um caractere da tela dividido em 2x2:
#   1 = cima/esquerda, 2 = cima/direita, 4 = baixo/esquerda, 8 = baixo/direita (f = cheio, . = vazio)
MORCEGO=(
  '33bffffffffffffffffff4........4..8........8ffffffffffffffffff733'
  '....3bffffffffffffffff........fccf........ffffffffffffffff73....'
  '......2bfffffffffffffffccc4.8cffffc4.8cccfffffffffffffff71......'
  '........bffffffffffffffffffffffffffffffffffffffffffffff7........'
  '.........ffffffffffffffffffffffffffffffffffffffffffffff.........'
  '.........affffffffffffffffffffffffffffffffffffffffffff5.........'
  '.........effffffffffffffffffffffffffffffffffffffffffffd.........'
  '.....................333ffffffffffffffff333.....................'
  '..........................2bffffffff71..........................'
  '.............................bffff7.............................'
  '..............................2ff1..............................'
  '...............................21...............................'
)

# cor de cima e de baixo do morcego (BATMAN_COR no ambiente troca)
case "$BATMAN_COR" in
  vermelho) TINTA='165 22 24 48 6 10' ;;
  bronze)   TINTA='176 118 58 52 28 14' ;;
  *)        TINTA='138 148 164 34 37 44' ;;      # aco
esac

# cenas BRILHO:CLARAO ... : um quadro por argumento, separados por \x1e.
# BRILHO (0 a 100) acende o morcego; CLARAO (0 a 100) puxa a cor para o branco, e o relampago.
RECUO=2
cenas() {
  local IFS=$'\n'
  printf '%s\n' "${MORCEGO[@]}" | awk -v cenas="$*" -v tinta="$TINTA" -v recuo="$RECUO" '
    function rgb(y,   f, i, v, r) {
      f = ((y - 1) / (H - 1)) ^ 0.8
      for (i = 1; i <= 3; i++) {
        v = c[i] + (c[i + 3] - c[i]) * f
        v = (v + (235 - v) * cl) * br
        r = r (i > 1 ? ";" : "") int(v)
      }
      return r
    }
    { l[NR] = $0 }
    END {
      split(tinta, c, " "); split("▘ ▝ ▀ ▖ ▌ ▞ ▛ ▗ ▚ ▐ ▜ ▄ ▙ ▟ █", g, " ")
      H = NR * 2; n = split(cenas, q, "\n")
      for (i = 1; i <= n; i++) {
        split(q[i], p, ":"); br = p[1] / 100; cl = p[2] / 100
        for (y = 1; y <= NR; y++) {
          s = "\033[0m\033[2K" (recuo > 0 ? "\033[" recuo "C" : ""); ant = ""
          cheia = "\033[0;38;2;" rgb(2 * y - 1) ";48;2;" rgb(2 * y) "m"
          parte = "\033[0;38;2;" rgb(2 * y - 0.5) "m"
          for (x = 1; x <= length(l[y]); x++) {
            t = index("123456789abcdef", substr(l[y], x, 1))
            if (t == 0 || br == 0) { cel = "\033[0m"; ch = " " }
            else if (t == 15) { cel = cheia; ch = "▀" }
            else { cel = parte; ch = g[t] }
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
  local i c f alt=${#MORCEGO[@]} larg=$((${#MORCEGO[0]} + 2 * RECUO))
  local -a quadros tempo=(0.15 0.05 0.05 0.12 0.05 0.05 0.06 0.06 0.06 0.06)
  if [ "$COLUNAS" -lt "$larg" ] || [ "$LINHAS" -lt $((alt + 4)) ]; then
    cor c 138 148 164; printf '%sBATCAVE%s\n' "$c" "$R"; return
  fi
  echo
  if [ "$FIXA" = 1 ]; then
    f=$(cenas 100:0); printf '%s\n' "${f%$'\n\x1e'}"
  else
    # escuro, relampago, escuro, segundo relampago, e o morcego aparece aos poucos
    mapfile -d $'\x1e' -t quadros < <(cenas 0:0 100:90 45:20 0:0 100:70 60:20 25:0 45:0 65:0 85:0 100:0)
    printf '\e[?25l'
    for i in "${!tempo[@]}"; do
      printf '%s\e[%dA' "${quadros[i]}" "$alt"
      quadro "${tempo[i]}" || break
    done
    printf '%s' "${quadros[${#quadros[@]} - 1]}"
  fi
  echo
  cor c 100 110 126
  frase "$c" "$larg"
}

# ampliar : dobra o morcego (cada quarto de caractere vira um caractere inteiro)
ampliar() {
  local l i v cima baixo
  local -a novo=()
  for l in "${MORCEGO[@]}"; do
    cima=''; baixo=''
    for ((i = 0; i < ${#l}; i++)); do
      v=${l:i:1}; [ "$v" = . ] && v=0; v=$((16#$v))
      ((v & 1)) && cima+=f || cima+=.
      ((v & 2)) && cima+=f || cima+=.
      ((v & 4)) && baixo+=f || baixo+=.
      ((v & 8)) && baixo+=f || baixo+=.
    done
    novo+=("$cima" "$baixo")
  done
  MORCEGO=("${novo[@]}")
}

# comando "batsinal": o morcego no meio da janela, com o brilho subindo e descendo
batsinal() {
  local i passo topo mudou=1 larg=${#MORCEGO[0]} alt=${#MORCEGO[@]}
  local -a quadros original=("${MORCEGO[@]}")
  if [ "$COLUNAS" -lt "$larg" ] || [ "$LINHAS" -le "$alt" ]; then
    echo "batsinal: a janela precisa de pelo menos $larg colunas e $((alt + 1)) linhas." >&2
    return 1
  fi
  trap 'mudou=1' WINCH
  abrir_tela
  while :; do
    if [ "$mudou" = 1 ]; then
      mudou=0; medir; MORCEGO=("${original[@]}")
      [ "$COLUNAS" -ge $((larg * 2)) ] && [ "$LINHAS" -gt $((alt * 2)) ] && ampliar
      RECUO=$(( (COLUNAS - ${#MORCEGO[0]}) / 2 )); [ "$RECUO" -lt 0 ] && RECUO=0
      topo=$(( (LINHAS - ${#MORCEGO[@]}) / 2 + 1 )); [ "$topo" -lt 1 ] && topo=1
      mapfile -d $'\x1e' -t quadros < <(cenas 100:90 0:0 55:0 62:0 70:0 78:0 86:0 93:0 100:0)
      printf '%s\e[2J\e[%d;1H%s' "$R" "$topo" "${quadros[0]}"; quadro 0.06 || break
      printf '\e[%d;1H%s' "$topo" "${quadros[1]}"; quadro 0.2 || break
      i=2; passo=1
    fi
    printf '\e[%d;1H%s' "$topo" "${quadros[i]}"
    quadro 0.14 || break
    ((i += passo)); ((i >= 8)) && passo=-1; ((i <= 2)) && passo=1
  done
}

"${TELA:-$TEMA}"
