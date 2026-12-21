# 02 — Languages

[Português](../02-linguagens.md) · **English**

## Go

```bash
brew install go
echo 'export PATH="$HOME/go/bin:$PATH"' >> ~/.zshrc
go install golang.org/x/tools/gopls@latest          # language server
go install github.com/go-delve/delve/cmd/dlv@latest # debugger
```

Binaries from `go install` go to `~/go/bin`. Modules live in `~/go/pkg/mod`
(clean with `go clean -modcache`).

## Python — with `uv`

Don't use the system `python3` (Apple's 3.9) or `sudo pip`. [uv](https://docs.astral.sh/uv/)
installs Python versions, creates venvs and installs packages, all in one binary and much faster than pip.

```bash
brew install uv
uv python install 3.12 3.15      # several versions side by side
uv python list --only-installed
```

### New project

```bash
uv init my-project && cd my-project
uv add requests                  # writes pyproject.toml and uv.lock
uv run python main.py            # runs inside the project's venv
```

### Existing project with requirements.txt

```bash
uv venv -p 3.12
source .venv/bin/activate
uv pip install -r requirements.txt
```

### Global tools (like pipx)

```bash
uv tool install ruff
uv tool install ipython
```

They go to `~/.local/bin`, each in its own isolated venv.

## Rust — with `rustup`

Install through rustup, not brew: rustup manages toolchains (stable, nightly), targets and components.

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup component add clippy rustfmt rust-analyzer
rustup target add x86_64-apple-darwin     # if you need to build for Intel
```

Useful tools:

```bash
cargo install cargo-watch cargo-edit cargo-nextest
```

Update with `rustup update`.

## Node

The `node` in the Brewfile is enough for tooling (Odoo's rtlcss, LSPs, etc.).
If you need several versions per project, use `mise`:

```bash
mise use node@22       # writes .mise.toml in the project
mise use -g node@lts   # global version
```

And add to `~/.zshrc`: `eval "$(mise activate zsh)"` (the bundled [zshrc](../../dotfiles/zshrc) already does).

## VS Code — recommended extensions

```bash
code --install-extension golang.go
code --install-extension ms-python.python
code --install-extension charliermarsh.ruff
code --install-extension rust-lang.rust-analyzer
code --install-extension ms-azuretools.vscode-docker
```
