# macdev

[Português](README.md) · **English**

Set up an Apple Silicon Mac for **Go, Python, Rust, Odoo and local LLM** development,
with **Docker Desktop (Docker VMM)**, **Podman Desktop** and **Ollama**, and a command line
that behaves like **Linux** (GNU tools, a productive shell, tmux, fzf…).

Tested on macOS 26 (Tahoe), Apple Silicon, 24 GB RAM.

## Quick start

```bash
git clone https://github.com/angolardevops/macdev.git ~/macdev
cd ~/macdev
./scripts/install.sh              # Homebrew + Brewfile + languages + Podman
./scripts/install.sh --dotfiles   # optional: link the dotfiles (backs up yours first)
./scripts/install.sh --models     # optional: download the Ollama models
./scripts/install.sh --vscode     # optional: VS Code extensions and settings
./scripts/verify.sh               # check that everything is installed and running
```

`install.sh` is idempotent: you can run it as many times as you like. Steps that need you
(your administrator password, accepting the Docker Desktop terms) show up in the terminal.
If one package fails to download, the script warns you and carries on; run it again at the end.

## What gets installed

| Area | Tools |
|---|---|
| Languages | Go, Python via [`uv`](https://docs.astral.sh/uv/) (3.12 and 3.15), Rust via `rustup`, Node, `mise` |
| Containers | Docker Desktop with the **Docker VMM** engine, Podman + Podman Desktop |
| LLM | Ollama (native, Metal GPU), `llama3.1:8b`, `qwen2.5-coder:14b`, `qwen2.5-coder:1.5b-base`, `nomic-embed-text`; Continue in VS Code |
| Odoo | Odoo 20 + PostgreSQL 16 in Docker (`odoo/docker-compose.yml`) |
| Linux-like CLI | GNU coreutils, findutils, sed, grep, awk, tar, make, bash 5, getopt, `ip` |
| Modern CLI | starship, fzf, zoxide, ripgrep, fd, bat, eza, delta, lazygit, tmux, neovim, btop, direnv, tldr |
| Apps | VS Code, Ghostty, Rectangle, Raycast, JetBrains Mono Nerd Font |

Everything is listed in the [Brewfile](Brewfile).

## Guides

| Guide | Covers |
|---|---|
| [01 — Base](docs/en/01-base.md) | Xcode CLT, Homebrew, Git, SSH keys, `gh` |
| [02 — Languages](docs/en/02-languages.md) | Go, Python with `uv`, Rust with `rustup`, Node |
| [03 — Containers](docs/en/03-containers.md) | Docker Desktop with Docker VMM, Podman, running both side by side |
| [04 — Odoo](docs/en/04-odoo.md) | Odoo 20 in Docker (recommended) and native |
| [05 — LLM with Ollama](docs/en/05-llm-ollama.md) | models that fit in RAM, GPU check, API, configuration |
| [06 — Linux-like CLI](docs/en/06-linux-cli.md) | GNU tools first in `PATH`, BSD ↔ GNU differences table |
| [07 — Productivity](docs/en/07-productivity.md) | zsh, starship, fzf, zoxide, tmux, shortcuts, window management |
| [08 — macOS tweaks](docs/en/08-macos-defaults.md) | useful `defaults write` settings for developers |
| [09 — VS Code](docs/en/09-vscode.md) | extensions, settings, debugging (Go, Python, Rust, Odoo), Dev Containers, Ollama in the editor |
| [Troubleshooting](docs/en/troubleshooting.md) | common errors and fixes |

The Portuguese originals are in [`docs/`](docs); every guide links to its translation.

## Key decisions

- **GNU tools only in interactive shells.** `dotfiles/zshrc` puts the `gnubin` directories first
  in `PATH`, so `sed -i`, `readlink -f`, `date -d` and `grep -P` work as on Linux. macOS system
  scripts and apps don't read `.zshrc`, so they keep the BSD tools they expect.
- **Ollama runs natively, not in a container.** Containers on macOS cannot reach the Metal GPU.
  From a container, Ollama is at `http://host.docker.internal:11434` (Docker) or
  `http://host.containers.internal:11434` (Podman).
- **Docker VMM has no Rosetta.** amd64-only images run under QEMU (slow). `odoo:20.0` and
  `postgres:16` ship native arm64 images, so they are fine.
- **Docker and Podman coexist.** Keep Podman Desktop's *Docker compatibility* switched off, so
  the two don't fight over `/var/run/docker.sock`.
- **Odoo is bound to `127.0.0.1`.** The bundled config uses example passwords, so the ports are
  only reachable from your Mac. Change `admin_passwd` before exposing it.
- **Machine-specific settings go in `~/.zshrc.local`**, which is sourced last and never committed.

## Layout

```
Brewfile                  everything installed with Homebrew
scripts/install.sh        full, idempotent install
scripts/verify.sh         shows versions and service status; exits 1 if something is missing
scripts/macos-defaults.sh macOS tweaks (optional — read it before running)
dotfiles/                 zshrc, tmux.conf, starship.toml, example gitconfig, global gitignore
dotfiles/vscode/          VS Code extensions list, settings.json and launch.json
odoo/                     Odoo 20 + PostgreSQL 16 docker-compose
docs/                     the guides (Portuguese)
docs/en/                  the guides (English)
```

## Memory budget (24 GB)

| Component | Memory |
|---|---|
| Docker Desktop VM | 6 GB |
| Podman VM | 4 GB |
| Ollama: 14B (chat) + 1.5B (autocomplete) | ~11 GB |
| macOS + IDE + browser | the rest |

With 16 GB, give Docker 4 GB and stick to 7–8B models. With 32 GB or more, 30B models fit.

## License

MIT — see [LICENSE](LICENSE).
