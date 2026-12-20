# shell-config

My dotfiles, deployable to different machines and users with [GNU Stow](https://www.gnu.org/software/stow/).

## Layout

```
config/                   everything deployable
├── modules/<group>/<m>   one Stow package per tool, mirroring $HOME
│   ├── common/           agents claude opencode git zsh nvim vim tmux ghostty ruff psql ruby lazygit cayo
│   │                     bin (portable scripts)  bin-host (docker, tmux: needs the host)
│   ├── macos/            aerospace  bin (keychain, macOS apps)
│   └── linux/            i3
├── targets/              macos  linux  cayo: one <group>/<module> per line
└── install               install [-D] <target>
extras/macos/             app settings copied by hand (see below)
TODO.md                   open items, by module
```

`install <target>` links the target's modules into `$HOME` (`-D` unlinks). It dry-runs first, so a conflict changes nothing, and keeps `~/bin`, `~/.config`, `~/.claude`, `~/.config/opencode` and `~/.config/lazygit` real directories: tools write state there that must stay out of the repo.

Targets:
- `macos`, `linux`: a full workstation.
- `cayo`: a [cayo](https://github.com/nandilugio/morrocoy/tree/master/cayo) guest, an isolated workspace for an AI agent. No host tools, terminal or desktop config. The host's side is the `cayo` module, `~/.cayo`: `config` mounts this repository's `config/` read-only into trusted and public guests at the same path, `~/.shell-config/config`; `guest-init` runs `install cayo` there, writes `~/.gitconfig_host` (the name from the host's, the email from `CAYO_INIT_GIT_EMAIL=… cayo new trusted <project>`, kept on a later `cayo reinit`), sets up prezto, for which `egress/default.txt` lets every new guest reach `github.com`, and gives a guest that has none Claude's settings from `claude-settings.json`; `image/Dockerfile` adds what the dotfiles expect (zsh, ripgrep, fd, stow, jq, nvim), and uv with a Python. Guests never push: the host reviews and pushes from a clean clone. `n.cayo-window` opens a tmux window into a guest.

## Setup

```sh
git clone git@github.com:nandilugio/shell-config.git ~/.shell-config
~/.shell-config/config/install macos          # or linux; needs stow (brew/apt install stow)
cp ~/.shell-config/config/modules/common/git/.gitconfig_host.example ~/.gitconfig_host
$EDITOR ~/.gitconfig_host                     # name; git refuses to commit without it
echo 'source ~/.shell-start.zsh' >> ~/.zprofile
```

Not in the repo, installed per machine: zsh with [prezto](https://github.com/sorin-ionescu/prezto) (`~/.zshrc`), Homebrew, nvim, tmux, lazygit, bat (tmux's `prefix h`). nvim's tools and language servers are in [its README](config/modules/common/nvim/.config/nvim/README.md#setting-up-elsewhere). `.shell-start.zsh` puts every tool that may be missing behind a check, so it also works where those aren't installed.

Host-local files, never committed: `~/.gitconfig_host` (identity; `g profile-pers` and `g profile-work` set a repo's email), `~/.zshrc`, `~/.zprofile`.

Third-party checkouts go in `~/Projects/thirds/`, optional and skipped if missing:

```sh
git clone https://github.com/tmux-plugins/tmux-resurrect ~/Projects/thirds/tmux-resurrect
# docker-vackup, for bin-host's vackup wrapper
```

## Updating

After `git pull`:

- **Links.** Most modules are linked as whole directories (`~/.config/nvim`, `~/.config/tmux`), so a pull is live at once. Re-run `install <target>` when a target gains a module, or a module gains a path outside such a directory, like a new script in `bin`. A removed one leaves a broken link to delete.
- **nvim plugins** follow the committed lockfile: see [its README](config/modules/common/nvim/.config/nvim/README.md#setting-up-elsewhere).
- **tmux** keeps the binary and config it started with. `prefix r` reloads the config; after a version bump, restart it: write what nvim has open (`:wa`; a Neovim the server takes down leaves its swap file behind, and the next open asks about it), save (`prefix C-s`), `tmux kill-server`, reopen the terminal, restore (`prefix C-r`). Homebrew is shared by a Mac's users, so another user's `brew upgrade` is a version bump too.
- **Per user, not shared:** language servers (`uv tool`, `gem`), prezto, `~/.zshrc`. A second user on the same machine installs its own.

## Notes

**tmux.** Config is `~/.config/tmux/tmux.conf`; don't also keep a `~/.tmux.conf` (tmux 3.1+ loads both). Resurrect saves with `prefix C-s`, restores with `prefix C-r`, and puts each pane's `claude --resume <id>` back (typed, not run; see `n.tmux-claude-sessions-*`). Saves include pane contents, so: `mkdir -p ~/.local/share/tmux/resurrect && chmod 700 ~/.local/share/tmux/resurrect`. Don't start session names with `%` (tmux's pane-id sigil): resurrect then restores only the first pane of each window.

**vim.** `.vimrc` is the nvim keymap scheme's built-in subset for a box with only Vim: curl the one file, no plugins, no network. Kept in sync by hand with `nvim/lua/keymaps.lua` (see the nvim README).

**Ghostty** opens every window into the tmux session used most recently, or a new one when there is none (`n.tmux-new-terminal-window`).

**Claude Code.** `AGENTS.md` is shared by Claude (`~/.claude/CLAUDE.md`) and opencode. The statusline needs a `statusLine` entry in `~/.claude/settings.json` (see the script's header). Claude Code resolves `~/.claude/CLAUDE.md` and `commands` at session start and removes them if their targets move while a session runs: relink with no session open.

**lazygit** reads `~/.config/lazygit/config.yml` everywhere (`LG_CONFIG_FILE`, set in `.shell-start.zsh`), instead of macOS's `~/Library/Application Support`.

## macOS

```sh
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false   # key repeat instead of accents
defaults write com.apple.Finder AppleShowAllFiles true && killall Finder
brew install --cask nikitabobko/tap/aerospace                        # window manager
```

AeroSpace has no updater of its own: `brew upgrade --cask aerospace`, then restart it (`pkill -x AeroSpace; open -a AeroSpace`), since the running one keeps the old version and the new `aerospace` command refuses to talk to it.

- System Settings > Keyboard > Keyboard Shortcuts > Input Sources: unbind Ctrl+Space (nvim's completion docs).
- SSH keys in the keychain: [how](https://apple.stackexchange.com/questions/48502/how-can-i-permanently-add-my-ssh-private-key-to-keychain-so-it-is-automatically).
- Keys, with aerospace (or i3 on Linux): on PC keyboards swap Cmd and Opt, and remap Spotlight to the key now in Cmd's place. Intent: Meta for tmux, Meta+Cmd for the window manager, Ctrl and Cmd as usual. See [tmux modifier keys](https://github.com/tmux/tmux/wiki/Modifier-Keys).
- `extras/macos/app-exportable/`: settings imported from within each app. `extras/macos/plists/`: UserDefaults, imported with `defaults import` (see its README).

## Linux (GNOME)

```sh
gsettings set org.gnome.shell.app-switcher current-workspace-only true
```
