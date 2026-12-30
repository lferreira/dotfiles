# Luiz's dotfiles

Personal macOS environment, managed with [mise](https://mise.jdx.dev), [GNU Stow](https://www.gnu.org/software/stow/), and [Homebrew Bundle](https://github.com/Homebrew/homebrew-bundle).

If you want to try these settings, fork the repo first and review the files. Do not apply them blindly.

## Layout

Each top-level directory is a Stow package:

- Shell: `zshenv`, `zshrc`, `bashrc`, `alias`, `inputrc`
- Git: `gitconfig`, `gitconfig_personal`, `gitconfig_work`, `gitignore_global`. The live Git config files stay local and untracked.
- Editors and tools: `nvim`, `cursor`, `claude`, `alacritty`, `tmux`, `launchagents`
- macOS: `karabiner`, `skhd`, `yabai`
- Packages: `brewfile`, `mise`

Home files such as `~/.zshrc` are linked from those packages. Config under `~/.config` lives in packages like `nvim/.config/nvim`.

Shell startup is zsh-first. `~/.zshenv` holds PATH and environment, `~/.zshrc` loads Oh My Zsh, mise, and aliases, and `~/.bashrc` is only a bash fallback.

Language versions live in [`mise.toml`](mise.toml) and the global [`mise/.config/mise/config.toml`](mise/.config/mise/config.toml). A project `mise.toml` or `.tool-versions` overrides those defaults when you enter that directory. Homebrew still installs apps, casks, and mise itself.

Cursor and Claude share the same engineering rules. Claude keeps the source docs and skills in `claude/.claude`. Cursor gets matching rules in `cursor/.cursor/rules` and skills in `cursor/.cursor/skills`. After editing the Claude copies, run `mise run sync:ai`.

`mise run install` and `mise run update` link those files into `~/.cursor` and `~/.claude` without replacing the rest of those directories.

Neovim MCPHub reads local Cursor MCP servers from `~/.cursor/mcp.json` and, when they exist, Claude MCP servers from `~/.claude.json`, project `.mcp.json`, and Claude Desktop. Those files stay on the machine and are not stored in this repo. Open the hub with `:MCPHub` or `<leader>mh`.

Neovim chat uses the Cursor CLI, so it draws from the same company Cursor subscription as the Cursor app. Sign in once with `agent login`, then open chat with `:Avante toggle` or `<leader>ac`.

Machine-specific overrides can go in untracked files:

- `~/.exports.local`
- `~/.alias.local`
- `~/.password-manager.local`
- `~/.config/tmux/projects_dirs`
- `~/.gitconfig`
- `~/.gitconfig_personal`
- `~/.gitconfig_work`

## Requirements

- macOS
- Xcode Command Line Tools
- [Homebrew](https://brew.sh)
- [mise](https://mise.jdx.dev)
- [GNU Stow](https://www.gnu.org/software/stow/)
- [Neovim](https://neovim.io)
- A Nerd Font, currently GoMono Nerd Font

Homebrew, mise, and Stow are installed by the first-run script if they are missing.

## Install

```bash
git clone git@github.com:lferreira/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./scripts/install.sh
```

Use `./scripts/install.sh` on a new machine, because mise may not be installed yet. That script installs Homebrew packages from the Brewfile, including mise and Stow, links the Stow packages, trusts this repo, installs the pinned mise tools, and installs Oh My Zsh if needed.

After that first run, the same setup is available as:

```bash
mise run install
```

## Update

```bash
mise -C ~/.dotfiles run update
```

This pulls the repo, restows packages, upgrades Homebrew formulae and casks, installs mise tools, and updates Neovim plugins.

New Alacritty windows start `tmux new-session`. Cursor terminals start a login `/bin/zsh`, which loads `~/.zshenv` and Oh My Zsh from `~/.zshrc`.

A daily update check runs from LaunchAgents and from the first interactive zsh of the day. It reports outdated Homebrew packages and points to `mise -C ~/.dotfiles run update`.

## Tasks

The public tasks live in [`mise.toml`](mise.toml):

| Task | What it does |
| --- | --- |
| `install` | Full machine setup, including Stow, Homebrew, mise tools, and Neovim plugins |
| `update` | Pull, restow, upgrade packages, install mise tools, update plugins, and check for leftovers |
| `sync:ai` | Copy Claude docs and skills into Cursor |
| `brew:dump` | Refresh the Brewfile from this machine |
| `password-manager` | Set up the password store from local-only clone URLs |
| `test` | Run unit, integration, and end-to-end tests |

From the repo, `mise run <task>` is enough. From anywhere else, use `mise -C ~/.dotfiles run <task>`.

Run `mise run test` after changing shell, tmux, Neovim, or package config. The suite checks syntax, PATH, popup toggle, MCPHub server merge, and a headless Neovim startup. GitHub Actions runs the same suite on push and pull request.

## Homebrew

The Brewfile lives at `brewfile/.config/brewfile/Brewfile` and is linked to `~/.config/brewfile/Brewfile`.

It lists taps, requested formulae, and casks. Dependency libraries are left to Homebrew.

```bash
mise run update       # install and upgrade Brewfile packages
mise run brew:dump    # refresh the Brewfile from this machine
```

`brew bundle dump` is not used directly, because it records every installed dependency and makes the file hard to review.

## Password store

Create `~/.password-manager.local` first. Keep that file off git. It should define:

```bash
PASSWORD_STORE_REPO="<password-store-git-url>"
PASSWORD_KEYS_REPO="<gpg-keys-git-url>"
PASSWORD_GPG_IDENTITY="<gpg-key-identity>"
```

Then run:

```bash
mise run password-manager
```

The public script reads those local values, clones the store, and imports the GPG keys.

## Feedback

Suggestions are welcome: [issues](https://github.com/lferreira/dotfiles/issues).
