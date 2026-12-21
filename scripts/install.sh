#!/usr/bin/env bash
# macdev — instalação idempotente do ambiente de desenvolvimento.
#
#   ./scripts/install.sh               Homebrew + Brewfile + linguagens + Podman
#   ./scripts/install.sh --dotfiles    também liga os dotfiles (com backup)
#   ./scripts/install.sh --models      também descarrega modelos do Ollama
#   ./scripts/install.sh --vscode      também instala extensões e definições do VS Code
#   ./scripts/install.sh --help
#
# Pode correr-se várias vezes: cada passo verifica primeiro se já está feito.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WITH_DOTFILES=0
WITH_MODELS=0
WITH_VSCODE=0
PYTHON_VERSIONS=(3.12 3.15)
OLLAMA_MODELS=(llama3.1:8b qwen2.5-coder:14b qwen2.5-coder:1.5b-base nomic-embed-text)

for arg in "$@"; do
  case "$arg" in
    --dotfiles) WITH_DOTFILES=1 ;;
    --models)   WITH_MODELS=1 ;;
    --vscode)   WITH_VSCODE=1 ;;
    -h|--help)  sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "opção desconhecida: $arg" >&2; exit 2 ;;
  esac
done

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '    \033[33m!\033[0m %s\n' "$*"; }

[[ "$(uname -s)" == Darwin ]] || { echo "Este script é para macOS." >&2; exit 1; }

# ─── 1. Xcode Command Line Tools ─────────────────────────────────────────
step "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  ok "já instaladas ($(xcode-select -p))"
else
  xcode-select --install || true
  echo "Conclui a instalação na janela que abriu e corre este script outra vez."
  exit 1
fi

# ─── 2. Homebrew ─────────────────────────────────────────────────────────
step "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [[ -x $b ]] && eval "$("$b" shellenv)" && break
  done
fi
if command -v brew >/dev/null 2>&1; then
  ok "$(brew --version | head -1)"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
  grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null ||
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi

# ─── 3. Brewfile ─────────────────────────────────────────────────────────
step "Pacotes do Brewfile (pode pedir a password de administrador)"
if brew bundle check --file="$ROOT/Brewfile" >/dev/null 2>&1; then
  ok "tudo instalado"
else
  # Uma transferência falhada (rede lenta) não deve impedir o resto da instalação.
  if ! brew bundle --file="$ROOT/Brewfile"; then
    warn "alguns pacotes falharam — vê-os com: brew bundle check --file=$ROOT/Brewfile --verbose"
    warn "e corre este script outra vez no fim"
  fi
fi

# ─── 4. Linguagens ───────────────────────────────────────────────────────
step "Python (uv)"
for v in "${PYTHON_VERSIONS[@]}"; do
  if uv python find "$v" >/dev/null 2>&1; then ok "Python $v"; else uv python install "$v"; fi
done

step "Go"
if [[ -x "$HOME/go/bin/gopls" ]]; then ok "gopls"; else go install golang.org/x/tools/gopls@latest; fi

step "Rust (rustup)"
if command -v rustup >/dev/null 2>&1 || [[ -x "$HOME/.cargo/bin/rustup" ]]; then
  export PATH="$HOME/.cargo/bin:$PATH"
  ok "$(rustc --version)"
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
  export PATH="$HOME/.cargo/bin:$PATH"
fi
rustup component add clippy rustfmt rust-analyzer >/dev/null 2>&1 && ok "clippy, rustfmt, rust-analyzer"

# ─── 5. Contentores ──────────────────────────────────────────────────────
step "Podman machine"
if podman machine inspect >/dev/null 2>&1; then
  ok "VM já existe"
else
  podman machine init --cpus 4 --memory 4096 --disk-size 60
fi
if [[ "$(podman machine list --format '{{.Running}}' 2>/dev/null)" == *true* ]]; then
  ok "VM a correr"
else
  podman machine start
fi

step "Docker Desktop"
# Não lemos ~/Library/Group Containers/group.com.docker: o macOS pediria autorização
# ("aceder a dados de outras apps") e o script ficava parado à espera do clique.
if docker info >/dev/null 2>&1; then
  ok "a correr — confirma o motor Docker VMM em Settings → General → Virtual Machine Options"
else
  warn "abre o Docker Desktop (open -a Docker), aceita os termos e escolhe Docker VMM"
fi

# ─── 6. Ollama ───────────────────────────────────────────────────────────
step "Ollama"
pgrep -xq Ollama || open -a Ollama || true
if (( WITH_MODELS )); then
  for _ in {1..20}; do curl -fs http://localhost:11434/api/version >/dev/null && break; sleep 1; done
  for m in "${OLLAMA_MODELS[@]}"; do ollama pull "$m"; done
