# macdev — Brewfile
# Instalar / actualizar:  brew bundle --file=Brewfile
# Ver o que falta:        brew bundle check --file=Brewfile --verbose

# ─── Base ────────────────────────────────────────────────────────────────
brew "git"
brew "gh"
brew "openssh"
brew "curl"
brew "wget"
brew "rsync"
brew "jq"
brew "yq"

# ─── Linguagens ──────────────────────────────────────────────────────────
brew "go"
brew "uv"              # versões de Python + venvs + pip rápido
brew "node"
brew "mise"            # gestor de versões genérico (opcional: node, go, java…)
# Rust: instalar com rustup (ver docs/02-linguagens.md), não pelo brew

# ─── Bases de dados ──────────────────────────────────────────────────────
brew "postgresql@16"   # cliente psql + servidor para o Odoo nativo
brew "libpq"

# ─── CLI GNU (mesma experiência do Linux) ────────────────────────────────
brew "coreutils"       # ls, cp, mv, date, stat, readlink -f, sha256sum…
brew "findutils"       # find, xargs, locate
brew "gnu-sed"
brew "gawk"
brew "grep"            # GNU grep com -P (PCRE)
brew "gnu-tar"
brew "gnu-which"
brew "gnu-getopt"
brew "diffutils"
brew "make"            # GNU make 4.x (o do macOS é 3.81)
brew "bash"            # bash 5 (o do macOS é 3.2)
brew "less"
brew "watch"
brew "tree"
brew "pstree"
brew "iproute2mac"     # comando `ip` ao estilo Linux
brew "util-linux"      # keg-only: setsid, lscpu… (não entra no PATH por defeito)

# ─── CLI moderna / produtividade ─────────────────────────────────────────
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "starship"        # prompt
brew "fzf"             # pesquisa difusa (Ctrl-R, Ctrl-T, Alt-C)
brew "zoxide"          # cd inteligente: z <pasta>
brew "ripgrep"         # rg
brew "fd"
brew "bat"
brew "eza"             # ls moderno
brew "git-delta"       # diffs legíveis
brew "lazygit"
brew "tmux"
brew "neovim"
brew "btop"
brew "htop"
brew "direnv"
brew "tlrc"            # tldr: exemplos práticos de comandos
brew "httpie"
brew "shellcheck"
brew "atuin"           # histórico da shell pesquisável (opcional)

# ─── Contentores ─────────────────────────────────────────────────────────
cask "docker-desktop"
brew "podman"
cask "podman-desktop"

# ─── LLM local ───────────────────────────────────────────────────────────
cask "ollama-app"

# ─── Apps ────────────────────────────────────────────────────────────────
cask "visual-studio-code"
cask "ghostty"         # terminal (alternativa: iterm2)
cask "rectangle"       # gestão de janelas por teclado
cask "raycast"         # lançador (substitui o Spotlight)
cask "font-jetbrains-mono-nerd-font"
