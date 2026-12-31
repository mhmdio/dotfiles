# AI coding tools — launch aliases + the updater.
# Sourced from ~/.config/shell/all.zsh
#
#   cc             run Claude Code right here, in its default permission mode (auto)
#   ccx / cx       run Claude Code / Codex right here, permission checks off
#   cxr [base]     Codex reviews this branch (base: origin/main)
#   ai-update      update the installed AI CLIs
#
# Worktrees used to live here (`ai <name>` created one and launched a CLI in it).
# Plain `git worktree add` covers it, so the wrapper is gone rather than kept as
# a second, diverging convention.
#
# ─── Tools ───────────────────────────────────────────────────────────────────
# Claude Code .. https://code.claude.com/docs/en/cli-reference
#                full permission: --dangerously-skip-permissions · update: `claude update`
# Codex ........ https://developers.openai.com/codex/developer-commands
#                full permission: --yolo (= --dangerously-bypass-approvals-and-sandbox)
#                update: `brew upgrade --cask codex` — it's a cask (Brewfile)
# ─────────────────────────────────────────────────────────────────────────────

# Run one CLI in the current directory. The x variants bypass permissions.
alias cc='claude'
alias ccx='claude --dangerously-skip-permissions'
alias cx='codex --yolo'

# Second opinion before a PR. Codex reads the code but can't change it.
cxr() {
  git fetch -q origin || return
  codex review --base "${1:-origin/main}" --effort high
}

# ── updates ──────────────────────────────────────────────────────────────────
# Upgrade one tool via its own updater. Skips when the binary is missing.
#   $1 = display name   $2 = binary to check   $3.. = upgrade command
_ai_upgrade_one() {
  local name="$1" bin="$2"; shift 2
  # NB: not `path` — in zsh that's the special array tied to $PATH, and a `local
  # path` would blank PATH inside this function.
  local binpath; binpath="$(command -v "$bin" 2>/dev/null)"
  if [ -z "$binpath" ]; then
    gum style --faint "   ⊘ ${name} not installed — skipped"
    return
  fi
  if gum spin --show-error --spinner dot --title "Upgrading ${name}..." -- "$@"; then
    gum style --faint "   ✅ ${name} done"
  else
    gum style --foreground 1 "   ✗ ${name} failed"
  fi
}

ai-update() {
  command -v gum &>/dev/null || { echo "gum is required (brew install gum)" >&2; return 1; }

  gum style --border rounded --padding "0 1" --bold "🤖 AI Tools Upgrade"

  # Order: Claude Code first, then the rest.
  _ai_upgrade_one "Claude Code" claude   claude update
  _ai_upgrade_one "Codex"       codex    brew upgrade --cask codex

  gum style --bold --foreground 10 "🎉 Done!"
}
