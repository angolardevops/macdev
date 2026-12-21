# 07 — Productivity

[Português](../07-produtividade.md) · **English**

## Terminal

[Ghostty](https://ghostty.org) (fast, GPU-rendered) or [iTerm2](https://iterm2.com). Use a Nerd Font
(`font-jetbrains-mono-nerd-font`) for the `eza` and starship icons.

Ghostty — `~/.config/ghostty/config`:

```
font-family = JetBrainsMono Nerd Font
font-size = 14
macos-option-as-alt = true
```

`macos-option-as-alt` makes the ⌥ key act as Alt (needed for fzf's `Alt-C`,
`Alt-B/F` to jump between words, etc.). In iTerm2: *Profiles → Keys → Left Option key → Esc+*.

## Shell: zsh + starship + plugins

[dotfiles/zshrc](../../dotfiles/zshrc) already wires everything up:

- **starship** — prompt with git branch, language version, duration of the last command
- **zsh-autosuggestions** — suggests from history (→ to accept)
- **zsh-syntax-highlighting** — invalid commands in red
- **fzf** — `Ctrl-R` history, `Ctrl-T` files, `Alt-C` change directory
- **zoxide** — `z proj` jumps to `~/Workspace/project`
- **direnv** — loads `.envrc` when you enter a folder

## tmux

Sessions that survive closing the terminal, split panes. [dotfiles/tmux.conf](../../dotfiles/tmux.conf)
uses `Ctrl-a` as the prefix:

| Shortcut | Action |
|---|---|
| `tmux new -s name` / `tmux a -t name` | create / reattach a session |
| `Ctrl-a \|` / `Ctrl-a -` | split vertically / horizontally |
| `Ctrl-a h/j/k/l` | move between panes |
| `Ctrl-a d` | detach (the session keeps running) |
| `Ctrl-a r` | reload the configuration |

## Terminal keyboard shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl-A` / `Ctrl-E` | start / end of line |
| `⌥←` / `⌥→` | previous / next word |
| `Ctrl-W` / `Ctrl-U` | delete word / line |
| `Ctrl-X Ctrl-E` | edit the command in `$EDITOR` |
| `!!` / `!$` | last command / last argument |
| `⌘K` | clear the screen (Ghostty/iTerm2) |

## Windows and launcher

- **Rectangle** — `⌃⌥←/→` half the screen, `⌃⌥↩` maximize.
- **Raycast** — replaces Spotlight (`⌘Space`): open apps, clipboard history, snippets.

## Faster Git

```bash
lazygit          # terminal UI: line-by-line staging, interactive rebase, etc.
gh pr create     # open a PR without leaving the terminal
gh pr checkout 123
```

Useful aliases are in [dotfiles/gitconfig](../../dotfiles/gitconfig) (`git st`, `git lg`, `git undo`…).
