# 07 — Produtividade

**Português** · [English](en/07-productivity.md)

## Terminal

[Ghostty](https://ghostty.org) (rápido, GPU) ou [iTerm2](https://iterm2.com). Usa uma Nerd Font
(`font-jetbrains-mono-nerd-font`) para os ícones do `eza` e do starship.

Ghostty — `~/.config/ghostty/config`:

```
font-family = JetBrainsMono Nerd Font
font-size = 14
macos-option-as-alt = true
```

O `macos-option-as-alt` faz a tecla ⌥ funcionar como Alt (necessário para `Alt-C` do fzf,
`Alt-B/F` para saltar palavras, etc.). No iTerm2: *Profiles → Keys → Left Option key → Esc+*.

## Shell: zsh + starship + plugins

O [dotfiles/zshrc](../dotfiles/zshrc) já liga tudo:

- **starship** — prompt com branch git, versão da linguagem, duração do último comando
- **zsh-autosuggestions** — sugere a partir do histórico (→ para aceitar)
- **zsh-syntax-highlighting** — comandos inválidos a vermelho
- **fzf** — `Ctrl-R` histórico, `Ctrl-T` ficheiros, `Alt-C` mudar de pasta
- **zoxide** — `z proj` salta para `~/Workspace/projeto`
- **direnv** — carrega `.envrc` ao entrar numa pasta

## tmux

Sessões que sobrevivem a fechar o terminal, painéis divididos. O [dotfiles/tmux.conf](../dotfiles/tmux.conf)
usa `Ctrl-a` como prefixo:

| Atalho | Acção |
|---|---|
| `tmux new -s nome` / `tmux a -t nome` | criar / voltar a uma sessão |
| `Ctrl-a \|` / `Ctrl-a -` | dividir na vertical / horizontal |
| `Ctrl-a h/j/k/l` | mover entre painéis |
| `Ctrl-a d` | desligar (a sessão continua a correr) |
| `Ctrl-a r` | recarregar a configuração |

## Atalhos de teclado no terminal

| Atalho | Acção |
|---|---|
| `Ctrl-A` / `Ctrl-E` | início / fim da linha |
| `⌥←` / `⌥→` | palavra anterior / seguinte |
| `Ctrl-W` / `Ctrl-U` | apagar palavra / linha |
| `Ctrl-X Ctrl-E` | editar o comando no `$EDITOR` |
| `!!` / `!$` | último comando / último argumento |
| `⌘K` | limpar o ecrã (Ghostty/iTerm2) |

## Janelas e lançador

- **Rectangle** — `⌃⌥←/→` metade do ecrã, `⌃⌥↩` maximizar.
- **Raycast** — substitui o Spotlight (`⌘Espaço`): abrir apps, clipboard history, snippets.

## Git mais rápido

```bash
lazygit          # interface no terminal: stage por linha, rebase interactivo, etc.
gh pr create     # abrir PR sem sair do terminal
gh pr checkout 123
```

Aliases úteis estão em [dotfiles/gitconfig](../dotfiles/gitconfig) (`git st`, `git lg`, `git undo`…).
