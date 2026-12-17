#!/bin/bash
# Banner de entrada do terminal (WSL, VPS e Windows/Git Bash): resumo rapido do ambiente.
# Linux: chamado pelo ~/.profile. Git Bash: chamado pelo ~/.bashrc.
# Fica em silencio fora de terminal interativo (use -f para forcar).
# Linux depende so de /proc, df, free, uptime e awk (nao precisa de sysstat/sar).
# Git Bash usa /proc, df, netstat e, se existir, nvidia-smi.
[ "$1" = "-f" ] || [ -t 1 ] || exit 0

JANELA_MS=300       # tempo de medicao de CPU e rede, em milissegundos
LARGURA_BARRA=10
LARGURA_ROTULO=14

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) WINDOWS=1 ;;
  *) WINDOWS=0 ;;
esac

# Cores (paleta Night Owl). Sem cor se NO_COLOR estiver definido ou a saida nao for terminal.
if [ -t 1 ] && [ -z "$NO_COLOR" ]; then
  R=$'\e[0m'; TITULO=$'\e[1;38;2;33;199;168m'; ROTULO=$'\e[38;2;99;119;119m'
  OK=$'\e[38;2;34;218;110m'; AVISO=$'\e[38;2;236;196;141m'; ERRO=$'\e[38;2;239;83;80m'
  SETA=$'\e[38;2;130;170;255m'
else
  R=; TITULO=; ROTULO=; OK=; AVISO=; ERRO=; SETA=
fi

# Tema por instancia do WSL (mesma regra do abertura.sh); nas outras maquinas fica o padrao
TEMA=''
case "$WSL_DISTRO_NAME" in
  *[Mm]atrix*) TEMA=matrix ;;
  *[Bb]atcave*) TEMA=batcave ;;
esac
if [ -n "$TEMA" ] && [ -n "$R" ]; then
  if [ "$TEMA" = matrix ]; then
    TITULO=$'\e[1;38;2;0;255;65m'; ROTULO=$'\e[38;2;70;140;95m'; OK=$'\e[38;2;0;210;60m'; SETA=$'\e[38;2;0;255;65m'
  else
    TITULO=$'\e[1;38;2;201;209;220m'; ROTULO=$'\e[38;2;100;110;126m'; OK=$'\e[38;2;140;154;174m'; SETA=$'\e[38;2;201;209;220m'
  fi
fi

