# macdev

**Português** · [English](README.en.md)

Preparar um Mac com Apple Silicon para desenvolvimento em **Go, Python, Rust, Odoo e LLMs locais**,
com **Docker Desktop (Docker VMM)**, **Podman Desktop** e **Ollama**, e com uma linha de comandos
que se comporta como a de um **Linux** (ferramentas GNU, shell produtiva, tmux, fzf…).

Testado em macOS 26 (Tahoe), Apple Silicon, 24 GB de RAM.

## Arranque rápido

```bash
git clone https://github.com/angolardevops/macdev.git ~/macdev
cd ~/macdev
./scripts/install.sh          # Homebrew + Brewfile + linguagens + Podman
./scripts/install.sh --dotfiles   # opcional: liga os dotfiles (faz backup dos teus)
./scripts/install.sh --models     # opcional: descarrega os modelos do Ollama
./scripts/install.sh --vscode     # opcional: extensões e definições do VS Code
./scripts/verify.sh           # confirma que está tudo instalado
```

O `install.sh` é idempotente: podes corrê-lo várias vezes. Os passos que precisam de ti
(password de administrador, aceitar os termos do Docker Desktop) aparecem no terminal.

## Conteúdo

| Guia | O que cobre |
|---|---|
| [01 — Base](docs/01-base.md) | Xcode CLT, Homebrew, Git, chaves SSH, `gh` |
| [02 — Linguagens](docs/02-linguagens.md) | Go, Python com `uv`, Rust com `rustup`, Node |
| [03 — Contentores](docs/03-contentores.md) | Docker Desktop com Docker VMM, Podman, convivência dos dois |
| [04 — Odoo](docs/04-odoo.md) | Odoo 20 em Docker (recomendado) e nativo |
| [05 — LLM com Ollama](docs/05-llm-ollama.md) | modelos que cabem na RAM, API, acesso a partir de contentores |
| [06 — CLI como no Linux](docs/06-cli-linux.md) | GNU coreutils/sed/grep/find no PATH, tabela de diferenças BSD↔GNU |
| [07 — Produtividade](docs/07-produtividade.md) | zsh, starship, fzf, zoxide, tmux, atalhos, janelas |
| [08 — Ajustes do macOS](docs/08-macos-defaults.md) | `defaults write` úteis para quem programa |
| [09 — VS Code](docs/09-vscode.md) | extensões, definições, debug (Go, Python, Rust, Odoo), Dev Containers, Ollama no editor |
| [Resolução de problemas](docs/troubleshooting.md) | erros comuns e como resolver |

## Estrutura

```
Brewfile                 tudo o que se instala com o Homebrew
scripts/install.sh       instalação completa e idempotente
scripts/verify.sh        mostra versões e o estado dos serviços
scripts/macos-defaults.sh ajustes do macOS (opcional, revê antes de correr)
dotfiles/                zshrc, tmux.conf, starship.toml, gitconfig de exemplo
dotfiles/vscode/         extensões, settings.json e launch.json do VS Code
odoo/                    docker-compose do Odoo 20 + PostgreSQL 16
docs/                    os guias
```

## Orçamento de memória (24 GB)

| Componente | Memória |
|---|---|
| Docker Desktop (VM) | 6 GB |
| Podman (VM) | 4 GB |
| Ollama: 14B (chat) + 1.5B (autocomplete) | ~11 GB |
| macOS + IDE + browser | o resto |

Com 16 GB, baixa o Docker para 4 GB e usa modelos de 7–8B. Com 32 GB ou mais, cabem modelos de 30B.

## Licença

MIT — ver [LICENSE](LICENSE).
