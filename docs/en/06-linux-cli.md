# 06 — A Linux-like command line

[Português](../06-cli-linux.md) · **English**

macOS ships the **BSD** tools (and some very old ones: bash 3.2, make 3.81).
Linux scripts and habits rely on the **GNU** versions, which take different options. The fix is
to install the GNU tools with Homebrew and put them first in `PATH`.

## 1. Install the GNU tools

They are already in the [Brewfile](../../Brewfile): `coreutils findutils gnu-sed gawk grep gnu-tar gnu-which
gnu-getopt diffutils make bash less watch tree iproute2mac`.

By default Homebrew installs them with a `g` prefix (`gsed`, `gls`, `gfind`…) so they
don't shadow the system ones.

## 2. Use them under their normal names

Each formula has a `libexec/gnubin` folder with the un-prefixed names. [dotfiles/zshrc](../../dotfiles/zshrc)
puts them first in `PATH`:

```zsh
for pkg in coreutils findutils gnu-sed gawk grep gnu-tar gnu-which make; do
  d="$HOMEBREW_PREFIX/opt/$pkg/libexec/gnubin"
  [[ -d $d ]] && path=("$d" $path)
done
path=("$HOMEBREW_PREFIX/opt/gnu-getopt/bin" $path)
```

Check (`whence -p` ignores aliases, such as `ls → eza`):

```bash
whence -p sed              # …/gnu-sed/libexec/gnubin/sed
sed --version | head -1    # sed (GNU sed) 4.x
make --version | head -1   # GNU Make 4.x
```

**Why `.zshrc` and not `.zprofile`?** `.zshrc` is only read by interactive shells.
System scripts and apps keep seeing the BSD tools, which is what they expect.

To use the BSD version for a one-off: `/bin/ls`, `/usr/bin/sed`, `/usr/bin/find`.

## 3. Bash 5 for scripts

```bash
brew install bash
# in your scripts use:
#!/usr/bin/env bash
```

With Homebrew first in `PATH`, `env bash` finds bash 5. Your interactive shell stays zsh.

## The differences that bite most often

| Task | Linux (GNU) | macOS (BSD) without gnubin |
|---|---|---|
| Edit a file in place | `sed -i 's/a/b/' f` | `sed -i '' 's/a/b/' f` |
| Absolute path | `readlink -f x` | `realpath x` (or GNU) |
| Relative date | `date -d '1 day ago'` | `date -v-1d` |
| File size | `stat -c %s f` | `stat -f %z f` |
| Perl regex | `grep -P` | doesn't exist (use `rg`) |
| Listening ports | `ss -tlnp` | `lsof -iTCP -sTCP:LISTEN -nP` |
| IP addresses | `ip a` | `ifconfig` (or `ip` from iproute2mac) |
| Process on a port | `fuser 8069/tcp` | `lsof -i :8069` |
| Packages | `apt install` | `brew install` |
| Services | `systemctl start x` | `brew services start x` / `launchctl` |
| System logs | `journalctl -f` | `log stream --level info` |
| Copy to clipboard | `xclip` | `pbcopy` / `pbpaste` |
| Open a file/URL | `xdg-open x` | `open x` |
| CPU info | `lscpu`, `nproc` | `sysctl -n machdep.cpu.brand_string`, `nproc` (GNU) |
| Memory | `free -h` | `vm_stat`, `top -l 1 \| head` or `btop` |
| Flush DNS cache | `resolvectl flush-caches` | `sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder` |

## macOS-specific tools worth knowing

| Command | What for |
|---|---|
| `open .` | open the folder in Finder |
| `pbcopy < f` / `pbpaste > f` | clipboard |
| `caffeinate -i cmd` | keep the Mac awake while the command runs |
| `mdfind name` | Spotlight search from the CLI |
| `say "done"` | spoken alert when a long command ends |
| `pmset -g batt` | battery status |
| `networkQuality` | network speed test |
| `defaults read/write` | app preferences (see [08](08-macos-defaults.md)) |
| `softwareupdate -l` | macOS updates |

## Modern equivalents (work the same on Linux)

| Classic | Modern | Why |
|---|---|---|
| `grep -r` | `rg` | much faster, respects `.gitignore` |
| `find` | `fd` | simple syntax |
| `cat` | `bat` | syntax highlighting |
| `ls` | `eza -la --git` | icons and git status |
| `cd` | `z` (zoxide) | jumps to folders you've visited |
| `top` | `btop` | |
| `man` | `tldr` | practical examples |
| `diff` | `delta` | side-by-side diffs |

[dotfiles/zshrc](../../dotfiles/zshrc) has aliases for these, without replacing the original
commands in scripts.