# linha ROTULO VALOR : rotulo alinhado em coluna fixa
linha() {
  local rot="$1" pad
  pad=$((LARGURA_ROTULO - ${#rot}))
  [ "$pad" -lt 1 ] && pad=1
  printf '%s%s%*s%s%s\n' "$ROTULO" "$rot" "$pad" '' "$R" "$2"
}

# barra PERCENTUAL : [██████░░░░] verde < 60, amarelo < 85, vermelho >= 85
barra() {
  local p=$1 cheio i cor c='' v=''
  [ "$p" -gt 100 ] && p=100
  [ "$p" -lt 0 ] && p=0
  cheio=$(( (p * LARGURA_BARRA + 50) / 100 ))
  if [ "$p" -ge 85 ]; then cor=$ERRO; elif [ "$p" -ge 60 ]; then cor=$AVISO; else cor=$OK; fi
  for ((i = 0; i < LARGURA_BARRA; i++)); do
    if [ "$i" -lt "$cheio" ]; then c+="█"; else v+="░"; fi
  done
  printf '%s%s%s%s%s' "$cor" "$c" "$ROTULO" "$v" "$R"
}

# decimo N DIVISOR : N/DIVISOR com uma casa, so com contas do bash (criar processo no Windows custa ~40 ms)
decimo() { local d=$((($1 * 10 + $2 / 2) / $2)); printf '%d.%d' $((d / 10)) $((d % 10)); }

# taxa BYTES_POR_SEGUNDO : formata em B/s, kB/s ou MB/s
taxa() {
  if [ "$1" -ge 1048576 ]; then printf '%s MB/s' "$(decimo "$1" 1048576)"
  elif [ "$1" -ge 1024 ]; then printf '%s kB/s' "$(decimo "$1" 1024)"
  else printf '%d B/s' "$1"; fi
}

snap_cpu() {   # imprime: total_de_ticks ticks_ociosos
  local n a b c d e f g h
  read -r n a b c d e f g h _ < /proc/stat
  echo $((a + b + c + d + ${e:-0} + ${f:-0} + ${g:-0} + ${h:-0})) $((d + ${e:-0}))
}

# ---- apoio so do Windows (Git Bash) ----

# gib KB : kilobytes -> "6.5G" ou "32G"
gib() {
  if [ "$1" -ge 10485760 ]; then printf '%dG' $((($1 + 524288) / 1048576)); else printf '%sG' "$(decimo "$1" 1048576)"; fi
}

# duracao SEGUNDOS : "2 days, 11 hours, 54 minutes"
duracao() {
  local s=${1%.*} d h m out=""
  d=$((s / 86400)); h=$(((s % 86400) / 3600)); m=$(((s % 3600) / 60))
  [ "$d" -gt 0 ] && out+="$d day$([ "$d" -ne 1 ] && echo s), "
  [ "$h" -gt 0 ] && out+="$h hour$([ "$h" -ne 1 ] && echo s), "
  out+="$m minute$([ "$m" -ne 1 ] && echo s)"
  printf '%s' "$out"
}

# listar_discos : "C: 93 1.9T 1.7T 136G" (letra, % usado, total, usado, livre); ignora Google Drive e afins
listar_discos() {
  df -hP 2>/dev/null | awk '{
    m = $NF
    if (m == "/") d = "C:"
    else if (m ~ /^\/[a-z]$/) d = toupper(substr(m, 2, 1)) ":"
    else next
    p = $(NF - 1); sub(/%/, "", p)
    t = $(NF - 4); u = $(NF - 3); l = $(NF - 2)
    gsub(/,/, ".", t); gsub(/,/, ".", u); gsub(/,/, ".", l)
    print d, p, t, u, l
  }'
}

# percentual formatado com cor de alerta (usado na linha unica das IDEs)
pct_colorido() {
  local p=$1 cor=$OK
  if [ "$p" -ge 90 ]; then cor=$ERRO; elif [ "$p" -ge 75 ]; then cor=$AVISO; fi
  printf '%s%s%%%s' "$cor" "$p" "$R"
}

snap_net_win() { netstat -e 2>/dev/null | awk '/^Bytes/ { print $2, $3; exit }'; }

if [ "$WINDOWS" = 1 ]; then
  # Banner completo so no Windows Terminal; em IDEs (VS Code, Orca, JetBrains) so uma linha.
  if [ -n "$WT_SESSION" ] && [ "$TERM_PROGRAM" != "vscode" ] && [ "$TERM_PROGRAM" != "Orca" ] && [ -z "$TERMINAL_EMULATOR" ]; then
    COMPLETO=1
  else
    COMPLETO=0
  fi

  if [ "$COMPLETO" != 1 ]; then
    read -r m_total m_livre <<< "$(awk '/^MemTotal/ { t = $2 } /^MemFree/ { f = $2 } END { print t, f }' /proc/meminfo)"
    resumo="${TITULO}Windows${R}  ${ROTULO}RAM${R} $(gib "$m_livre") livres de $(gib "$m_total")"
    while read -r d p _; do
      resumo+="  ${ROTULO}·${R}  ${ROTULO}${d}${R} $(pct_colorido "$p")"
    done <<< "$(listar_discos)"
    printf '%s\n' "$resumo"
    exit 0
  fi
fi

# ---- servicos e alertas (so nas instancias com tema) ----

# containers do Docker que publicam porta: "nome|true ou false|portas"
listar_servicos() {
  local ids
  ids=$(timeout 3 docker ps -aq 2>/dev/null) || { echo indisponivel; return; }
  [ -n "$ids" ] || return
  # shellcheck disable=SC2086
  timeout 3 docker inspect -f '{{.Name}}|{{.State.Running}}|{{range .HostConfig.PortBindings}}{{range .}}{{.HostPort}} {{end}}{{end}}' $ids 2>/dev/null |
    awk -F'|' '$3 != "" { sub(/^\//, "", $1); sub(/ +$/, "", $3); gsub(/ /, ",", $3); print $1 "|" $2 "|" $3 }' | sort
}

mostrar_servicos() {
  local nome ligado porta txt='' n=0 por_linha rot='Serviços' bola col
  read -r _ col <<< "$(stty size < /dev/tty 2>/dev/null)"
  por_linha=$(( (${col:-80} - LARGURA_ROTULO) / 24 ))
  [ "$por_linha" -lt 1 ] && por_linha=1
  [ "$por_linha" -gt 3 ] && por_linha=3
  while IFS='|' read -r nome ligado porta; do
    if [ "$nome" = indisponivel ]; then linha "$rot" "${AVISO}o Docker não respondeu${R}"; return; fi
    if [ "$ligado" = true ]; then bola="${OK}●${R}"; col=''; else bola="${ROTULO}○"; col=$R; fi
    printf -v nome '%-22s' "$nome :$porta"
    txt+="$bola $nome$col"
    if [ $((++n % por_linha)) -eq 0 ]; then linha "$rot" "$txt"; rot=''; txt=''; fi
  done
  [ -n "$txt" ] && linha "$rot" "$txt"
}

# quantidade de atualizacoes. A conta leva ~0,5 s, entao sai de um arquivo refeito em segundo plano
# quando a lista do apt ou os pacotes instalados mudam; nesse caso o numero aparece na abertura seguinte.
atualizacoes() {
  local guardado="$HOME/.cache/info-atualizacoes"
  if [ "$guardado" -nt /var/lib/dpkg/status ] && [ "$guardado" -nt /var/lib/apt/lists ]; then
    cat "$guardado"
  else
    mkdir -p "$HOME/.cache"
    (
      n=$(timeout 60 apt-get -s -o Debug::NoLocking=true upgrade 2>/dev/null | grep -c '^Inst')
      echo "$n" > "$guardado.$$" && mv "$guardado.$$" "$guardado"
    ) > /dev/null 2>&1 < /dev/null &
  fi
}

# uma linha por problema; sem problema, nao imprime nada
listar_alertas() {
  local p l n
  p=$(df -P / | awk 'NR == 2 { print $5 + 0 }')
  [ "$p" -ge 85 ] && echo "disco do Linux em ${p}%"
  # o disco da instancia e um arquivo no C: do Windows; se ele encher, o Linux para
  read -r p l <<< "$(df -P /mnt/c 2>/dev/null | awk 'NR == 2 { print $5 + 0, int($4 / 1048576) }')"
  [ "${p:-0}" -ge 90 ] && echo "C: do Windows em ${p}%, ${l} GB livres"
  p=$(free | awk '/^Mem/ { printf "%d", ($2 - $7) * 100 / $2 }')
  [ "$p" -ge 85 ] && echo "memória em ${p}%"
  n=$(systemctl --failed --no-legend --plain 2>/dev/null | awk '$1 !~ /^getty@/ { print $1 }' | paste -sd' ')
  [ -n "$n" ] && echo "serviço com falha: $n"
  n=$(atualizacoes)
  [ "${n:-0}" -gt 0 ] && echo "$n atualizações pendentes (sudo apt upgrade)"
  [ -e /run/reboot-required ] && echo 'reinício pendente (wsl --shutdown no Windows)'
}

if [ "$WINDOWS" = 1 ]; then
  AMBIENTE=Windows
elif grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
  AMBIENTE=WSL
else
  AMBIENTE=VPS
fi

# ---- apoio do Windows que roda em paralelo ----
ler_gpu() {
  command -v nvidia-smi > /dev/null 2>&1 || return
  nvidia-smi --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -1 | tr -d '\r'
}

# versao COMANDO ROTULO : "git 2.53.0"; nada se o comando nao existir
versao_de() {
  local v
  v=$("$1" --version 2>/dev/null) || return
  v=${v%%$'\n'*}; v=${v%$'\r'}; v=${v##* }; v=${v#v}; v=${v%%.windows*}
  [[ $v =~ ^[0-9] ]] && echo "$1 $v"
}

# ---- primeira medicao ----
# CPU e rede sao medidas aqui e de novo no fim. O que e lento (Docker, GPU, versoes) corre em paralelo.
INICIO=${EPOCHREALTIME/[.,]/}
read -r t0 i0 <<< "$(snap_cpu)"
if [ "$WINDOWS" = 1 ]; then
  exec {fd_rede}< <(snap_net_win) {fd_gpu}< <(ler_gpu) {fd_git}< <(versao_de git) {fd_node}< <(versao_de node) {fd_python}< <(versao_de python)
else
  net0=$(< /proc/net/dev)
fi
if [ -n "$TEMA" ]; then
  exec {fd_serv}< <(listar_servicos) {fd_alerta}< <(listar_alertas)
fi

# ---- cabecalho ----
sep=''
for ((i = 0; i < 56; i++)); do sep+="─"; done
case "$TEMA" in
  matrix) cabecalho="Operador: ${USER:-$(id -un)}" ;;
  batcave) cabecalho='Batcomputador online' ;;
  *) cabecalho="$AMBIENTE - Adriano Santos Treinamentos" ;;
