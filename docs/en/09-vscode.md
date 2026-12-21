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
`./scripts/install.sh --vscode` installs the extension and copies [dotfiles/continue/config.yaml](../../dotfiles/continue/config.yaml)
to `~/.continue/config.yaml`. It only does so if you have no configuration yet or it has no
models yet, and it always keeps a backup.

| Model | Roles in Continue |
|---|---|
| `qwen2.5-coder:14b` | `chat`, `edit`, `apply`, `summarize` — 8192-token context, temperature 0.2 |
| `qwen2.5-coder:1.5b-base` | `autocomplete` — 4096-token context, temperature 0 |
| `nomic-embed-text` | `embed` — embeddings for codebase search |

Autocomplete gets its own model because it has to be fast (it runs at every pause while you
type) and because *base* models are trained for *fill-in-the-middle*: completing the code
between what comes before and after the cursor.

Validated against the schema bundled with Continue 2.0.0 (`config-yaml-schema.json`, in the
extension's folder). The format changes between versions: if Continue reports a configuration
error, compare it with your version's schema.

### Usage

| Shortcut | Action |
|---|---|
| `⌘L` | open chat with the current selection |
| `⌘I` | edit the selection with an instruction ("add error handling") |
| `Tab` | accept an autocomplete suggestion |

Measured on the 24 GB M5 Pro, with short suggestions in Python, Go and Rust:

| | 14B | 1.5B base |
|---|---|---|
| Latency per autocomplete suggestion | ~930 ms | **~190 ms** |
| Memory (`ollama ps`) | 10 GB | 1.2 GB |

Chat runs at ~31 tokens/s on the 14B. Both models stay loaded together (11.2 GB, 100% GPU).
The models are the ones from [05 — LLM with Ollama](05-llm-ollama.md); Ollama has to be running.

If you'd rather have better suggestions at the cost of speed, move the `autocomplete` role to
the 14B (and remove the 1.5B model from the configuration).

### Codebase search (`@codebase`)

Continue indexes the open project with `nomic-embed-text` and stores the index in
`~/.continue/index/`. In chat, type `@codebase` before your question ("@codebase where do we
validate the token?") and Continue adds the most relevant code snippets to it.

The extension creates a `~/.continue/.continuerc.json` with `"disableIndexing": true`, which turns
this off. `install.sh --vscode` replaces it with [dotfiles/continue/continuerc.json](../../dotfiles/continue/continuerc.json)
(`false`), but only if it is still the extension's original file. The [config.yaml](../../dotfiles/continue/config.yaml)
declares the context providers (`code`, `docs`, `diff`, `terminal`, `problems`, `folder`, `codebase`).

Continue only reads `.continuerc.json` when the window starts. After changing it:
`⇧⌘P` → *Developer: Reload Window*, or `⇧⌘P` → *Continue: Rebuild codebase index*.
The first index of a large project takes a few minutes. Folders in `.gitignore`
(`node_modules`, `target`, `.venv`) are skipped.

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
