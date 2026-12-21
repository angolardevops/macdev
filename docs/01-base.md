# 01 — Base

**Português** · [English](en/01-base.md)

## Xcode Command Line Tools

Dão o compilador (clang), o `git` da Apple e os headers do sistema. Quase tudo depende deles.

```bash
xcode-select --install
```

Confirma com `xcode-select -p` (deve mostrar `/Library/Developer/CommandLineTools`).
Só precisas do Xcode completo para apps iOS/macOS.

## Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

No fim, o instalador pede para acrescentar o `brew` ao PATH. Em Apple Silicon fica em `/opt/homebrew`:

```bash
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
```

Depois instala tudo o que está no [Brewfile](../Brewfile):

```bash
brew bundle --file=Brewfile
```

Manutenção:

| Comando | Para quê |
|---|---|
| `brew update && brew upgrade` | actualizar tudo |
| `brew bundle check --verbose` | ver o que falta do Brewfile |
| `brew bundle cleanup` | listar o que está instalado e não está no Brewfile (`--force` para remover) |
| `brew doctor` | diagnosticar problemas |
| `brew services list` | serviços em background (postgres, etc.) |

## Git

```bash
git config --global user.name  "O teu nome"
git config --global user.email "o-teu-email@exemplo.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global core.pager delta
```

Para o teu email real não aparecer em commits públicos, usa o endereço `noreply` do GitHub
(github.com → Settings → Emails: `<id>+<utilizador>@users.noreply.github.com`).

Há um exemplo completo em [dotfiles/gitconfig](../dotfiles/gitconfig).

## Chave SSH

```bash
ssh-keygen -t ed25519 -C "o-teu-email@exemplo.com"
```

Guarda a passphrase no Keychain do macOS, para não a escreveres sempre. Em `~/.ssh/config`:

```
Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
```

```bash
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

## GitHub CLI

```bash
gh auth login        # escolhe GitHub.com → HTTPS ou SSH → browser
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(scutil --get ComputerName)"
```
