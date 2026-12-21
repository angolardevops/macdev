# 02 — Linguagens

**Português** · [English](en/02-languages.md)

## Go

```bash
brew install go
echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.zshrc
go install golang.org/x/tools/gopls@latest          # language server
go install github.com/go-delve/delve/cmd/dlv@latest # debugger
```

Os binários de `go install` vão para `~/go/bin`. Os módulos ficam em `~/go/pkg/mod`
(limpar com `go clean -modcache`).

## Python — com `uv`

Não uses o `python3` do sistema (é o 3.9 da Apple) nem `sudo pip`. O [uv](https://docs.astral.sh/uv/)
instala versões de Python, cria venvs e instala pacotes, tudo num só binário e muito mais rápido do que o pip.

```bash
brew install uv
uv python install 3.12 3.15      # várias versões lado a lado
uv python list --only-installed
```

### Projeto novo

```bash
uv init meu-projeto && cd meu-projeto
uv add requests                  # escreve no pyproject.toml e no uv.lock
uv run python main.py            # corre dentro do venv do projeto
```

### Projeto existente com requirements.txt

```bash
uv venv -p 3.12
source .venv/bin/activate
uv pip install -r requirements.txt
```

### Ferramentas globais (como o pipx)

```bash
uv tool install ruff
uv tool install ipython
```

Ficam em `~/.local/bin`, cada uma no seu venv isolado.

## Rust — com `rustup`

Instala pelo rustup, não pelo brew: o rustup gere toolchains (stable, nightly), targets e componentes.

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup component add clippy rustfmt rust-analyzer
rustup target add x86_64-apple-darwin     # se precisares de compilar para Intel
```

Ferramentas úteis:

```bash
cargo install cargo-watch cargo-edit cargo-nextest
```

Actualizar: `rustup update`.

## Node

O `node` do Brewfile chega para ferramentas (rtlcss do Odoo, LSPs, etc.).
Se precisares de várias versões por projeto, usa o `mise`:

```bash
mise use node@22       # escreve .mise.toml no projeto
mise use -g node@lts   # versão global
```

E acrescenta ao `~/.zshrc`: `eval "$(mise activate zsh)"` (o [zshrc](../dotfiles/zshrc) deste repositório já o faz).

## VS Code — extensões recomendadas

```bash
code --install-extension golang.go
code --install-extension ms-python.python
code --install-extension charliermarsh.ruff
code --install-extension rust-lang.rust-analyzer
code --install-extension ms-azuretools.vscode-docker
```
