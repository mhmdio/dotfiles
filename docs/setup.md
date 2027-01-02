# How the setup works

What the scripts do, and why it is built this way. For everyday commands, see the [README](../README.md).

## What runs

| Script | Does |
|---|---|
| [`bootstrap.sh`](../bootstrap.sh) | Homebrew, clone, then the two below |
| [`install.sh`](../install.sh) | installs the `Brewfile`, links the configs, sets up `gh`, Docker and the wallpaper |
| [`macos.sh`](../macos.sh) | Dock, Finder, keyboard, trackpad and shortcut settings |

All three can run again. `bootstrap.sh` stops if the checkout has uncommitted files or unpushed commits. `DOTFILES_FORCE_RESET=1` skips that check and **discards the work**.

Two settings need `sudo`, so I run them by hand on a new Mac: Touch ID for `sudo`, and turning off the guest login. Both are at the bottom of `macos.sh`.

> [!WARNING]
> I moved this Mac over from Nix, so `bootstrap.sh` has not yet run start to finish on a new one.

## Links and copies

Most of `~/.config` points into this checkout, so a saved edit is already live.

| Config | How | Why |
|---|---|---|
| most of them | link | edits show up in `git diff` |
| lazygit, Zed | copy | the apps rewrite their own files |
| gh-dash | built from two files | it can't follow light and dark by itself |
| `gh` | written once | `gh` changes it later |

Changes made inside lazygit or Zed are lost at the next `make home`, unless I copy them back here.

## Packages

- **Nothing is removed for me.** `make outdated` lists what is installed but not in the `Brewfile`. `brew bundle cleanup --force` removes it.
- **Use `make update`, not `brew upgrade`.** It also updates the Neovim plugins, and the new versions show up in `git diff`.
- **`make update` skips Linear's `tk`.** Run `uv tool upgrade ltui-linear`.
- **Claude Code isn't in the `Brewfile`.** It has its own installer. `ai-update` updates it and Codex.

To free disk space:

| Run | Deletes |
|---|---|
| `make gc` | old Homebrew downloads |
| `make cleanup` | the same, plus Go and pnpm caches, and whatever Docker isn't using |

> [!CAUTION]
> `make cleanup` doesn't ask. Stopped containers go too, with any data kept inside them or in unnamed volumes.

## Light and dark

Switch macOS, and nearly everything follows. There is no theme command.

| Tool | Gets its colors from |
|---|---|
| delta, btop, superfile, fzf | the terminal |
| bat | Catppuccin Mocha or Latte, by the terminal's background |
| Zed | Catppuccin Mocha or Latte, by the macOS setting |
| Neovim | GitHub's dark or light theme, to match Rex |
| gh-dash | Catppuccin, chosen when `pr` starts |
| wallpaper | one file with a light and a dark picture |

gh-dash keeps its colors until I reopen it, and plain `gh dash` is always dark.

## Wallpaper

One of six, picked at login and every hour. Run `home/bin/wallpaper-shuffle` for another. The first time, macOS asks to let it control System Events.

## Secrets

- **Passwords and keys** are in 1Password.
- **Client tools and settings** are in a private repo, loaded per folder by [direnv](https://direnv.net).
- **Encrypted files** would go in `secrets/`, using [sops](https://github.com/getsops/sops) and [age](https://github.com/FiloSottile/age). There are none yet.

The age key is in `~/.config/sops/age/keys.txt` and nowhere in this repo, so it needs its own backup.

## Why not Nix?

This repo used to be all Nix. I left because:

- every change was a rebuild
- the store grew to about 36 GB
- the apps came from Homebrew anyway
- fast-moving tools lagged behind

**What I gave up:** pinned versions and rollback. If an upgrade breaks something, I fix it by hand.

**Why not Stow or chezmoi?** This is close to Stow with a `Brewfile`, but a few configs need a copy or a generated file. chezmoi adds templates and secrets, which I keep elsewhere.

## Tests

`make check` runs shellcheck and the tests, the same as CI. The tests use throwaway folders and a fake Homebrew, so they install nothing.
