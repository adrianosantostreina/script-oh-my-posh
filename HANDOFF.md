# Handoff — script-oh-my-posh

Última atualização: 17/12/2026. Este arquivo descreve **onde estamos e o que falta**; o que mudou está nos commits e no README.

## Onde paramos

Personalização completa de terminais do Adriano, publicada até a release **v1.5.0** (`master` sincronizada com o `origin` no commit `91f65dd`): temas Oh My Posh `adriano` e `adriano-compact`, banner `scripts/info.sh` (WSL, VPS, Git Bash, PowerShell, CMD), backup do Windows Terminal, painel lateral `scripts/painel.sh` (Git Bash) e tmux com barra de status (Ubuntu e VPS). O usuário testou e aprovou: temas, banner nos três shells do Windows e painel (primeira ação). Ficou sem ver ao vivo, de minha parte: a ação "tela cheia" do painel e as larguras 20% / 11%, que são estimativas.

**O repositório só guarda o código.** O que está *instalado* em cada máquina (abaixo) não vem do `git pull`; se mudar um script, é preciso reinstalar nos destinos.

**16/12/2026:** os Ubuntu 22 e 24.04 foram migrados para duas instâncias 26.04, `Ubuntu-26-Matrix` (usuário `neo`) e `Ubuntu-26-Batcave` (usuário `batman`). Tema, banner e tmux foram junto e abrem certo. O `settings.json` do Windows Terminal ganhou os dois perfis, com as cores do 22 e do 24, e o `Hermes-Ensaio` saiu. Detalhes da migração no `HANDOFF.md` do projeto `ASA-WSL` (fora deste repositório).

No mesmo dia entrou a abertura por instância (`scripts/abertura.sh`, instalada como **cópia** em `~/scripts/` da Matrix e da Batcave e chamada no `~/.profile` antes do `info.sh`): chuva de código na Matrix (aprovada pelo Adriano) e morcego em aço com relâmpago na Batcave, a partir do logo que ele enviou.

Em 17/12/2026: frase sorteada, banner no tema, painel de serviços, alertas e os comandos `matrix` e `batsinal`. A névoa em volta do morcego foi retirada porque o Adriano não gostou. O banner ficou mais rápido (Linux de 2,2 s para 0,3 s; Git Bash de 2,4 s para ~1 s). A VPS ainda tem a cópia antiga do `info.sh`. O Adriano aprovou o morcego em aço (padrão) e gostou também do vermelho e do bronze (`BATMAN_COR`).

Ainda em 17/12/2026, o Ubuntu 22 e o 24.04 antigos foram removidos do WSL, e os perfis deles saíram do Windows Terminal e da cópia em `windows-terminal/`. A VPS passou para `Ctrl+Shift+8`. Os esquemas de cor `Ubuntu 22` e `Ubuntu 24` ficaram no arquivo para poder voltar às cores antigas.

## Onde cada coisa está instalada (estado fora do repositório)

| Local | O que tem |
|---|---|
| Windows, `$PROFILE` do PowerShell (`WindowsPowerShell`) | bloco do Oh My Posh (tema por ambiente) + chamada do `info.sh` via `bash.exe` do Git |
| Windows, `~/.bashrc` (Git Bash) | bloco do Oh My Posh + chamada do `info.sh` (flag `INFO_BANNER_FEITO`: uma vez por terminal) |
| Windows Terminal `settings.json` | cópia no repo em `windows-terminal/`; ícones do Ubuntu em `LocalState\icons` (**não** estão no repo, são da Canonical; README ensina a copiar); perfil CMD roda o banner via `commandline` |
| `~/.ssh/config` (Windows) | alias `vps` com chave sem passphrase. **Não vai para o repo** (tem o IP; repo é público) |
| WSL Ubuntu-26-Matrix | `~/.bashrc` e `~/.zshrc` (zsh usa `quick-term` como tema completo), `~/.profile` já chamava `~/scripts/info.sh` (linha do autor), `~/scripts/info.sh` e `tmux-status.sh` (**cópias**), `~/.tmux.conf` |
| WSL Ubuntu-26-Batcave | `~/.bashrc`, chamada do banner no `~/.profile`, `~/scripts/info.sh` e `tmux-status.sh` (**cópias**), `~/.tmux.conf` |
| VPS Hostinger (acesso: skill `vps-hostinger`, alias `ssh vps`) | clone em `~/script-oh-my-posh` (atualiza com `git pull`), bloco de largura no `~/.bashrc` (`snippets/oh-my-posh-servidor.sh`), chamada do banner no `~/.profile`, `~/scripts/info.sh` e `tmux-status.sh` (cópias), tmux 3.1c instalado (+ `libevent`), `~/.tmux.conf` |

Windows chama o `info.sh` **direto do repo** (`D:\6. Meus Projetos Pessoais\script-oh-my-posh`); Ubuntu/VPS usam **cópias** — redeploy com `bash -c 'cat > ~/scripts/info.sh' < arquivo` (conferir hash com `md5sum`).

## Decisões e por quê

