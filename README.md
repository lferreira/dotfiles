# Luiz's dotfiles

Personal macOS environment, managed with [GNU Stow](https://www.gnu.org/software/stow/) and [Homebrew Bundle](https://github.com/Homebrew/homebrew-bundle).

If you want to try these settings, fork the repo first and review the files. Do not apply them blindly.

## Layout

Each top-level directory is a Stow package:

- Shell: `zshenv`, `zshrc`, `bashrc`, `alias`, `inputrc`
- Git: `gitconfig`, `gitconfig_personal`, `gitconfig_work`, `gitignore_global`
- Editors and tools: `nvim`, `cursor`, `claude`, `alacritty`, `tmux`, `tmate`, `launchagents`
- macOS: `karabiner`, `skhd`, `yabai`
- Packages: `brewfile`

Home files such as `~/.zshrc` are linked from those packages. Config under `~/.config` lives in packages like `nvim/.config/nvim`.

Shell startup is zsh-first. `~/.zshenv` holds PATH and environment, `~/.zshrc` loads Oh My Zsh and aliases, and `~/.bashrc` is only a bash fallback.

Cursor and Claude share the same engineering rules. Claude keeps the source docs and skills in `claude/.claude`. Cursor gets matching rules in `cursor/.cursor/rules` and skills in `cursor/.cursor/skills`. After editing the Claude copies, run `make sync/ai`.

`make install` and `make stow` link those files into `~/.cursor` and `~/.claude` without replacing the rest of those directories.

Machine-specific overrides can go in untracked files:

- `~/.exports.local`
- `~/.alias.local`

## Requirements

- macOS
- Xcode Command Line Tools
- [Homebrew](https://brew.sh)
- [GNU Stow](https://www.gnu.org/software/stow/)
- [Neovim](https://neovim.io)
- A Nerd Font, currently GoMono Nerd Font

## Install

```bash
git clone git@github.com:lferreira/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
make install
```

`make install` runs `scripts/install.sh`. That installs Homebrew packages from the Brewfile, links the Stow packages, and installs Oh My Zsh if needed.

## Update

```bash
make update
```

This runs `scripts/update.sh`, which pulls the repo, restows packages, upgrades Homebrew formulae and casks, and updates Neovim plugins.

New Alacritty and Cursor terminals start a login `/bin/zsh`, which loads `~/.zshenv` and Oh My Zsh from `~/.zshrc`.

A daily update check runs from LaunchAgents and from the first interactive zsh of the day. It reports outdated Homebrew packages and points to `make update`.

## Homebrew

The Brewfile lives at `brewfile/.config/brewfile/Brewfile` and is linked to `~/.config/brewfile/Brewfile`.

It lists taps, requested formulae, and casks. Dependency libraries are left to Homebrew.

```bash
make brew/install   # install everything in the Brewfile
make brew/dump      # refresh the Brewfile from this machine
```

`brew bundle dump` is not used directly, because it records every installed dependency and makes the file hard to review.

## Password store

```bash
make password-manager
```

This clones private credential repos and is specific to this setup.

## Feedback

Suggestions are welcome: [issues](https://github.com/lferreira/dotfiles/issues).
