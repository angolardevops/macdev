#!/usr/bin/env bash
# macdev — mostra o que está instalado e se os serviços respondem.
# Sai com código 1 se faltar alguma coisa essencial.

set -uo pipefail

for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [[ -x $b ]] && eval "$("$b" shellenv)" && break
done
export PATH="$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH"

fail=0
row() { printf '  %-14s %s\n' "$1" "$2"; }
check() {   # check <nome> <comando...>
  local name=$1; shift
  local out
  if out=$("$@" 2>/dev/null | head -1) && [[ -n $out ]]; then
    row "$name" "$out"
  else
    row "$name" "✗ em falta"; fail=1
  fi
}

echo "Sistema"
row macOS "$(sw_vers -productVersion) ($(uname -m)), $(( $(sysctl -n hw.memsize) / 1073741824 )) GB RAM"

echo; echo "Linguagens"
check go      go version
check python  sh -c "uv python list --only-installed | awk '{print \$1}' | sort -u | paste -sd' ' -"
check uv      uv --version
check rustc   rustc --version
check cargo   cargo --version
check node    node --version

echo; echo "CLI GNU"
check coreutils "$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin/ls" --version
check sed       "$HOMEBREW_PREFIX/opt/gnu-sed/libexec/gnubin/sed" --version
check grep      "$HOMEBREW_PREFIX/opt/grep/libexec/gnubin/grep" --version
check make      "$HOMEBREW_PREFIX/opt/make/libexec/gnubin/make" --version
check bash      "$HOMEBREW_PREFIX/bin/bash" --version
# whence -p ignora aliases (o zshrc faz ls → eza) e mostra o binário que o PATH escolhe
if [[ "$(zsh -ic 'whence -p sed' 2>/dev/null)" == *gnubin* ]]; then
  row "PATH" "GNU à frente na shell interactiva"
else
  row "PATH" "! BSD à frente — liga dotfiles/zshrc (./scripts/install.sh --dotfiles)"
fi

echo; echo "Contentores"
check docker  docker --version
if docker info >/dev/null 2>&1; then
  row "  engine" "$(docker info --format '{{.NCPU}} CPUs, {{.MemTotal}} bytes')"
  # O motor (Docker VMM) vê-se em Settings → General; ler o settings-store.json
  # faria o macOS pedir autorização para aceder aos dados de outra app.
else
  row "  engine" "! Docker Desktop parado (open -a Docker)"
fi
check podman  podman --version
row "  machine" "$(podman machine list --format '{{.Name}} running={{.Running}} {{.CPUs}}cpu {{.Memory}}' 2>/dev/null | head -1)"

echo; echo "LLM"
check ollama  sh -c "ollama --version 2>&1 | grep -i 'version is'"
if curl -fs http://localhost:11434/api/version >/dev/null; then
  row "  api" "localhost:11434 a responder"
  row "  modelos" "$(ollama list 2>/dev/null | awk 'NR>1{print $1}' | paste -sd' ' -)"
else
  row "  api" "! não responde (open -a Ollama)"
fi

echo; echo "Odoo"
code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8069/web/database/selector || true)
if [[ $code == 200 ]]; then row "odoo" "http://localhost:8069 a responder"
else row "odoo" "parado (cd odoo && docker compose up -d)"; fi

echo
(( fail )) && echo "Falta alguma coisa: corre ./scripts/install.sh" || echo "Tudo OK."
exit $fail
