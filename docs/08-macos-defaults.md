# 08 — Ajustes do macOS

**Português** · [English](en/08-macos-defaults.md)

O [scripts/macos-defaults.sh](../scripts/macos-defaults.sh) aplica estes ajustes. Lê-o antes
de o correr e comenta o que não quiseres. Todos se revertem com `defaults delete <domínio> <chave>`.

| Ajuste | Comando |
|---|---|
| Repetição de teclas rápida | `defaults write -g KeyRepeat -int 2` e `InitialKeyRepeat -int 15` |
| Repetir tecla em vez do menu de acentos (útil no vim) | `defaults write -g ApplePressAndHoldEnabled -bool false` |
| Mostrar todas as extensões | `defaults write -g AppleShowAllExtensions -bool true` |
| Mostrar ficheiros ocultos no Finder | `defaults write com.apple.finder AppleShowAllFiles -bool true` |
| Caminho completo na barra do Finder | `defaults write com.apple.finder ShowPathbar -bool true` |
| Sem `.DS_Store` em discos de rede/USB | `defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true` |
| Screenshots em `~/Screenshots` | `defaults write com.apple.screencapture location ~/Screenshots` |
| Dock esconde-se sozinha | `defaults write com.apple.dock autohide -bool true` |
| Sem correcção automática de texto | `defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false` |
| Sem aspas "inteligentes" (estragam código colado) | `defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false` |

As mudanças de teclado só valem depois de terminares a sessão.

## Outras definições recomendadas (pela interface)

- **Definições → Privacidade e segurança → Ferramentas de programador**: adiciona o teu terminal,
  para os binários que compilas não serem verificados pelo Gatekeeper a cada execução (compila mais depressa).
- **Definições → Teclado → Atalhos → Teclas de função**: usar F1–F12 como teclas normais (útil em IDEs).
- **FileVault** activo: os teus repositórios e chaves ficam cifrados em disco.