esac
printf '%s%s%s\n' "$TITULO" "$cabecalho" "$R"
printf '%s%s%s\n' "$ROTULO" "$sep" "$R"

# ---- dados estaticos ----
if [ "$WINDOWS" = 1 ]; then
  build=$(uname -s); build=${build##*-}
  if [ "$build" -ge 22000 ] 2>/dev/null; then versao=11; else versao=10; fi
  linha "Usuário"   "${USERNAME:-${USER:-$(id -un)}}@$(hostname)"
  fuso=$(date '+%z')   # %Z vem vazio no Git Bash; usa o deslocamento (-0300 -> UTC-03:00)
  linha "Data"      "$(date '+%d/%m/%Y  %H:%M:%S') (UTC${fuso:0:3}:${fuso:3:2})"
  linha "Uptime"    "$(duracao "$(cut -d' ' -f1 /proc/uptime)")"
  linha "Sistema"   "Windows $versao (build $build)"
  linha "Diretório" "$(cygpath -w "$PWD" 2>/dev/null || echo "$PWD")"
  echo

  while read -r d p total usado livre; do
    aviso=""
    [ "$p" -ge 90 ] && aviso="  ${ERRO}⚠${R}"
    linha "Disco $d" "$(barra "$p") ${p}%  ${usado} de ${total}, ${livre} livres${aviso}"
  done <<< "$(listar_discos)"

  read -r m_total m_livre <<< "$(awk '/^MemTotal/ { t = $2 } /^MemFree/ { f = $2 } END { print t, f }' /proc/meminfo)"
  m_pct=$(( (m_total - m_livre) * 100 / m_total ))
  linha "RAM" "$(barra "$m_pct") ${m_pct}%  $(gib $((m_total - m_livre))) de $(gib "$m_total"), $(gib "$m_livre") livres"
else
  sistema=$( . /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-$(uname -s)}" )
  linha "Usuário"   "${USER:-$(id -un)}@$(hostname)"
  linha "Data"      "$(date '+%d/%m/%Y  %H:%M:%S (%Z)')"
  linha "Uptime"    "$(uptime -p | sed 's/^up //')"
  linha "Sistema"   "$sistema"
  linha "Kernel"    "$(uname -r)"
  linha "Diretório" "$PWD"
  echo

  read -r d_total d_usado d_livre d_pct _ <<< "$(df -hP / | awk 'NR == 2 { print $2, $3, $4, $5 }')"
  linha "Disco (/)" "$(barra "${d_pct%\%}") ${d_pct}  ${d_usado} de ${d_total}, ${d_livre} livres"

  read -r m_total m_usado m_disp <<< "$(free -h --si | awk '/^Mem/ { print $2, $3, $7 }')"
  m_pct=$(free -b | awk '/^Mem/ { printf "%d", $3 * 100 / $2 }')
  linha "RAM" "$(barra "$m_pct") ${m_pct}%  ${m_usado} de ${m_total}, ${m_disp} disponíveis"
fi

# ---- segunda medicao ----
passou() { local agora=${EPOCHREALTIME/[.,]/}; ms=$(( (${agora:-0} - ${INICIO:-0}) / 1000 )); }
passou
[ "$WINDOWS" = 1 ] && read -r rx0 tx0 <&"$fd_rede"      # so agora: esperar antes atrasaria o cabecalho
if [ "$ms" -lt "$JANELA_MS" ]; then
  printf -v falta '0.%03d' $((JANELA_MS - ms > 999 ? 999 : JANELA_MS - ms))
  sleep "$falta"
fi
read -r t1 i1 <<< "$(snap_cpu)"
if [ "$WINDOWS" = 1 ]; then
  read -r rx1 tx1 <<< "$(snap_net_win)"
else
  net1=$(< /proc/net/dev)
fi
passou
[ "$ms" -gt 0 ] || ms=$JANELA_MS

dt=$((t1 - t0)); di=$((i1 - i0))
if [ "$dt" -gt 0 ]; then cpu_pct=$(( (100 * (dt - di) + dt / 2) / dt )); else cpu_pct=0; fi
linha "CPU" "$(barra "$cpu_pct") ${cpu_pct}%"

if [ "$WINDOWS" = 1 ]; then
  # GPU NVIDIA (opcional)
  IFS=, read -r g_nome g_uso g_temp g_mem g_memt <&"$fd_gpu"
  if [ -n "$g_uso" ]; then
    g_nome=${g_nome# }; g_nome=${g_nome#NVIDIA }; g_nome=${g_nome#GeForce }
    g_uso=${g_uso// /}; g_temp=${g_temp// /}; g_mem=${g_mem// /}; g_memt=${g_memt// /}
    linha "GPU" "$(barra "$g_uso") ${g_uso}%  ${g_temp}°C  ${g_nome}, $(gib $((g_mem * 1024))) de $(gib $((g_memt * 1024))) de VRAM"
  fi

  # rede: bytes totais de todas as interfaces (netstat -e)
  if [ -n "$rx0" ] && [ -n "$rx1" ]; then
    linha "Rede" "$(printf '%-7s %s↓%s %10s   %s↑%s %10s' "todas" "$SETA" "$R" "$(taxa $(((rx1 - rx0) * 1000 / ms)))" "$SETA" "$R" "$(taxa $(((tx1 - tx0) * 1000 / ms)))")"
  else
    linha "Rede" "(indisponível)"
  fi

  # ferramentas de desenvolvimento (so as que existirem)
  txt="bash ${BASH_VERSION%%(*}"
  for f in "$fd_git" "$fd_node" "$fd_python"; do
    IFS= read -r v <&"$f" && txt+="  ·  $v"
  done
  linha "Ferramentas" "$txt"
else
  # so interfaces "de verdade": ignora lo, docker, veth, bridges e afins
  rede=$(awk -v j="$ms" '
    { sub(/:/, " ") }
    $1 ~ /^(lo|veth|br-|docker|virbr|cni|flannel|tunl|sit|ifb)/ { next }
    $2 !~ /^[0-9]+$/ { next }
    FNR == NR { rx0[$1] = $2; tx0[$1] = $10; next }
    ($1 in rx0) { printf "%s %.0f %.0f\n", $1, ($2 - rx0[$1]) * 1000 / j, ($10 - tx0[$1]) * 1000 / j }
  ' <(printf '%s\n' "$net0") <(printf '%s\n' "$net1"))

  if [ -n "$rede" ]; then
    rot="Rede"
    while read -r ifc rx tx; do
      linha "$rot" "$(printf '%-7s %s↓%s %10s   %s↑%s %10s' "$ifc" "$SETA" "$R" "$(taxa "$rx")" "$SETA" "$R" "$(taxa "$tx")")"
      rot=""
    done <<< "$rede"
  else
    linha "Rede" "(nenhuma interface ativa)"
  fi
fi
if [ -n "$TEMA" ]; then
  mostrar_servicos <&"$fd_serv"
  while IFS= read -r a; do
    linha 'Alerta' "${AVISO}⚠ $a${R}"
  done <&"$fd_alerta"
fi
echo
