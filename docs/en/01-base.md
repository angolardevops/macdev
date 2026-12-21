# 01 — Base

[Português](../01-base.md) · **English**

## Xcode Command Line Tools

They provide the compiler (clang), Apple's `git` and the system headers. Almost everything depends on them.

```bash
xcode-select --install
```

Check with `xcode-select -p` (it should print `/Library/Developer/CommandLineTools`).
You only need the full Xcode for iOS/macOS apps.

## Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

At the end, the installer asks you to add `brew` to your `PATH`. On Apple Silicon it lives in `/opt/homebrew`:

```bash
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
```

Then install everything in the [Brewfile](../../Brewfile):

```bash
brew bundle --file=Brewfile
```

Maintenance:

| Command | What for |
|---|---|
| `brew update && brew upgrade` | update everything |
| `brew bundle check --verbose` | see what is missing from the Brewfile |
| `brew bundle cleanup` | list what is installed but not in the Brewfile (`--force` to remove it) |
| `brew doctor` | diagnose problems |
| `brew services list` | background services (postgres, etc.) |

## Git

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global core.pager delta
```

To keep your real email out of public commits, use the GitHub `noreply` address from
github.com → Settings → Emails (`<id>+<user>@users.noreply.github.com`).

There is a full example in [dotfiles/gitconfig](../../dotfiles/gitconfig).

## SSH key

```bash
ssh-keygen -t ed25519 -C "you@example.com"
```

Store the passphrase in the macOS Keychain so you don't have to type it every time. In `~/.ssh/config`:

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
gh auth login        # choose GitHub.com → HTTPS or SSH → browser
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(scutil --get ComputerName)"
```
