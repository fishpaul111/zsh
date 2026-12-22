# Zsh configuration

This repository contains the XDG-based Zsh configuration. `.zshenv` sets the XDG
directories and `ZDOTDIR`; `.zprofile` adds local tool directories to `PATH`;
`.zshrc` configures the interactive shell.

## Workstation setup (Linux / WSL)

Run these commands inside your Linux distribution (Debian/Ubuntu).

### 1. Load the Zsh dotfiles

```sh
sudo apt-get update
sudo apt-get install zsh git curl ca-certificates tar gzip bat
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
```

If this repository is not already cloned:

```sh
git clone https://github.com/fishpaul111/zsh.git \
  "${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
```

Run the bootstrap script once per workstation setup:

```sh
sh "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/scripts/startup"
```

The script adds the XDG bootstrap to `~/.zshenv` if needed and starts a login,
interactive Zsh shell. It does not change your account's default shell.
Use this script or `zsh -l` when starting a terminal. An optional
`chsh -s "$(command -v zsh)"` changes the account default; log out and back in
afterward if you choose to do that.

`.zprofile` adds existing local tool directories, including `~/.local/bin`,
`/opt/fzf/bin`, and `~/.fzf/bin`, to `path`. machine-specific additions belong
in `.zprofile.local`, not the shared configuration.

### 2. install a current fzf

The shell configuration uses `fzf --zsh`, so an older distribution package may
not suffice. This setup is verified with fzf 0.75.0. 
Run this to install the official fzf linux binary under `~/.local/bin`:

```zsh
tmp=$(mktemp -d)
fzf_release="https://github.com/junegunn/fzf/releases/download/v0.75.0"
curl -fL "$fzf_release/fzf-0.75.0-linux_${fzf_arch:?}.tar.gz" \
  -o "$tmp/fzf.tar.gz" &&
tar -xzf "$tmp/fzf.tar.gz" -C "$tmp" fzf &&
mkdir -p "$HOME/.local/bin" &&
install -m 755 "$tmp/fzf" "$HOME/.local/bin/fzf"
```

After successful installation, remove these specific temporary files:

```zsh
rm "$tmp/fzf.tar.gz" "$tmp/fzf"
rmdir "$tmp"
exec zsh -l
fzf --version
```

