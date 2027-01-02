# A day in the terminal

One ticket, from Linear to merged, without leaving [Rex](https://www.superlogical.com/rex).
Claude writes, Codex reviews, and I decide.

```mermaid
flowchart LR
  A["tk<br/>pick"] --> B["wk<br/>open"] --> C["Claude<br/>writes"] --> D["Boat<br/>tests"] --> E["Codex<br/>reviews"] --> F["pr<br/>merge"]
```

| Type | To |
|---|---|
| `tk` | see my Linear tickets |
| `wk` | work on one |
| `pr` | see my pull requests |
| `help` | see everything else |

## 1. Pick a ticket

```sh
tk
```

`j` and `k` move, `enter` reads the ticket, `n` makes a new one. **`w` starts work on it.**

## 2. The ticket opens by itself

`w` makes a git worktree on the ticket's branch and a Rex session with five tabs:

| Tab | Runs | For |
|---|---|---|
| **code** | `nvim` | reading and small edits |
| **git** | `lazygit` | committing and undoing |
| **diff** | `dw` | the whole branch, live |
| **worker** | Claude | making the change |
| **reviewer** | Codex | reviewing it |

Both agents have already read the ticket. They wait for me.

From any shell, by branch or by ticket:

```sh
wk me/abc-12-fix-login   # new, or open it if it exists
wk abc-12                # back to it later, with both chats
```

## 3. Let Claude work

In **worker**:

```text
go
```

In **diff**, `dw` shows each change as Claude makes it. When I want a closer look:

```sh
git ds            # side by side
rg "login" src    # where else is it used?
lg                # stage, commit, undo
```

## 4. Test it away from my Mac

In **worker**:

```text
/boat-test
```

Or from a shell in the worktree, with any command:

```sh
ticket box 'make test'
```

Each ticket has its own cloud sandbox. It gets my uncommitted changes too, and sleeps when I stop using it.

## 5. Get a second opinion

In **worker**:

```text
/codex-review
```

Claude commits and asks Codex in the next tab. Then it shows me each finding and waits.

> [!NOTE]
> The agents talk through the terminal, so I can read all of it:
> `rex capture -w reviewer --trim`

## 6. Ship it

In **worker**:

```text
/draft-pr
```

Then, in any shell:

```sh
pr
```

| Key | Does |
|---|---|
| `d` | show the diff |
| `w` | watch the checks |
| `W` | mark it ready for review |
| `m` | merge |

Review comments? `/pr-comments` has Claude judge each one before I answer.

## 7. Clean up

```sh
wk -d abc-12
```

This removes the worktree, the merged branch, the sandbox and the session.

> [!TIP]
> It stops if files are uncommitted, and keeps a branch that isn't merged.

## Moving around

| Keys | Do |
|---|---|
| `⌃⌥↑` `⌃⌥↓` | previous or next tab |
| `⌘R` | resize panes with the arrows |
| `⌘J` | all of the above, from a menu |
