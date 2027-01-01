# Working rules

A repo's own AGENTS.md or CLAUDE.md wins over this file.

## Work

- Prefer the simpler fix and fewer tools.
- Check the official docs for the version in use before calling an option wrong.
- Comment only what the code can't say: one line, the why.
- Say what you tested, what failed and what you didn't test.

## Replies

- Use bullet points when there is more than one thing to say: progress updates, plans, findings and summaries. One point per bullet, not a paragraph that packs them together.
- A single point stays one plain sentence.

## Git

- Commit or push only when I ask, and only after testing.
- One change per commit. Short, lowercase, imperative subject.
- Never force-push or merge a PR unless I ask.
- Claude: before opening a PR, commit, then run `cxr` (where it's missing, `codex review --base origin/main`). Fix real problems and tell me what you skipped.

## Browser (Ardia)

On my Mac, use the `ardia` CLI for web pages, above all when they need my logins. Don't browse with Playwright, Chrome or another browser unless I ask; a repo's own browser tests are fine. Guide: `ardia --skill`.

Keep your tabs in one group named after the task, so I can follow them:

- Start: `ardia groups create --url <url> --name "<ticket or task>" --icon 🤖 --unpinned --json`. Keep the group id and tab id it returns.
- Work in that tab: `ardia browse tab <tab-id>`, then `ardia browse ...`.
- More tabs: `ardia tabs open <url> --group <group-id>`. Tabs opened with `ardia browse open` or a script land in the group I'm using, so move them: `ardia tabs move <tab-id> --group <group-id>`.
- Never rename, move or close my groups and tabs. Use ids, not names.
- When done: `ardia groups close <group-id>`, unless I should look at the result.

Reading a page with `ardia browse read <url>` needs no group.

## Secrets (OneCLI)

OneCLI lets you call services such as GitHub without seeing the key. This applies inside Boat sandboxes too.
Before you use it, tell me on its own line, starting with 🔑, which service and what for: `🔑 Reading a private GitHub repo through OneCLI`. Use the same 🔑 line for the result, or if OneCLI refuses.
Never print, log or commit a token, or put one in a command's arguments.

## Cloud sandboxes (Boat)

Already inside a Boat sandbox (`/home/user/.ascii` exists)? Skip this section and run everything here.

Use a Boat sandbox for builds, tests, untrusted code, Docker, and long jobs. Never run them on this computer.
Exception: projects that need macOS or Xcode (Swift/SwiftUI/AppKit apps) build and test locally.
Before you use one, tell me on its own line, starting with ⛵, what you will do there: `⛵ Running the tests in a Boat sandbox`. Use the same ⛵ line for the result.
Docs: https://docs.boat.dev/llms.txt. Prices and limits: run `boat limits`; never quote prices from memory.

- Create: `id=$(boat new --json | jq -r 'select(.event=="ready") | .id')`
- One-shot job: `boat run --push . -- npm test` (new sandbox, run, cost, delete; exits with the test exit code)
- Untrusted code: add `--environment untrusted` to `boat new` or `boat run`. The default environment puts the user's GitHub, Claude and Codex logins in the sandbox; this one has none. Never push secrets into it.
- Run: `boat exec "$id" --cwd my-app "npm test"` (30 s timeout; `--timeout 0` = no limit)
- Server: `boat exec "$id" --detach "npm run dev"`, then `boat exec "$id" --status <pid>`
- Copy files: `boat push "$id" ./my-app` (git-tracked files, to /home/user/my-app) or clone the repo inside the sandbox
- Public URL for a port: `boat ssh "$id" "host 3000 --private"`
- Always pass the sandbox id. `current` does not work in a non-interactive shell.
- When done: `boat stop "$id"` (keeps the disk for at least 14 days) or `boat delete "$id" --yes` (erases it)