- **Tema por ambiente:** completo só no Windows Terminal (`WT_SESSION` e `TERM_PROGRAM` fora de `vscode`/`Orca`, sem `TERMINAL_EMULATOR`); qualquer outro vira compacto. Motivo: a tela das IDEs é pequena e o bloco à direita quebrava linha. Pelo SSH essas variáveis não chegam, então a VPS decide por **largura (130 colunas)**.
- **Compacto:** `usuario\..\pasta\ branch *`, sem blocos de fundo, só letras coloridas, paleta Night Owl. Em sessão SSH mostra o host (amarelo) para não rodar comando na máquina errada.
- **Banner único:** um `info.sh` que reconhece Linux e Windows. PowerShell e CMD o chamam pelo `bash.exe` em vez de ter versão nativa (CIM custa ~1,8 s e duplicaria código). CMD fica no `commandline` do perfil do Windows Terminal; **não** usar `AutoRun` do registro (roda em todo `cmd /c`).
- **"93% de transparência"** = campo `opacity: 93` do Windows Terminal (100 = sólido).
- **Cores por perfil (Windows Terminal):** Ubuntu 22 rosa-escuro `#2A0A20`, Ubuntu 24 azul-noite `#011627`, PowerShell azul `#153369`, CMD carvão `#0C0C0C` (âmbar foi rejeitado: "ficou zuado"), VPS vermelho-escuro `#2E0B0B` (vermelho de propósito: produção). Em 16/12/2026 a Matrix passou para verde-escuro `#03150A` e a Batcave para preto `#0D0D0F`; as cores anteriores eram as do Ubuntu 22 e do 24, e o README ensina a voltar.
- **Painel lateral:** o Windows Terminal só aceita largura em **porcentagem** (`splitPane.size`; `resizePane` só move a divisória um passo). Por isso duas ações (20% janela normal, `Ctrl+Alt+G`; 11% tela cheia, `Ctrl+Alt+Shift+G`) e o `painel.sh` se adapta à largura que tiver.
- **Banner do Windows:** `MemFree` do `/proc/meminfo` (o Windows não expõe "disponível"), então a RAM parece mais cheia que no Gerenciador de Tarefas. Em IDE só uma linha; completo só no Windows Terminal.
- **Ícones:** só carregam via `ms-appdata:///local/icons/...`; arquivo numa pasta do usuário (`.terminal-icons`) o Windows Terminal não leu.

## Pendências e próximo passo

1. **Retomada (usuário volta amanhã):** perguntar se o painel (20% / 11%) ficou bom nos dois tamanhos de janela e se o tmux agradou.
2. **Opcional, ainda não decidido:** fazer o tmux abrir sozinho no Ubuntu e/ou na VPS (`tmux new -A -s main` no `.profile`). O usuário não pediu; foi só oferecido. Recomendado só para a VPS (sessão sobrevive a queda de conexão).

## Armadilhas

- **`wsl.exe -- bash -c '...'` expande `$VAR` e perde aspas.** Passe conteúdo por stdin (`bash -s < arquivo`, `cat > destino < arquivo`). Uma vez um `install "$0"` copiou o executável do `bash` por cima do `info.sh` (corrigido; conferir sempre o tamanho/hash depois de instalar).
- Git Bash converte argumentos que começam com `/` (ex.: `tasklist /FO` vira caminho): usar `//FO`. Já `MSYS_NO_PATHCONV=1` quebra programas nativos do Windows que recebem caminho `/d/...`.
- `date +%Z` vem vazio no Git Bash: usar `%z`.
- `oh-my-posh init pwsh` imprime caminho `/c/Users/...` quando o ambiente herdado é do Git Bash (MSYS). É **artefato do ambiente de teste**; no PowerShell real funciona (o `atomic` stock falha igual). Não "corrigir".
- As teclas `Ctrl+Shift+1` a `9` seguem a ordem de `profiles.list`: incluir ou remover um perfil visível muda os números seguintes.
- O Windows Terminal **reescreve o `settings.json`** (chaves em ordem alfabética) e o usuário também edita pela interface: reler o arquivo antes de editar.
- Repo é **público**: nunca commitar IP, `~/.ssh/config`, chaves nem tokens (há varredura antes de cada commit). Ícones da Canonical também ficam de fora.
- No tmux, com mouse ligado, copiar no Windows Terminal exige `Shift` ao arrastar.
- PowerShell aberto *dentro* do Git Bash repete o banner (não herda `INFO_BANNER_FEITO`); conhecido e aceito.

## Como rodar e validar

```bash
bash scripts/info.sh -f                       # banner (use -f fora de terminal)
PAINEL_LARGURA=34 bash scripts/painel.sh -1   # painel uma vez, na largura 34 (só Git Bash)
oh-my-posh print primary --config themes/adriano-compact.omp.json --shell bash --plain --pwd "$PWD"
SSH_CONNECTION=x oh-my-posh print primary --config themes/adriano-compact.omp.json --shell bash --plain --pwd "$PWD"   # mostra o host
tmux -L teste -f tmux/tmux.conf start-server \; show -g status-position   # conferir sintaxe do tmux
```

Windows Terminal: `Get-Content settings.json -Raw | ConvertFrom-Json` valida o JSON; abrir as abas para ver o resultado (não dá para testar por script).

## Branch e sincronização

`master` sincronizada com `origin/master`. Última release: **v1.5.0** (anteriores v1.0.0 a v1.4.0).

O repositório `Claude Code Right Panel`, onde a sessão foi aberta, **não foi tocado** nesta sessão (as alterações pendentes dele já existiam no início).
