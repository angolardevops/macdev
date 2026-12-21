# 08 — macOS tweaks

[Português](../08-macos-defaults.md) · **English**

[scripts/macos-defaults.sh](../../scripts/macos-defaults.sh) applies these tweaks. Read it before
running it and comment out what you don't want. Each one is reverted with `defaults delete <domain> <key>`.

| Tweak | Command |
|---|---|
| Fast key repeat | `defaults write -g KeyRepeat -int 2` and `InitialKeyRepeat -int 15` |
| Repeat keys instead of the accent menu (handy in vim) | `defaults write -g ApplePressAndHoldEnabled -bool false` |
| Show all file extensions | `defaults write -g AppleShowAllExtensions -bool true` |
| Show hidden files in Finder | `defaults write com.apple.finder AppleShowAllFiles -bool true` |
| Full path bar in Finder | `defaults write com.apple.finder ShowPathbar -bool true` |
| No `.DS_Store` on network/USB drives | `defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true` |
| Screenshots in `~/Screenshots` | `defaults write com.apple.screencapture location ~/Screenshots` |
| Auto-hide the Dock | `defaults write com.apple.dock autohide -bool true` |
| No autocorrect | `defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false` |
| No "smart" quotes (they break pasted code) | `defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false` |

Keyboard changes take effect after you log out and back in.

## Other recommended settings (through the UI)

- **System Settings → Privacy & Security → Developer Tools**: add your terminal, so the binaries
  you build aren't checked by Gatekeeper on every run (faster builds).
- **System Settings → Keyboard → Shortcuts → Function Keys**: use F1–F12 as standard function keys (useful in IDEs).
- **FileVault** on: your repositories and keys are encrypted on disk.