else
  ok "app aberta (usa --models para descarregar: ${OLLAMA_MODELS[*]})"
fi

# ─── 7. VS Code (opcional) ───────────────────────────────────────────────
if (( WITH_VSCODE )); then
  step "VS Code"
  if ! command -v code >/dev/null 2>&1; then
    warn "comando 'code' não encontrado — instala o VS Code (brew install --cask visual-studio-code)"
  else
    installed=$(code --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]')
    while read -r ext; do
      ext=${ext%%#*}; ext=${ext//[[:space:]]/}
      [[ -z $ext ]] && continue
      # tr em vez de ${ext,,}: num Mac novo o script corre no bash 3.2 da Apple
      if grep -qxF "$(tr '[:upper:]' '[:lower:]' <<<"$ext")" <<<"$installed"; then
        ok "$ext"
      elif code --install-extension "$ext" >/dev/null 2>&1; then
        ok "$ext (instalada)"
      else
        warn "$ext falhou — tenta: code --install-extension $ext"
      fi
    done < "$ROOT/dotfiles/vscode/extensions.txt"

    user_dir="$HOME/Library/Application Support/Code/User"
    if [[ -f "$user_dir/settings.json" ]]; then
      ok "settings.json existente mantido (vê dotfiles/vscode/settings.json para ideias)"
    else
      mkdir -p "$user_dir"
      cp "$ROOT/dotfiles/vscode/settings.json" "$user_dir/settings.json"
      ok "settings.json copiado"
    fi

    # Continue: só substitui uma configuração inexistente ou ainda sem modelos
    # (a que a extensão cria ao arrancar tem "models: []"), sempre com backup.
    cont="$HOME/.continue/config.yaml"
    if [[ -f $cont ]] && ! grep -qE '^models:[[:space:]]*\[\][[:space:]]*$' "$cont"; then
      ok "Continue: configuração existente mantida (vê dotfiles/continue/config.yaml)"
    else
      mkdir -p "$HOME/.continue"
      [[ -f $cont ]] && cp -p "$cont" "$cont.backup.$(date +%Y%m%d%H%M%S)"
      cp "$ROOT/dotfiles/continue/config.yaml" "$cont"
      ok "Continue: qwen2.5-coder 14B (chat) + 1.5B (autocomplete) + nomic-embed-text"
    fi

    # Indexação do código (@codebase): a extensão cria um .continuerc.json com
    # {"disableIndexing": true}. Só esse ficheiro (ou nenhum) é substituído.
    rc="$HOME/.continue/.continuerc.json"
    if [[ ! -f $rc ]] || jq -e '. == {"disableIndexing": true}' "$rc" >/dev/null 2>&1; then
      [[ -f $rc ]] && cp -p "$rc" "$rc.backup.$(date +%Y%m%d%H%M%S)"
      cp "$ROOT/dotfiles/continue/continuerc.json" "$rc"
      ok "Continue: indexação do código ligada (recarrega a janela do VS Code)"
    else
      ok "Continue: .continuerc.json existente mantido"
    fi
  fi
fi

# ─── 8. Dotfiles (opcional) ──────────────────────────────────────────────
link() {   # link <origem no repo> <destino>
  local src="$ROOT/dotfiles/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L $dst && "$(readlink "$dst")" == "$src" ]]; then ok "$dst"; return; fi
  if [[ -e $dst || -L $dst ]]; then
    mv "$dst" "$dst.backup.$(date +%Y%m%d%H%M%S)"
    warn "backup de $dst"
  fi
  ln -s "$src" "$dst" && ok "$dst → $src"
}

if (( WITH_DOTFILES )); then
  step "Dotfiles"
  link zshrc            "$HOME/.zshrc"
  link tmux.conf        "$HOME/.tmux.conf"
  link starship.toml    "$HOME/.config/starship.toml"
  link gitignore_global "$HOME/.gitignore_global"
  if [[ ! -f $HOME/.gitconfig ]]; then
    cp "$ROOT/dotfiles/gitconfig" "$HOME/.gitconfig"
    warn "$HOME/.gitconfig criado a partir do exemplo — preenche [user]"
  else
    ok "$HOME/.gitconfig existente mantido (vê dotfiles/gitconfig para ideias)"
  fi
  echo "    Coisas só desta máquina vão para ~/.zshrc.local (não é versionado)."
fi

step "Concluído"
echo "    Abre um terminal novo e corre ./scripts/verify.sh"
