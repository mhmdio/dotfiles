# Working rules

A repo's own AGENTS.md or CLAUDE.md wins over this file.

## Work

- Prefer the simpler fix and fewer tools.
- Check the official docs for the version in use before calling an option wrong.
- Comment only what the code can't say: one line, the why.
- Say what you tested, what failed and what you didn't test.

## Git

- Commit or push only when I ask, and only after testing.
- One change per commit. Short, lowercase, imperative subject.
- Never force-push or merge a PR unless I ask.
- Claude: before opening a PR, commit, then run `cxr` (where it's missing, `codex review --base origin/main`). Fix real problems and tell me what you skipped.

## Cloud sandboxes (Boat)

Already inside a Boat sandbox (`/home/user/.ascii` exists)? Skip this section and run everything here.

Use a Boat sandbox for builds, tests, untrusted code, Docker, and long jobs. Never run them on this computer.
Exception: projects that need macOS or Xcode (Swift/SwiftUI/AppKit apps) build and test locally.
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
