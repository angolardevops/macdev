# 09 — VS Code

**Português** · [English](en/09-vscode.md)

## Instalar

```bash
brew install --cask visual-studio-code
code --version
```

O cask do Homebrew já põe o comando `code` no PATH. Se instalaste o VS Code de outra forma:
abre a paleta de comandos (`⇧⌘P`) → *Shell Command: Install 'code' command in PATH*.

## Extensões, definições e debug com um comando

```bash
./scripts/install.sh --vscode
```

| Ficheiro | O que faz |
|---|---|
| [dotfiles/vscode/extensions.txt](../dotfiles/vscode/extensions.txt) | instala as extensões que ainda não tens |
| [dotfiles/vscode/settings.json](../dotfiles/vscode/settings.json) | copiado para `~/Library/Application Support/Code/User/` **só se ainda não tiveres um** |
| [dotfiles/vscode/launch.json](../dotfiles/vscode/launch.json) | exemplos de debug para copiar para o `.vscode/` de cada projeto |

Se já tens um `settings.json`, o script não lhe toca: copia à mão as partes que quiseres.

### Extensões

| Área | Extensão | Para quê |
|---|---|---|
| Go | `golang.go` | gopls, testes, debug com delve |
| Python | `ms-python.python`, `ms-python.debugpy` | intérprete, venvs, debug |
| Python | `charliermarsh.ruff` | lint e formatação (substitui black, isort, flake8) |
| Rust | `rust-lang.rust-analyzer` | completação, erros, refactor |
| Rust | `vadimcn.vscode-lldb` | debug (CodeLLDB) |
| Rust | `tamasfe.even-better-toml` | `Cargo.toml`, `pyproject.toml` |
| Odoo | `odoo.odoo` | extensão oficial do Odoo: completação de modelos, campos e XML |
| Contentores | `ms-azuretools.vscode-containers` | ver/gerir contentores, imagens e compose (Docker e Podman) |
| Contentores | `ms-vscode-remote.remote-containers` | Dev Containers: abrir o projeto dentro de um contentor |
| Geral | `redhat.vscode-yaml`, `editorconfig.editorconfig`, `mikestead.dotenv` | YAML com schema, EditorConfig, `.env` |
| Geral | `usernamehw.errorlens` | erros na própria linha |
| Geral | `github.vscode-github-actions` | workflows do GitHub Actions |
| LLM | `continue.continue` | chat e edição de código com o Ollama local |

Ver o que tens instalado: `code --list-extensions`. Exportar a tua lista:
`code --list-extensions > dotfiles/vscode/extensions.txt`.

## Definições principais

O [settings.json](../dotfiles/vscode/settings.json) de exemplo:

- usa a **JetBrains Mono Nerd Font** no editor e no terminal (ícones do starship/eza);
- **formata ao guardar** com o formatador certo por linguagem (ruff, gofmt, rustfmt);
- corre o **clippy** em vez do `cargo check` no Rust;
- não vigia `.venv`, `target` e `node_modules` (menos CPU e bateria);
- faz a tecla ⌥ funcionar como Meta no terminal integrado (`Alt-C` do fzf, etc.);
- desliga a telemetria.

## Terminal e Git

```bash
code .                         # abrir a pasta actual
code -r ficheiro.go            # abrir na janela que já está aberta
code -d a.txt b.txt            # diff entre dois ficheiros
git config --global core.editor "code --wait"   # mensagens de commit no VS Code
```

O terminal integrado usa o teu `~/.zshrc`, por isso tem as ferramentas GNU, o fzf e o zoxide.

## Debug

Copia do [launch.json](../dotfiles/vscode/launch.json) as entradas de que precisas para o
`.vscode/launch.json` do projeto e carrega em `F5`.

| Configuração | O que faz |
|---|---|
| Go: pacote actual | corre o pacote do ficheiro aberto com o delve |
| Python: ficheiro actual | corre o ficheiro aberto no venv do projeto |
| Rust: cargo run | compila com cargo e arranca no CodeLLDB |
| Odoo 20 | arranca o Odoo nativo (ver [04](04-odoo.md), opção B) com os módulos da pasta aberta |

**Odoo:** usa `--dev=xml` (recarrega as vistas), não `--dev=all`. O modo `reload` incluído no
`all` reinicia o processo a cada alteração e desliga o debugger.

Para o Python encontrar o venv, abre a pasta do projeto (a que tem o `.venv`) e escolhe o
intérprete com `⇧⌘P` → *Python: Select Interpreter*.

## Contentores e Dev Containers

A extensão **Container Tools** mostra contentores, imagens, volumes e ficheiros compose do
Docker Desktop. Para a usar com o Podman, procura *container client* nas definições e escolhe Podman.

Com **Dev Containers**, o VS Code abre o projeto dentro de um contentor (`⇧⌘P` →
*Dev Containers: Reopen in Container*), descrito num `.devcontainer/devcontainer.json`. Toda
a equipa fica com as mesmas versões das ferramentas. Para usar o Podman em vez do Docker:

```jsonc
"dev.containers.dockerPath": "podman"
```

## LLM local no editor (Continue + Ollama)

O [Continue](https://docs.continue.dev) liga o editor ao Ollama sem mandar código para fora do Mac.
Depois de instalar a extensão, abre a configuração do Continue (ícone do Continue na barra
lateral → definições) e acrescenta um modelo com o provider `ollama`, por exemplo:

```yaml
models:
  - name: Qwen Coder 14B
    provider: ollama
    model: qwen2.5-coder:14b
```

O formato da configuração muda entre versões do Continue: confirma na documentação dele.
Os modelos são os de [05 — LLM com Ollama](05-llm-ollama.md).

## Sincronizar entre Macs

O VS Code tem **Settings Sync** incorporado (ícone da conta, em baixo à esquerda → *Backup and
Sync Settings*), que guarda definições, extensões e atalhos na tua conta GitHub ou Microsoft.
Os ficheiros de `dotfiles/vscode/` são a alternativa sem conta: versionados e revistos neste repositório.

## Atalhos que mais se usam

| Atalho | Acção |
|---|---|
| `⇧⌘P` | paleta de comandos |
| `⌘P` | abrir ficheiro pelo nome |
| `⇧⌘F` | pesquisar no projeto |
| `F12` / `⇧F12` | ir para a definição / ver referências |
| `F2` | mudar o nome do símbolo |
| `⌘.` | correcções rápidas |
| ``⌃` `` | mostrar/esconder o terminal |
| `⌥⇧F` | formatar o documento |
| `⌘D` | seleccionar a próxima ocorrência (multi-cursor) |
| `F5` | iniciar o debug |
