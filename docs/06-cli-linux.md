# 06 — Linha de comandos como no Linux

**Português** · [English](en/06-linux-cli.md)

O macOS vem com as ferramentas **BSD** (e algumas muito antigas: bash 3.2, make 3.81).
Scripts e hábitos do Linux usam as versões **GNU**, que têm outras opções. A solução é instalar
as GNU com o Homebrew e pô-las à frente no PATH.

## 1. Instalar as ferramentas GNU

Já estão no [Brewfile](../Brewfile): `coreutils findutils gnu-sed gawk grep gnu-tar gnu-which
gnu-getopt diffutils make bash less watch tree iproute2mac`.

Por defeito, o Homebrew instala-as com prefixo `g` (`gsed`, `gls`, `gfind`…) para não
esconder as do sistema.

## 2. Usá-las com o nome normal

Cada fórmula tem uma pasta `libexec/gnubin` com os nomes sem `g`. O [dotfiles/zshrc](../dotfiles/zshrc)
põe-nas à frente no PATH:

```zsh
for pkg in coreutils findutils gnu-sed gawk grep gnu-tar gnu-which make; do
  d="$HOMEBREW_PREFIX/opt/$pkg/libexec/gnubin"
  [[ -d $d ]] && path=("$d" $path)
done
path=("$HOMEBREW_PREFIX/opt/gnu-getopt/bin" $path)
```

Confirma (o `whence -p` ignora aliases, como o `ls → eza`):

```bash
whence -p sed              # …/gnu-sed/libexec/gnubin/sed
sed --version | head -1    # sed (GNU sed) 4.x
make --version | head -1   # GNU Make 4.x
```

**Porque no `.zshrc` e não no `.zprofile`?** O `.zshrc` só é lido por shells interactivas.
Os scripts do sistema e as apps continuam a ver as ferramentas BSD, que é o que esperam.

Para voltar à versão BSD num caso pontual: `/bin/ls`, `/usr/bin/sed`, `/usr/bin/find`.

## 3. Bash 5 para scripts

```bash
brew install bash
# nos scripts usa:
#!/usr/bin/env bash
```

Com o Homebrew à frente no PATH, `env bash` encontra o bash 5. A shell interactiva continua a ser o zsh.

## Diferenças que mais apanham

| Tarefa | Linux (GNU) | macOS (BSD) sem gnubin |
|---|---|---|
| Editar ficheiro no sítio | `sed -i 's/a/b/' f` | `sed -i '' 's/a/b/' f` |
| Caminho absoluto | `readlink -f x` | `realpath x` (ou GNU) |
| Data relativa | `date -d '1 day ago'` | `date -v-1d` |
| Tamanho de ficheiro | `stat -c %s f` | `stat -f %z f` |
| Regex Perl | `grep -P` | não existe (usa `rg`) |
| Ver portas | `ss -tlnp` | `lsof -iTCP -sTCP:LISTEN -nP` |
| IP | `ip a` | `ifconfig` (ou `ip` do iproute2mac) |
| Processos por porta | `fuser 8069/tcp` | `lsof -i :8069` |
| Pacotes | `apt install` | `brew install` |
| Serviços | `systemctl start x` | `brew services start x` / `launchctl` |
| Logs do sistema | `journalctl -f` | `log stream --level info` |
| Copiar para clipboard | `xclip` | `pbcopy` / `pbpaste` |
| Abrir ficheiro/URL | `xdg-open x` | `open x` |
| Info de CPU | `lscpu`, `nproc` | `sysctl -n machdep.cpu.brand_string`, `nproc` (GNU) |
| Memória | `free -h` | `vm_stat`, `top -l 1 \| head` ou `btop` |
| DNS cache | `resolvectl flush-caches` | `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder` |

## Ferramentas específicas do macOS que vale a pena conhecer

| Comando | Para quê |
|---|---|
| `open .` | abrir a pasta no Finder |
| `pbcopy < f` / `pbpaste > f` | clipboard |
| `caffeinate -i cmd` | impedir que o Mac adormeça enquanto o comando corre |
| `mdfind nome` | pesquisa do Spotlight na CLI |
| `say "terminou"` | aviso sonoro no fim de um comando longo |
| `pmset -g batt` | estado da bateria |
| `networkQuality` | teste de velocidade da rede |
| `defaults read/write` | preferências das apps (ver [08](08-macos-defaults.md)) |
| `softwareupdate -l` | actualizações do macOS |

## Equivalentes modernos (funcionam igual em Linux)

| Clássico | Moderno | Porquê |
|---|---|---|
| `grep -r` | `rg` | muito mais rápido, respeita `.gitignore` |
| `find` | `fd` | sintaxe simples |
| `cat` | `bat` | realce de sintaxe |
| `ls` | `eza -la --git` | ícones e estado git |
| `cd` | `z` (zoxide) | salta para pastas que já visitaste |
| `top` | `btop` | |
| `man` | `tldr` | exemplos práticos |
| `diff` | `delta` | diffs lado a lado |

O [dotfiles/zshrc](../dotfiles/zshrc) tem aliases para estes, sem substituir os comandos originais
nos scripts.
