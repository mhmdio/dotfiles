<div align="center">

# dotfiles

**One command to a set-up Mac — Homebrew + symlinks.**

[![Homebrew](https://img.shields.io/badge/Homebrew-macOS-FBB040?logo=homebrew&logoColor=white)](https://brew.sh)
[![platform](https://img.shields.io/badge/platform-macOS-555?logo=apple&logoColor=white)](#bootstrap)

</div>

## Demo

![A short showcase of the themed terminal — fastfetch, eza tree, bat](.github/demo.gif)

> Recorded with [vhs](https://github.com/charmbracelet/vhs); regenerate with `make demo` (`brew install vhs` first).

## Architecture

The `Brewfile` installs every CLI, runtime, font and GUI app, and `install.sh`
symlinks `home/config/*` straight into `~/.config` — live links into the checkout,
so there is no build step — with `macos.sh` for the system defaults.

```mermaid
flowchart BT
    HW["`**Your Mac**`"]
    BREW["`**Homebrew**
    CLIs · runtimes · fonts · GUI casks
    Brewfile`"]
    INST["`**install.sh**
    symlinks · zsh · launchd agent
    + macos.sh system defaults`"]
    CFG["`**home/config/**
    the dotfiles — shell · nvim · git · rex …`"]
    DEV["`**Per-client toolchains**
    kubectl · terraform · helm …
    via direnv, in a private repo`"]

    HW   --> BREW
    BREW --> INST
    INST -->|"live links"| CFG
    CFG  -->|"per project"| DEV

    classDef base   fill:#eff1f5,stroke:#6c6f85,stroke-width:2px,color:#4c4f69;
    classDef brew   fill:#fde9dc,stroke:#fe640b,stroke-width:3px,color:#fe640b;
    classDef home   fill:#f0e2fd,stroke:#8839ef,stroke-width:3px,color:#8839ef;
    classDef client fill:#e0f2db,stroke:#40a02b,stroke-width:3px,color:#40a02b,stroke-dasharray:5 5;

    class HW base;
    class BREW,INST brew;
    class CFG home;
    class DEV client;

    linkStyle 0,1,2 stroke:#fe640b,stroke-width:2px;
    linkStyle 3 stroke:#40a02b,stroke-width:2px,stroke-dasharray:6 4;
```

<details>
<summary><h2>Features</h2></summary>

- **One command** — `bootstrap.sh` brings up the whole machine; idempotent and safe to re-run.
- **Homebrew for everything** — every CLI, runtime, font and GUI app is one line in the `Brewfile`: upstream-current, no rebuilds.
- **Dotfiles as code** — `~/.config/*` are live, writable symlinks into the checkout, so an edit applies the moment it's saved (nvim linked file by file; lazygit & Zed get writable copies because they rewrite their own config).
- **Theme follows the OS** — Catppuccin Mocha (dark) / Latte (light); no switcher, no rebuild.
- **One-line tool changes** — add or remove a line in the `Brewfile`, then `make apply`.
- **Forkable** — nothing account-specific; just swap the casks in the `Brewfile` and it's yours.
- **Client tools stay out** — kubectl, terraform and friends live per client in a private repo (a Homebrew `Brewfile` each, plus a direnv `envrc` for the env vars and helper scripts), never here. (`awscli` is the one deliberate exception: agents call `aws` directly.)

</details>

<details>
<summary><h2>Why this — vs chezmoi · stow · mise</h2></summary>

A `Brewfile` plus plain symlinks: installs are fast, packages are upstream-current,
and a dotfile edit is live the moment it's saved — nothing to build or switch.

This repo used to be Nix end to end. It stopped paying for itself: every change was
a rebuild, the store grew to ~36 GB, GUI apps came from Homebrew casks anyway,
fast-moving tools lagged upstream, and a `/nix/store` binary can't self-update.

**The trade-off** — no lockfile and no rollback. Versions are "latest at install",
`brew upgrade` moves them, and a bad upgrade is fixed by hand. For a machine you sit
in front of, an easy trade.

**Where the others fit** — this is roughly *Stow + a Brewfile*, with a short
`install.sh` in place of Stow because a few configs need a writable copy, a
generated file or a launchd agent. chezmoi's templating and secrets are deliberately
out of scope — secrets stay in 1Password, client config in a private repo. mise/asdf
shine at per-project runtimes; here that job goes to a per-client Brewfile + direnv.

</details>

<details>
<summary><h2>Repo structure</h2></summary>

```
dotfiles/
├── Brewfile              # every CLI, runtime, font and GUI cask (brew bundle)
├── install.sh            # brew bundle + live symlinks into ~ and ~/.config + launchd agent
├── macos.sh              # system defaults — Dock, Finder, keyboard, trackpad, Spotlight keys
├── bootstrap.sh          # one command on a fresh Mac
├── Makefile              # the entry point: make apply · home · update · …
├── wallpaper/            # mac/ dynamic .heic (shuffled) + iphone/ png
├── .github/              # demo (tape + gif) + CI (shellcheck + tests, on push and PRs)
├── tests/                # workflow regression suite (make test)
├── .sops.yaml            # sops recipients
└── home/
    ├── zsh/              # ~/.zshenv points ZDOTDIR at ~/.config/zsh
    ├── bin/              # helpers — wallpaper-shuffle (the launchd agent's script), ticket (behind `⌘J`)
    └── config/           # the actual dotfiles (shell/ nvim/ zed/ rex/ …)
        └── shell/path.zsh  # PATH order: GNU gnubin > Homebrew > system
```

</details>

<details>
<summary><h2>Bootstrap</h2></summary>

One command on a fresh Mac. Re-runs skip installed prerequisites, refresh the
checkout, and apply it again. Refresh refuses tracked edits, untracked files, or
local commits. Commit/push local work or use `git stash -u` before re-running. `DOTFILES_FORCE_RESET=1`
explicitly bypasses this protection and can discard local work.

```bash
curl -fsSL https://raw.githubusercontent.com/mhmdio/dotfiles/main/bootstrap.sh | bash
```

Xcode CLT → Homebrew → clone → `./install.sh` (Brewfile + links) → `./macos.sh`
(system defaults). Touch ID for `sudo` and disabling Guest login are root-owned, so
they stay one-time manual one-liners, listed at the bottom of `macos.sh`.

</details>

<details>
<summary><h2>Usage</h2></summary>

### What runs where

| Concern | Where |
|---|---|
| CLI tools, runtimes, containers, media | `Brewfile` |
| GUI `.app`s + fonts | casks in the `Brewfile` |
| zsh entry points | `home/zsh/` (linked by `install.sh`) + brew's zsh plugins |
| PATH order | `home/config/shell/path.zsh` |
| Dotfiles (`~/.config/*`) | live, writable symlinks — `install.sh` → `home/config/` |
| macOS defaults (Dock, Finder, keyboard, trackpad) | `macos.sh` |
| Shuffled wallpaper | launchd agent from `install.sh` → `home/bin/wallpaper-shuffle` |
| Per-client toolchains (kubectl, terraform, …) | private `Brewfile` per client (installed globally) + a direnv `envrc` for env vars and `bin/` helpers — *never in this repo* |

`brew bundle` is additive: it installs what's missing and never removes anything, so
a `brew install` you never declared stays until `make outdated` flags it and you
prune it (`brew bundle cleanup --force`).

### Daily use — `make`

**`make` is the interface.** Run it on its own for the list.

```bash
make            # list every target
make apply      # ← the one you want: install packages + apply configs
make home       # configs only — no package changes
make update     # upgrade EVERYTHING (see below)
```

**`make apply` vs `make home`.** `make apply` is `./install.sh`:
`brew bundle --no-upgrade` (installs whatever the Brewfile lists that's missing,
upgrades nothing), then the symlinks, the writable lazygit/Zed copies, the generated
gh-dash configs, gh's config + the gh-dash extension, the docker CLI-plugin dir and
the wallpaper agent. `make home` is `./install.sh --no-brew` — the same minus
Homebrew, seconds not minutes. Neither needs sudo (a few cask installers ask for a
password on first install). For a plain dotfile edit you need neither: the links
point into the checkout, so a saved change is already live. Run `make home` after
adding a `link` line to `install.sh` or to re-seed the lazygit/Zed copies from the
repo; `make apply` after editing the `Brewfile`. `make macos` re-applies `macos.sh`
— only needed on a fresh Mac or after changing a value there, since the preference
plists persist on their own.

**`make update` does more than upgrade packages.** It's `brew update && brew upgrade`
— upgrades land in place, there is no separate apply — and then the nvim plugins.
`lazy-lock.json` links into the checkout, so that bump lands in `git diff`. Reaching
for `brew upgrade` by hand silently skips the plugin pass, and those pins drift
quietly.

| Inspect | |
|---|---|
| `make outdated` | `brew outdated`, then a `brew bundle cleanup` dry run: what's installed but not in the `Brewfile` |
| `make check` | what CI runs: `make lint` (shellcheck) + `make test` |
| `make test` | isolated bootstrap/shell regressions (`tests/test_workflows.py`): throwaway homes and Git repositories, with Homebrew and macOS stubbed out — nothing is installed |

| Reclaim | |
|---|---|
| `make gc` | `brew cleanup --prune=all` |
| `make cleanup` | docker prune **plus** go/brew/pnpm caches |

| Setup | |
|---|---|
| `make bootstrap` | fresh machine / full re-provision (`./bootstrap.sh`) |
| `make macos` | re-apply the macOS defaults (`./macos.sh`) |
| `make demo` | re-record the README showcase gif (`vhs .github/demo.tape`; needs `brew install vhs`) |

Plus two you rarely type: `make help` (what bare `make` runs) and `make switch`
(alias for `apply`).

### Adding / removing a tool

This is meant to be a one-line change.

- **A CLI, runtime or font** → a `brew "…"` line (fonts: `cask "font-…"`) in `Brewfile`,
  then `make apply`. Or `brew install x` first and record it in the `Brewfile`
  after — `make outdated` lists anything installed but undeclared.
- **A GUI `.app`** → a `cask "…"` line in `Brewfile`.
- **A dotfile** → drop it in `home/config/<tool>/` and add a `link` line to
  `install.sh` (`put` instead for an app that rewrites its own config), then
  `make home`. A new file inside an already-linked directory (`shell/`, `git/`) is
  live with no step at all.
- **Removing** → delete the line and `brew uninstall` it — nothing is removed for you.

</details>

<details>
<summary><h2>Packages</h2></summary>

Optional reference — the main tools with a one-line note. The [`Brewfile`](Brewfile)
is the full list.

**core shell / file utils**

| tool | what it is |
|---|---|
| [coreutils](https://www.gnu.org/software/coreutils/) | GNU core utilities |
| [gawk](https://www.gnu.org/software/gawk/) | GNU awk |
| [gnupg](https://gnupg.org) | OpenPGP encryption (GPG) |
| [wget](https://www.gnu.org/software/wget/) | download over HTTP/FTP |
| [rsync](https://rsync.samba.org/) | incremental file sync |
| [p7zip](https://github.com/p7zip-project/p7zip) | 7-Zip archiver |

**search / nav / viewers**

| tool | what it is |
|---|---|
| [ripgrep](https://github.com/BurntSushi/ripgrep) | fast recursive grep |
| [fd](https://github.com/sharkdp/fd) | friendly `find` |
| [fzf](https://github.com/junegunn/fzf) | fuzzy finder |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | smarter `cd` |
| [eza](https://github.com/eza-community/eza) | modern `ls` |
| [bat](https://github.com/sharkdp/bat) | `cat` + syntax highlighting |

**git**

| tool | what it is |
|---|---|
| [git](https://git-scm.com/) | version control |
| [git-lfs](https://git-lfs.com/) | large-file storage |
| [gh](https://cli.github.com/) | GitHub CLI |
| [gh-dash](https://github.com/dlvhdr/gh-dash) | PR/issue dashboard — `gh` extension, run `gh dash` (`ghd`) |
| [lazygit](https://github.com/jesseduffield/lazygit) | git TUI |
| [delta](https://github.com/dandavison/delta) | syntax-highlighting diff pager (`git ds` for side by side) |
| [hunk](https://github.com/modem-dev/hunk) | diff reviewer — `dw` shows a branch's changes live, `dw -t` in a new Rex tab |
| [ltui](https://github.com/runpantheon/ltui) | Linear TUI (`tk`); `w` opens the ticket with `work`; asks for an API key on first run |

**dev runtimes / build**

| tool | what it is |
|---|---|
| [node](https://nodejs.org) | Node.js runtime |
| [bun](https://bun.sh) | JS runtime + bundler + PM |
| [pnpm](https://pnpm.io/) | fast JS package manager |
| [tree-sitter](https://github.com/tree-sitter/tree-sitter) | incremental parser |
| [uv](https://docs.astral.sh/uv/) | Python installer/runner; `uvx` for one-off tools |

**editor**

| tool | what it is |
|---|---|
| [neovim](https://neovim.io) | text editor |

**system / disk / containers**

| tool | what it is |
|---|---|
| [btop](https://github.com/aristocratos/btop) | resource monitor |
| [dust](https://github.com/bootandy/dust) | intuitive `du` |
| [duf](https://github.com/muesli/duf/) | disk usage / free |
| [gping](https://github.com/orf/gping) | ping with a graph |
| [lazydocker](https://github.com/jesseduffield/lazydocker) | docker TUI |
| [docker](https://www.docker.com/) | container CLI (talks to the OrbStack VM) |
| [docker-compose](https://docs.docker.com/compose/) | multi-container orchestration |

**data / http / net**

| tool | what it is |
|---|---|
| [jq](https://jqlang.github.io/jq/) | JSON processor |
| [jnv](https://github.com/ynqa/jnv) | interactive `jq` filter builder |
| [fx](https://github.com/antonmedv/fx) | interactive JSON viewer / processor |
| [yq](https://mikefarah.gitbook.io/yq/) | YAML processor |
| [httpie](https://httpie.org/) | human-friendly HTTP client |
| [xh](https://github.com/ducaale/xh) | fast HTTP client (`curl`/`httpie`) |
| [posting](https://github.com/darrenburns/posting) | API client TUI — terminal Postman (`posting`) |
| [doggo](https://github.com/mr-karan/doggo) | DNS client |
| [trippy](https://github.com/fujiapple852/trippy) | traceroute + ping TUI (`trip`) |
| [bandwhich](https://github.com/imsnif/bandwhich) | network usage by process |
| [rclone](https://rclone.org) | sync to/from cloud storage |

**power CLIs**

| tool | what it is |
|---|---|
| [pandoc](https://pandoc.org) | document converter |
| [killport](https://github.com/jkfran/killport) | kill the process on a port |
| [pwgen](https://github.com/tytso/pwgen) | password generator |
| [ast-grep](https://ast-grep.github.io/) | structural code search/rewrite |
| [scc](https://github.com/boyter/scc) | fast code counter |
| [starship](https://starship.rs) | shell prompt |
| [atuin](https://github.com/atuinsh/atuin) | shell history on Ctrl-R (SQLite, stats, sync) |
| [sd](https://github.com/chmln/sd) | `sed` alternative |
| [choose](https://github.com/theryangeary/choose) | human-friendly `cut`/`awk` |
| [viddy](https://github.com/sachaos/viddy) | modern `watch` |
| [hyperfine](https://github.com/sharkdp/hyperfine) | CLI benchmarking |
| [tealdeer](https://github.com/tealdeer-rs/tealdeer) | fast `tldr` pages |

**AI / agent**

codex is a `Brewfile` cask; claude ships its own self-updating installer. `ai-update` drives each one's updater. `cc`
runs Claude Code normally, and `ccx` / `cx` run Claude Code / Codex with permissions
bypassed (`home/config/shell/ai.zsh`). `cxr` has Codex review the current branch
before a PR. `work <branch>` (`wk`) makes a git worktree and opens it in Rex with Claude
and Codex beside lazygit and a live diff; `work -d <ticket>` removes it again. In Claude,
`/boat-test`, `/codex-review`, `/draft-pr` and `/pr-comments` take the branch from there. Claude, Codex
and Copilot read the same instructions, `home/config/agents/AGENTS.md`.

**fetch / pretty**

| tool | what it is |
|---|---|
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | system info (neofetch-like) |
| [glow](https://github.com/charmbracelet/glow) | render markdown in the terminal |
| [mddog](https://github.com/qu8n/mddog) | markdown with real headings, diagrams and images (`mdd`) |
| [gum](https://github.com/charmbracelet/gum) | shell-script UI toolkit |
| [bagels](https://github.com/EnhancedJax/Bagels) | expense tracker TUI (`bagels`) |
| [harlequin](https://harlequin.sh/) | SQL IDE for the terminal (`harlequin`) |

**cloud**

| tool | what it is |
|---|---|
| [awscli](https://aws.amazon.com/cli/) | `aws` CLI — called directly by agents |

**secrets**

Credentials themselves live in 1Password (`op`); these are for secrets committed
to a repo encrypted.

| tool | what it is |
|---|---|
| [age](https://github.com/FiloSottile/age) | modern file encryption |
| [sops](https://github.com/getsops/sops) | encrypted files with age keys |

`.sops.yaml` names the age recipients allowed to decrypt; the private key sits at
`~/.config/sops/age/keys.txt`, is gitignored, and **is not reproducible from this
repo** — back it up, or a fresh machine can restore every config except these.

Nothing is encrypted yet.

**recording / media**

| tool | what it is |
|---|---|
| [asciinema](https://asciinema.org/) | terminal session recorder |
| [ffmpeg](https://www.ffmpeg.org/) | audio/video convert & stream |
| [imagemagick](https://imagemagick.org/) | image convert & edit |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | video/audio downloader (YouTube + 1000s of sites) |

**GUI apps**

| tool | what it is |
|---|---|
| [1password-cli](https://developer.1password.com/docs/cli/) | 1Password CLI (`op`) |
| [zed](https://zed.dev) | code editor |

**fonts & macOS extras**

| tool | what it is |
|---|---|
| [maple-mono](https://github.com/subframe7536/Maple-font) | Maple Mono NF — UI/editor font |
| [nerd-fonts](https://nerdfonts.com/) | Hack |
| [mas](https://github.com/mas-cli/mas) | Mac App Store CLI |

</details>

<details>
<summary><h2>Fork</h2></summary>

**No username to set.** Nothing is account-specific — `install.sh` works off `$HOME`
— so forking is adjusting the `Brewfile` (the casks especially) and the pinned Dock
apps in `macos.sh` to taste.

</details>

<details>
<summary><h2>Theme</h2></summary>

**No switcher command and no rebuild.** Almost every tool detects the terminal's
background colour and autoswitches **Catppuccin** itself (Mocha = dark, Latte =
light):

- **bat** → `--theme=auto` + `--theme-dark`/`--theme-light` (both ship with bat)
- **delta** → `detect-dark-light = auto`
- **btop** → the terminal's own 16 ANSI colours, so it never needs a flavour
- **nvim** → GitHub default light/dark, matching Rex's Merino (nvim detects the terminal background)
- **spf** / **glow** → native dark/light auto-detection
- **Zed** detects the OS appearance natively
- **starship** uses one palette-agnostic config
- **wallpaper** → dynamic `.heic`s, each carrying its own light and dark image (see [Thanks](#thanks))

Toggle the OS appearance — terminal
tools follow live, GUI apps on relaunch.

**One exception, and it's deliberate: [gh-dash](https://github.com/dlvhdr/gh-dash).**
It can't autoswitch — its config takes one colour per role, and lipgloss flattens
adaptive colours to concrete RGB before they reach the terminal, so a configured
ANSI index never survives. It ships two theme files
(`home/config/gh-dash/theme-{mocha,latte}.yml`, appended to a shared base by
`install.sh`) and the `ghd` shell function reads `AppleInterfaceStyle` to pick one at
launch. That's the only shell glue and the only hand-written theme in the repo.
Two honest limits: the flavour is chosen when the dashboard starts, so it won't
follow a switch mid-session, and plain `gh dash` (rather than `ghd`) always gets
Mocha.

</details>

<details>
<summary><h2>⌨️ Keyboard shortcuts</h2></summary>

Two modifier **foundations**, set in Karabiner (`home/config/karabiner/karabiner.json`) on the Logitech MX Keys Mini — everything builds on these:

| Foundation | Keys | Role |
|---|---|---|
| **Hyper** | Right Option → `⌃⌥⇧⌘` | Global namespace — app launch and clipboard history (bound in Tinycast's settings). No app uses all four mods, so nothing collides. |
| **Caps → Ctrl** | `Caps` = `Ctrl`, held or tapped | The comfortable Ctrl for the terminal/editor (nvim, zsh vi-mode). A plain remap — a double-tap-for-Esc rule fires on the ordinary Ctrl-Ctrl of a game and pauses it. |

### Rex

Config: `home/config/rex/init.lua` — check edits with `rex config check`, apply with `rex config reload`.

| Keys | Action |
|---|---|
| `Ctrl-h/j/k/l` | move across Neovim splits and Rex panes (`rex-navigator`; takes over `Ctrl-l` clear-screen in shells) |
| `⌘U` | pick a URL from the pane (`rex-fzf-url`, cloned by hand into `~/.config/rex/plugins`) |
| `⌘J` | tickets opened with `work`, their PR and agents, and each one's next step (`home/config/rex/tickets.lua`) |
| `⌃⌥↑` / `⌃⌥↓` | previous / next Rex tab |
| `⌘R` | resize mode: arrows resize the pane, `⇧` for bigger steps, `=` balances, `Enter` leaves (replaces Rex's default Refresh Sessions) |

### Neovim — leader `Space`

Stock **LazyVim** keymaps plus a few rebinds: `Ctrl-h/j/k/l` navigates nvim splits, `<leader>_` opens superfile as a file picker (`--chooser-file`, see `lua/config/keymaps.lua`). `Space` opens which-key. See the [LazyVim keymaps](https://www.lazyvim.org/keymaps).

### superfile & Lazygit

- **superfile** (`spf`): `e` opens the file in nvim, `z` the zoxide jump modal, `Q` quits and cd's the shell there. (`home/config/superfile/config.toml`)
- **Lazygit**: stock defaults. (`home/config/lazygit/config.yml`)

### Shell — zsh vi-mode + fzf

| Keys | Action |
|---|---|
| `Ctrl+R` | shell history search (Atuin — SQLite, stats, exit codes, optional sync) |
| `Ctrl+T` · `Alt+C` | insert file/dir path · cd into a dir |
| `Tab` | fzf-tab completion (with previews) |
| `Esc` · `v` | vi normal mode · edit command in `$EDITOR` |
| `Ctrl+A/E` · `Ctrl+K/U/W` · `Ctrl+Y` | line start/end · kill line/line-back/word · yank |

Aliases: `ls`→eza · `cat`→bat · `lt` tree · `cd`→zoxide · `spf` file manager · `v`/`n` nvim · `lg` lazygit · `g` + git shorthands. Type **`help`** for a colour cheatsheet of the modern-CLI replacements. Source: `home/config/shell/*.zsh`.

</details>

<details>
<summary><h2>Notes</h2></summary>

- **Scope = your daily tools only.** Per-client CLIs are out of scope by design —
  they belong in a private per-client `Brewfile` (installed globally), with only the
  env vars and helper scripts scoped by direnv — not here.
- **Homebrew is additive** — `brew bundle` installs what's missing and never removes
  or upgrades; a formula or cask installed by hand stays until you prune it
  (`make outdated` lists them, `brew bundle cleanup --force` removes them).
- **Wallpaper** — shuffled from `wallpaper/mac/` at login and hourly by the
  `dotfiles.wallpaper-shuffle` launchd agent that `install.sh` installs
  (`home/bin/wallpaper-shuffle`; run it by hand to reroll). The first run may prompt
  to allow controlling System Events so it can set the desktop picture — approve once.
- **Touch ID for `sudo` + Guest login off** — root-owned, so `macos.sh` doesn't run
  them; they're one-time `sudo` one-liners at the bottom of that file.

</details>

<details>
<summary><h2>Roadmap</h2></summary>

- [ ] Verify `bootstrap.sh` → `install.sh` end to end on a fresh Mac; so far it was
  migrated in place

</details>

<details>
<summary><h2>Links</h2></summary>

**macOS**

- [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile) — the `Brewfile` format and `brew bundle` subcommands
- [formulae.brew.sh](https://formulae.brew.sh) — find a formula or cask name
- [macos-defaults.com](https://macos-defaults.com) — reference for the `defaults write` keys in `macos.sh`

**Per-client toolchains**

- [direnv](https://direnv.net) — auto-loads a client's environment on `cd`

**Tools**

- [Neovim](https://neovim.io) / [LazyVim](https://www.lazyvim.org) · [superfile](https://superfile.dev) · [lazygit](https://github.com/jesseduffield/lazygit)
- [Starship](https://starship.rs) · [zoxide](https://github.com/ajeetdsouza/zoxide) · [fzf](https://github.com/junegunn/fzf) · [fzf-tab](https://github.com/Aloxaf/fzf-tab) · [eza](https://eza.rocks) · [bat](https://github.com/sharkdp/bat) · [ripgrep](https://github.com/BurntSushi/ripgrep) · [fd](https://github.com/sharkdp/fd) · [delta](https://github.com/dandavison/delta)

**Theme**

- [Catppuccin](https://catppuccin.com) — the Mocha/Latte palette every tool follows
- [BasicAppleGuy](https://basicappleguy.com) — the *Topographic Amoeba* wallpapers in `wallpaper/`

</details>

<details>
<summary><h2>Thanks</h2></summary>

- **[BasicAppleGuy](https://basicappleguy.com)** for the
  [*Topographic Amoeba*](https://basicappleguy.com/basicappleblog/topographic-amoeba)
  collection in [`wallpaper/`](wallpaper) — six wallpapers offered free and in full
  resolution. The Mac files are dynamic HEICs, so each one carries its own light and
  dark image and macOS swaps between them with the system appearance; `wallpaper-shuffle`
  just picks which of the six is up. If you use them, consider
  [supporting the work](https://basicappleguy.com/basicappleblog/topographic-amoeba).
- **[Catppuccin](https://catppuccin.com)** for the palette every tool in here follows.

</details>
