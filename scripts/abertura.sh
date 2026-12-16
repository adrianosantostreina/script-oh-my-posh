#!/bin/bash
# Abertura do terminal: um desenho por instancia do WSL, para saber de longe qual Linux abriu.
#   Ubuntu-26-Matrix  -> chuva de codigo e o letreiro MATRIX
#   Ubuntu-26-Batcave -> o morcego abrindo as asas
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
  local l i c
  if [ "$COLUNAS" -lt 50 ]; then cor c 0 255 65; printf '%sMATRIX%s\n' "$c" "$R"; return; fi
  [ "$FIXA" = 1 ] || chuva
  echo
  for i in "${!MATRIX[@]}"; do
    cor c 0 $((255 - i * 25)) $((65 - i * 6))
    printf '  %s%s%s\n' "$c" "${MATRIX[i]}" "$R"
  done
  cor c 0 160 45
  l='Wake up, Neo...'
  printf '  %s' "$c"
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

# ---------------------------------------------------------------- Batcave
MORCEGO=(
  '                               ▄  ▄                               '
  '              ▄▄▄████          █  █          ████▄▄▄              '
  '          ▄▄██████████        ██████        ██████████▄▄          '
  '       ▄██████████████▄       ██████       ▄██████████████▄       '
  '    ▄▄███████████████████▄▄▄▄████████▄▄▄▄███████████████████▄▄    '
  '  ▄████████████████████████████████████████████████████████████▄  '
  ' █▀▀▀▀██████████████████████████████████████████████████████▀▀▀▀█ '
  '        ▀▀████▀▀▀████████████████████████████████▀▀▀████▀▀        '
  '           ▀      ▀███▀▀▀▀▀▀██████████▀▀▀▀▀▀███▀      ▀           '
  '                    ▀        ▀██████▀        ▀                    '
  '                               ████                               '
  '                                ██                                '
)

# asas ABERTURA : desenha o morcego mostrando so ABERTURA colunas para cada lado do centro
asas() {
  local aberto=$1 i l ini larg=66 c
  for i in "${!MORCEGO[@]}"; do
    l=${MORCEGO[i]}
    ini=$((larg / 2 - aberto))
    cor c $((255 - i * 13)) $((176 - i * 12)) $((48 - i * 3))     # dourado em cima, bronze embaixo
    printf '\e[2K  %s%*s%s%s\n' "$c" "$ini" '' "${l:ini:aberto * 2}" "$R"
  done
}

batcave() {
  local a c alt=${#MORCEGO[@]}
  if [ "$COLUNAS" -lt 70 ] || [ "$LINHAS" -lt $((alt + 4)) ]; then
    cor c 255 176 48; printf '%sBATCAVE%s\n' "$c" "$R"; return
  fi
  echo
  if [ "$FIXA" != 1 ]; then
    printf '\e[?25l'
    for a in 2 3 4 4 5 7 10 13 17 21 25 28 31; do
      asas "$a"
      quadro 0.05 || { printf '\e[%dA' "$alt"; break; }
      printf '\e[%dA' "$alt"
    done
  fi
  asas 33
  cor c 150 100 40
  printf '  %s%*s%s%s\n\n' "$c" 26 '' 'B A T C A V E' "$R"
}

"$TEMA"
