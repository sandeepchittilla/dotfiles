# Dotfiles

macOS dotfiles: Zsh, Homebrew, Kitty, pyenv, and dev tools.

## Prerequisites

- macOS
- Xcode Command Line Tools (`xcode-select --install`)

## Quick Start

```bash
git clone <your-repo-url> ~/.dotfiles
cd ~/.dotfiles
./setup.sh
```

Restart your terminal when done.

### Updating Symlinks Only

After pulling changes to config files, re-link without re-running the full setup:

```bash
./setup.sh --link
```

This only refreshes symlinks for home dotfiles, config directories, `CLAUDE.md`, `gh` config, and the `wt` command, and applies the saved Rex settings. Skips Homebrew, fonts, Oh My Zsh, pyenv, git config prompts, and everything else.

## What the Script Does

1. Installs **Homebrew** if missing
2. Installs brew formulae: eza, gh, git-lfs, pyenv, tmux, uv (plus pyenv build deps: openssl, readline, sqlite3, xz, zlib)
3. Installs brew casks: kitty, font-hack-nerd-font, font-ibm-plex-mono
4. Installs **Oh My Zsh** with Powerlevel10k, zsh-autosuggestions, and zsh-syntax-highlighting (pinned versions)
5. Symlinks home dotfiles (`.zshrc`, `.zprofile`, `.p10k.zsh`, `.vimrc`)
6. Generates `.gitconfig` from template (prompts for name and email; also configures Git LFS)
7. Symlinks config directories (`kitty`, `git`, `rex`), the global `~/.claude/CLAUDE.md`, and copies `gh` config
8. Installs **leaf** (official installer, SHA-256 checked) and its Rex plugin if missing, then applies the saved Rex app settings (theme, font, tabs, sidebar) if Rex is not running
9. Installs `wt` worktree helper to `~/.local/bin`
10. Installs **Python 3.13.3** via pyenv
11. Optionally installs **Google Cloud SDK**

Existing files are backed up with timestamps (e.g. `~/.zshrc.backup.20240101_120000`) before being replaced.

## Directory Structure

```
dotfiles/
├── bin/
│   └── wt                    # Git worktree helper
├── claude/
│   └── CLAUDE.md             # Global Claude Code instructions -> ~/.claude/CLAUDE.md
├── config/
│   ├── gh/                   # GitHub CLI config (copied, not symlinked)
│   ├── git/                  # Git global ignore
│   ├── kitty/                # Kitty terminal theme and config
│   └── rex/                  # Rex key bindings, custom themes and app settings
├── home/
│   ├── .gitconfig.template   # Git config with placeholder name/email
│   ├── .p10k.zsh             # Powerlevel10k prompt config
│   ├── .vimrc                # Vim config
│   ├── .zprofile             # Login shell setup (Homebrew, pyenv, PATH)
│   └── .zshrc                # Interactive shell config (Oh My Zsh, plugins)
├── setup.sh
└── README.md
```

## Post-Install

- Run `p10k configure` to reconfigure the prompt
- Set Kitty (or your terminal) font to **Hack Nerd Font** for proper icons
- The `wt` command is available after restart -- run `wt --help` for usage

## Rex

`config/rex` is linked to `~/.config/rex`, so key bindings in `init.lua` and custom themes sync with `git pull`.

The theme, font, tab and sidebar choices are kept by the Rex app in macOS preferences instead. To carry them between machines:

```bash
config/rex/settings.sh save    # on the Mac you changed them on, then commit settings.plist
config/rex/settings.sh apply   # on the other Mac, with Rex quit
```

The leaf plugin itself is not synced (`plugins/` is gitignored). `setup.sh` installs leaf to `~/.local/bin` and runs `leaf rex install` when the plugin is missing. Different leaf versions rewrite the leaf block in `init.lua`, so expect small diffs there after upgrading leaf on one machine.