See [fzf releases](https://github.com/junegunn/fzf/releases) for newer versions.
Ubuntu's `bat` package provides `batcat`, used by the shell's file previews.

### 3. Install delta for Git previews

Delta is optional: without it, Git pickers use plain previews. 
This setup was verified with delta 0.24.0.

For Debian/Ubuntu on x86-64:

```zsh
tmp=$(mktemp -d)
curl -fL https://github.com/dandavison/delta/releases/download/0.24.0/git-delta_0.24.0_amd64.deb \
  -o "$tmp/git-delta.deb" &&
sudo apt install "$tmp/git-delta.deb"
```

After successful installation:

```zsh
rm "$tmp/git-delta.deb"
rmdir "$tmp"
delta --version
```

For other architectures, use the appropriate
[official delta release](https://github.com/dandavison/delta/releases).

It is recommended to further configure delta in `.gitconfig` or a dedicated configuration file.

### 4. Upgrade tmux if using floating pickers

Skip this step if you do not use tmux or a recent version is already installed.
This setup was verified with tmux 3.8a. Ubuntu 22.04's tmux 3.2a is not compatible with the
fzf git hash widget.

Install build dependencies and download the official release:

```zsh
sudo apt-get install build-essential pkg-config libevent-dev libncurses-dev bison
mkdir -p "$HOME/.local/src"
cd "$HOME/.local/src"
curl -fLO https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz
echo 'fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9  tmux-3.8a.tar.gz' | \
  sha256sum -c -
```

Only after the checksum passes, build and install:

```zsh
tar -xzf tmux-3.8a.tar.gz
cd tmux-3.8a
./configure --prefix="$HOME/.local" &&
make -j2 &&
make install
exec zsh -l
command -v tmux
tmux -V
```

This installs `~/.local/bin/tmux` without replacing Ubuntu's `/usr/bin/tmux`.
The source archive and extracted source remain under `~/.local/src`.

**The binary and server versions are separate.** Upgrading the binary does not
upgrade existing sessions. Inside tmux, check the actual server:

```zsh
tmux display-message -p '#{version}'
```

Server tmux can still be used with its matching distribution client, `/usr/bin/tmux`.

To test the new binary without closing old sessions, run this from a terminal
outside tmux:

```zsh
~/.local/bin/tmux -L tmux38 new -s test
```

See the
[tmux workflow README](https://github.com/fishpaul111/tmux#tmux-workflow)
for session and layout management.

## Edit the current command

Press `Ctrl-x`, then `Ctrl-e` to edit the current command or a recalled history
entry in Neovim. This uses Zsh's built-in `edit-command-line` widget.

## Autosuggestions

The shell shows a dim suggestion from command history as you type. Press
`Right Arrow` at the end of the command to accept it, or keep typing to ignore
it. Accepting a suggestion does not execute the command.

Install the Debian/Ubuntu package:

```zsh
sudo apt install zsh-autosuggestions
exec zsh -l
```

## Syntax highlighting

The shell colors commands, arguments, and quoting as you type, helping you
spot unknown commands and syntax mistakes before executing them.

Install the Debian/Ubuntu package:

```zsh
sudo apt install zsh-syntax-highlighting
exec zsh -l
```

The configuration loads syntax highlighting immediately after autosuggestions
and after the other widget setup so both plugins work together.

## Optional fuzzy Git pickers

The configuration optionally loads
[fzf-git.sh](https://github.com/junegunn/fzf-git.sh) when `fzf` is available and
the upstream checkout exists in the XDG data directory.

Run this once per workstation setup.

```zsh
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}"
git clone https://github.com/junegunn/fzf-git.sh.git \
  "${XDG_DATA_HOME:-$HOME/.local/share}/fzf-git.sh"
exec zsh -l
```

Update the optional checkout explicitly:

```zsh
git -C "${XDG_DATA_HOME:-$HOME/.local/share}/fzf-git.sh" pull --ff-only
```

Git pickers use upstream's native tmux floating layout when running inside tmux,
and an in-terminal layout outside tmux. Use a current tmux server (verified with
3.8a). Older servers such as 3.2a might not be compatible.

### Verify setup

Run each command on its own line in the Zsh shell where you will use the picker:

```zsh
command -v fzf
fzf --version
command -v delta
delta --version
bindkey '^gc'
whence -w _fzf_git_hashes
```

The binding should name `fzf-git-hashes-widget`, and `_fzf_git_hashes` should
be a function. Within tmux, also verify the server version as described above.
Navigate into a Git repository before opening the commit picker:

### Shortcuts

At the shell prompt, press `Ctrl-g`, then the second key:

| Second key | Select |
| --- | --- |
| `f` / `Ctrl-f` | Files |
| `b` / `Ctrl-b` | Branches |
| `c` / `Ctrl-c` | Commits (custom shortcut) |
| `h` / `Ctrl-h` | Commits (upstream shortcut) |
| `s` / `Ctrl-s` | Stashes |
| `?` | Upstream binding help |

The custom commit shortcut is registered for the Emacs, vi insert, and vi command
keymaps after loading upstream's bindings. The upstream help list still shows
its default `h` shortcut.

For example, inside a Git repository:

1. Type `git show ` without pressing Enter.
2. Press `Ctrl-g`, then `c` to browse commits with delta previews.
3. Type to filter and use the arrow keys to move.
4. Press Enter to insert the selected commit hash.
5. Press Enter again to execute the completed command.

Inside the picker, `Tab` / `Shift-Tab` selects multiple items, and `Ctrl-/`
changes the preview layout. Selecting items inserts arguments into the shell's
command line; it does not automatically execute a Git operation.

Upstream's GitHub-oriented browser actions may not work with other Git hosts.

### Other shell fzf bindings

- `Ctrl-r`: search shell history.
- `Ctrl-t`: select files, with `batcat` previews.

## Important!
Use a login shell (`exec zsh -l`) so `.zprofile` loads your local tool paths.
