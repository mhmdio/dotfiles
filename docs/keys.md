# Keyboard shortcuts

The keys I set up, and the ones I use most. For commands, type `help`.

## Two keys everything builds on

[Karabiner](../home/config/karabiner/karabiner.json) changes these:

| Press | Get | For |
|---|---|---|
| **Right Option** | Hyper (`⌃⌥⇧⌘`) | opening apps; no app uses all four, so nothing collides |
| **Caps Lock** | `Ctrl` | the terminal and Neovim |

## Mac

Set in [`macos.sh`](../macos.sh).

| Keys | Do |
|---|---|
| `⌘Space` | open Tinycast, in place of Spotlight |
| `Hyper R` | Rex |
| `Hyper C` | Ardia |
| `Hyper A` | Claude |
| `Hyper S` | Slack |
| `Hyper L` | Linear |
| `Hyper O` | Obsidian |
| `Hyper M` | Mail |
| `Hyper 1` | 1Password |
| `` Hyper ` `` | clipboard history |
| `Hyper Space` | switch between English and Arabic |

## Windows

Rectangle, all on `⌥⌘`:

| Keys | Put the window |
|---|---|
| `⌥⌘` arrows | on that half |
| `⌥⌘U` `I` `J` `K` | in a corner |
| `⌥⌘D` `F` `G` | in the first, middle or last third |
| `⌥⌘E` `R` `T` | in the first, middle or last two thirds |
| `⌥⌘Enter` | full size (`⇧` for almost) |
| `⌥⌘C` | in the center |
| `⌥⌘=` `-` | larger or smaller |
| `⌥⌘Delete` | back where it was |

## Rex

Set in [`init.lua`](../home/config/rex/init.lua). Check an edit with `rex config check`, apply it with `rex config reload`.

| Keys | Do |
|---|---|
| `⌘J` | my tickets, and the next step for each |
| `⌃⌥↑` `⌃⌥↓` | previous or next tab |
| `Ctrl-h` `j` `k` `l` | move between Rex panes and Neovim splits |
| `⌘R` | resize panes: arrows, `⇧` for bigger steps, `=` to even out, `Enter` to stop |
| `⌘U` | pick a link from the screen |

> [!NOTE]
> `⌘U` needs the `rex-fzf-url` plugin, which I clone by hand into `~/.config/rex/plugins`. Moving between panes needs Neovim opened once, to install its plugin.

## Shell

zsh in vi mode, with fzf and Atuin.

| Keys | Do |
|---|---|
| `Ctrl-R` | search history |
| `Ctrl-T` | insert a file path |
| `Alt-C` | go to a folder |
| `Tab` | complete, with a preview |
| `↑` `↓` | history that starts with what I typed |
| `Esc` then `v` | edit the command in Neovim |
| `Ctrl-A` `Ctrl-E` | start or end of the line |
| `Ctrl-U` `Ctrl-K` `Ctrl-W` | delete to the start, to the end, or one word |
| `Ctrl-Y` | paste what I deleted |

## Neovim and superfile

Neovim has the [LazyVim keys](https://www.lazyvim.org/keymaps); `Space` shows them.

| Where | Keys | Do |
|---|---|---|
| **Neovim** | `Space _` | pick a file with superfile |
| **superfile** | `e` | open the file in Neovim |
| **superfile** | `z` | jump to a folder I use often |
| **superfile** | `Q` | quit, and take the shell to that folder |
