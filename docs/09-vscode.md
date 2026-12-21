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
O `./scripts/install.sh --vscode` instala a extensão e copia [dotfiles/continue/config.yaml](../dotfiles/continue/config.yaml)
para `~/.continue/config.yaml`. Só o faz se ainda não tiveres configuração ou se ela ainda não
tiver modelos, e guarda sempre uma cópia de segurança.

| Modelo | Papéis no Continue |
|---|---|
| `qwen2.5-coder:14b` | `chat`, `edit`, `apply`, `summarize` — contexto de 8192 tokens, temperatura 0.2 |
| `qwen2.5-coder:1.5b-base` | `autocomplete` — contexto de 4096 tokens, temperatura 0 |
| `nomic-embed-text` | `embed` — embeddings para a pesquisa no código |

O autocomplete usa um modelo à parte porque precisa de ser rápido (corre a cada pausa
enquanto escreves) e porque os modelos *base* são treinados para *fill-in-the-middle*:
completar o código entre o que está antes e depois do cursor.

Validado contra o schema que vem com o Continue 2.0.0 (`config-yaml-schema.json`, dentro da
pasta da extensão). O formato muda entre versões: se o Continue mostrar um erro na configuração,
compara com o schema da tua versão.

### Usar

| Atalho | Acção |
|---|---|
| `⌘L` | abrir o chat com a selecção actual |
| `⌘I` | editar a selecção com uma instrução ("acrescenta tratamento de erros") |
| `Tab` | aceitar a sugestão de autocomplete |

Medido no M5 Pro de 24 GB, com sugestões curtas em Python, Go e Rust:

| | 14B | 1.5B base |
|---|---|---|
| Latência por sugestão de autocomplete | ~930 ms | **~190 ms** |
| Memória (`ollama ps`) | 10 GB | 1,2 GB |

O chat corre a ~31 tokens/s no 14B. Os dois modelos ficam carregados ao mesmo tempo (11,2 GB,
100% GPU). Os modelos são os de [05 — LLM com Ollama](05-llm-ollama.md); o Ollama tem de estar aberto.

Se preferires sugestões melhores à custa de velocidade, passa o papel `autocomplete` para o 14B
(e tira o modelo 1.5B da configuração).

### Pesquisa no código (`@codebase`)

O Continue indexa o projeto aberto com o `nomic-embed-text` e guarda o índice em
`~/.continue/index/`. No chat, escreve `@codebase` antes da pergunta ("@codebase onde é que
validamos o token?") e o Continue junta à pergunta os excertos de código mais relevantes.

A extensão cria um `~/.continue/.continuerc.json` com `"disableIndexing": true`, que desliga isto.
O `install.sh --vscode` troca-o pelo [dotfiles/continue/continuerc.json](../dotfiles/continue/continuerc.json)
(`false`), mas só se ainda for o ficheiro original da extensão. O [config.yaml](../dotfiles/continue/config.yaml)
declara os providers de contexto (`code`, `docs`, `diff`, `terminal`, `problems`, `folder`, `codebase`).

O Continue só lê o `.continuerc.json` quando a janela arranca. Depois de mudar:
`⇧⌘P` → *Developer: Reload Window*, ou `⇧⌘P` → *Continue: Rebuild codebase index*.
A primeira indexação de um projeto grande demora alguns minutos. Pastas no `.gitignore`
(`node_modules`, `target`, `.venv`) ficam de fora.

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
