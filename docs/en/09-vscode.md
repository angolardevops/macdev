# 09 — VS Code

[Português](../09-vscode.md) · **English**

## Install

```bash
brew install --cask visual-studio-code
code --version
```

The Homebrew cask already puts the `code` command in your `PATH`. If you installed VS Code some
other way: open the command palette (`⇧⌘P`) → *Shell Command: Install 'code' command in PATH*.

## Extensions, settings and debugging in one command

```bash
./scripts/install.sh --vscode
```

| File | What it does |
|---|---|
| [dotfiles/vscode/extensions.txt](../../dotfiles/vscode/extensions.txt) | installs the extensions you don't have yet |
| [dotfiles/vscode/settings.json](../../dotfiles/vscode/settings.json) | copied to `~/Library/Application Support/Code/User/` **only if you don't have one yet** |
| [dotfiles/vscode/launch.json](../../dotfiles/vscode/launch.json) | debug examples to copy into each project's `.vscode/` |

If you already have a `settings.json`, the script leaves it alone: copy over the parts you want by hand.

### Extensions

| Area | Extension | What for |
|---|---|---|
| Go | `golang.go` | gopls, tests, debugging with delve |
| Python | `ms-python.python`, `ms-python.debugpy` | interpreter, venvs, debugging |
| Python | `charliermarsh.ruff` | linting and formatting (replaces black, isort, flake8) |
| Rust | `rust-lang.rust-analyzer` | completion, errors, refactoring |
| Rust | `vadimcn.vscode-lldb` | debugging (CodeLLDB) |
| Rust | `tamasfe.even-better-toml` | `Cargo.toml`, `pyproject.toml` |
| Odoo | `odoo.odoo` | official Odoo extension: completion for models, fields and XML |
| Containers | `ms-azuretools.vscode-containers` | view/manage containers, images and compose (Docker and Podman) |
| Containers | `ms-vscode-remote.remote-containers` | Dev Containers: open the project inside a container |
| General | `redhat.vscode-yaml`, `editorconfig.editorconfig`, `mikestead.dotenv` | schema-aware YAML, EditorConfig, `.env` |
| General | `usernamehw.errorlens` | errors inline, on the line itself |
| General | `github.vscode-github-actions` | GitHub Actions workflows |
| LLM | `continue.continue` | chat and code edits with your local Ollama |

See what you have installed: `code --list-extensions`. Export your own list:
`code --list-extensions > dotfiles/vscode/extensions.txt`.

## Key settings

The example [settings.json](../../dotfiles/vscode/settings.json):

- uses **JetBrains Mono Nerd Font** in the editor and terminal (starship/eza icons);
- **formats on save** with the right formatter per language (ruff, gofmt, rustfmt);
- runs **clippy** instead of `cargo check` for Rust;
- doesn't watch `.venv`, `target` and `node_modules` (less CPU and battery);
- makes ⌥ act as Meta in the integrated terminal (fzf's `Alt-C`, etc.);
- turns telemetry off.

## Terminal and Git

```bash
code .                         # open the current folder
code -r file.go                # open in the window that's already open
code -d a.txt b.txt            # diff two files
git config --global core.editor "code --wait"   # write commit messages in VS Code
```

The integrated terminal uses your `~/.zshrc`, so it has the GNU tools, fzf and zoxide.

## Debugging

Copy the entries you need from [launch.json](../../dotfiles/vscode/launch.json) into the
project's `.vscode/launch.json` and press `F5`.

| Configuration | What it does |
|---|---|
| Go: pacote actual | runs the package of the open file with delve |
| Python: ficheiro actual | runs the open file in the project's venv |
| Rust: cargo run | builds with cargo and starts CodeLLDB |
| Odoo 20 | starts native Odoo (see [04](04-odoo.md), option B) with the modules in the open folder |

**Odoo:** use `--dev=xml` (reloads views), not `--dev=all`. The `reload` mode included in
`all` restarts the process on every change and disconnects the debugger.

For Python to find the venv, open the project folder (the one with `.venv`) and pick the
interpreter with `⇧⌘P` → *Python: Select Interpreter*.

## Containers and Dev Containers

The **Container Tools** extension shows Docker Desktop's containers, images, volumes and
compose files. To use it with Podman, search the settings for *container client* and choose Podman.

With **Dev Containers**, VS Code opens the project inside a container (`⇧⌘P` →
*Dev Containers: Reopen in Container*), described in a `.devcontainer/devcontainer.json`. The
whole team gets the same tool versions. To use Podman instead of Docker:

```jsonc
"dev.containers.dockerPath": "podman"
```

## Local LLM in the editor (Continue + Ollama)

[Continue](https://docs.continue.dev) connects the editor to Ollama without sending code off your Mac.
After installing the extension, open Continue's configuration (Continue icon in the sidebar →
settings) and add a model with the `ollama` provider, for example:

```yaml
models:
  - name: Qwen Coder 14B
    provider: ollama
    model: qwen2.5-coder:14b
```

The configuration format changes between Continue versions: check its documentation.
The models are the ones from [05 — LLM with Ollama](05-llm-ollama.md).

## Syncing between Macs

VS Code has built-in **Settings Sync** (account icon, bottom left → *Backup and Sync Settings*),
which stores settings, extensions and keybindings in your GitHub or Microsoft account.
The files in `dotfiles/vscode/` are the account-free alternative: versioned and reviewed in this repository.

## Most-used shortcuts

| Shortcut | Action |
|---|---|
| `⇧⌘P` | command palette |
| `⌘P` | open a file by name |
| `⇧⌘F` | search the project |
| `F12` / `⇧F12` | go to definition / find references |
| `F2` | rename symbol |
| `⌘.` | quick fixes |
| ``⌃` `` | show/hide the terminal |
| `⌥⇧F` | format document |
| `⌘D` | select next occurrence (multi-cursor) |
| `F5` | start debugging |
