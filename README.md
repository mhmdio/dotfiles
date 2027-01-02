# dotfiles

My Mac, from one command: Homebrew installs the apps and tools, symlinks put the configs in place.

```sh
curl -fsSL https://raw.githubusercontent.com/mhmdio/dotfiles/main/bootstrap.sh | bash
```

![A tour of the terminal: the file tree, search, a live diff, lazygit and Neovim](.github/demo.gif)

It needs macOS on Apple silicon. On a new Mac it first asks for the Xcode Command Line Tools: accept, then run it again. This is my own setup, with my name in it, so [fork it](#make-it-yours) before you use it.

## What's inside

| For | I use |
|---|---|
| **Terminal** | [Rex](https://www.superlogical.com/rex), zsh, [Starship](https://starship.rs), [Atuin](https://github.com/atuinsh/atuin) |
| **Editor** | [Neovim](https://neovim.io) with [LazyVim](https://www.lazyvim.org), and [Zed](https://zed.dev) |
| **Git** | [lazygit](https://github.com/jesseduffield/lazygit), [delta](https://github.com/dandavison/delta), [hunk](https://github.com/modem-dev/hunk), [gh-dash](https://github.com/dlvhdr/gh-dash) |
| **Files and search** | [superfile](https://superfile.dev), [fzf](https://github.com/junegunn/fzf), [ripgrep](https://github.com/BurntSushi/ripgrep), [fd](https://github.com/sharkdp/fd), [eza](https://eza.rocks), [bat](https://github.com/sharkdp/bat), [zoxide](https://github.com/ajeetdsouza/zoxide) |
| **Agents** | Claude writes, Codex reviews |
| **Mac** | [Karabiner](https://karabiner-elements.pqrs.org) for keys, [Rectangle](https://rectangleapp.com) for windows, Tinycast to launch apps |

The [`Brewfile`](Brewfile) has the full list. In the terminal, `help` shows what each tool replaces, with an example to try.

## Guides

| Read | For |
|---|---|
| **[A day in the terminal](docs/daily.md)** | one ticket, from Linear to merged |
| **[My AI setup](docs/ai.md)** | the agents, where they run and what they can reach |
| **[Keyboard shortcuts](docs/keys.md)** | the keys I set up, and the ones I use most |
| **[How the setup works](docs/setup.md)** | what gets linked, themes, secrets, and why not Nix |

## Everyday commands

`make` lists them all.

| Run | To |
|---|---|
| `make apply` | install what's missing and link the configs |
| `make home` | link the configs only, in seconds |
| `make update` | upgrade every package and the Neovim plugins |
| `make outdated` | see what has an upgrade, and what isn't in the `Brewfile` |
| `make check` | run the same checks as CI |

## Change something

| To | Do |
|---|---|
| **edit a config** | save it in `home/config/`; most are live at once |
| **add a tool** | add a line to the `Brewfile`, then `make apply` |
| **remove a tool** | delete its line, then `brew uninstall` it |
| **add a config** | put it in `home/config/<tool>/`, add a `link` line to `install.sh`, then `make home` |

> [!NOTE]
> lazygit, Zed and gh-dash get a copy instead of a link, so run `make home` after editing theirs.

## Where things are

```text
Brewfile        every package, font and app
bootstrap.sh    a new Mac, start to finish
install.sh      packages, links and the wallpaper agent
macos.sh        Dock, Finder, keyboard and shortcut settings
home/config/    the configs, linked into ~/.config
home/zsh/       zsh startup files
home/bin/       my own scripts
docs/           the guides
tests/          tests for the scripts
wallpaper/      for Mac and iPhone
```

## Make it yours

Fork it, then change these first:

| File | Holds |
|---|---|
| `home/config/git/config` | **my name and email**, which would go on your commits |
| `home/config/agents/AGENTS.md` | my rules for Claude, Codex and Copilot |
| `Brewfile` | my apps |
| `macos.sh` | my Dock, shortcuts and system settings |
| `.sops.yaml` | my public encryption key |

Then run your copy, with your GitHub name in both places:

```sh
curl -fsSL https://raw.githubusercontent.com/YOU/dotfiles/main/bootstrap.sh |
  DOTFILES_REPO_URL=https://github.com/YOU/dotfiles bash
```

Files already in the way are kept, renamed to `<name>.backup`. The exceptions are the lazygit, Zed and gh-dash configs, which are overwritten, and `macos.sh`, which replaces your Dock.

## Thanks

- **[BasicAppleGuy](https://basicappleguy.com)** for the [Topographic Amoeba](https://basicappleguy.com/basicappleblog/topographic-amoeba) wallpapers, free and in full resolution. Consider [supporting the work](https://basicappleguy.com/basicappleblog/topographic-amoeba).
- **[Catppuccin](https://catppuccin.com)** for the colors in Zed, bat and gh-dash.
