#!/usr/bin/env bash
# ============================================================================
# dotfiles bootstrap — one command on a fresh Mac:
#
#   curl -fsSL https://raw.githubusercontent.com/mhmdio/dotfiles/main/bootstrap.sh | bash
#
# Xcode CLT → Homebrew → clone → install.sh (Brewfile + links) → macos.sh
#
# Idempotent: re-running refreshes the clone and re-applies.
# ============================================================================
set -euo pipefail

REPO_URL="${DOTFILES_REPO_URL:-https://github.com/mhmdio/dotfiles}"
REPO_DIR="${DOTFILES_DIR:-$HOME/Developer/dotfiles}"

# --- pretty output ----------------------------------------------------------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  B=$'\033[1m'; D=$'\033[2m'; R=$'\033[0m'
  BLUE=$'\033[34m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; CYAN=$'\033[36m'
else
  B=; D=; R=; BLUE=; GREEN=; YELLOW=; CYAN=
fi
step() { printf '\n%s%s▸ %s%s\n' "$B" "$BLUE" "$1" "$R"; }
info() { printf '  %s%s%s\n' "$D" "$1" "$R"; }
ok()   { printf '  %s✓%s %s\n' "$GREEN" "$R" "$1"; }
warn() { printf '  %s!%s %s\n' "$YELLOW" "$R" "$1"; }
banner() {
  printf '\n%s%s  dotfiles%s %s— a set-up Mac, one command%s\n' \
    "$CYAN" "$B" "$R" "$D" "$R"
  printf '%s  ────────────────────────────────────────────────%s\n' "$D" "$R"
}

[ "$(uname -s)" = Darwin ] || { echo "bootstrap.sh is macOS-only" >&2; exit 1; }
banner

# --- Xcode Command Line Tools (git, cc) -------------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  step "Xcode Command Line Tools"
  warn "Accept the GUI prompt, then re-run this script."
  xcode-select --install || true
  exit 1
fi

# --- Homebrew — every package ------------------------------------------------
step "Homebrew"
if [ ! -x /opt/homebrew/bin/brew ] && ! command -v brew >/dev/null 2>&1; then
  info "installing Homebrew…"
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ok "Homebrew installed"
else
  ok "already installed"
fi
command -v brew >/dev/null 2>&1 || eval "$(/opt/homebrew/bin/brew shellenv)"

# --- Clone, or refresh an existing clone to the published state -------------
step "Repo"
# .git is a file in linked worktrees. Require it here so Git cannot discover
# an unrelated parent repository and reset that instead.
if [ ! -e "$REPO_DIR/.git" ]; then
  info "cloning $REPO_URL"
  git clone --quiet "$REPO_URL" "$REPO_DIR"
  ok "cloned → $REPO_DIR"
else
  # Reset (not pull): single force-pushed commit means histories diverge. Guard
  # first — bail rather than discard local work (including untracked files,
  # which reset --hard can overwrite when upstream adds the same path).
  # Override: DOTFILES_FORCE_RESET=1.
  git -C "$REPO_DIR" fetch --quiet origin
  dirty="$(git -C "$REPO_DIR" status --porcelain --untracked-files=all)"
  ahead="$(git -C "$REPO_DIR" rev-list --count origin/main..HEAD)"
  if [ "${DOTFILES_FORCE_RESET:-}" != 1 ] && { [ -n "$dirty" ] || [ "$ahead" != 0 ]; }; then
    warn "local work in $REPO_DIR may be lost by 'git reset --hard origin/main':"
    [ -n "$dirty" ] && printf '%s\n' "$dirty" >&2
    [ "$ahead" != 0 ] && warn "  ($ahead local commit(s) ahead of origin)"
    warn "commit/push your work or stash it with 'git stash -u'; use DOTFILES_FORCE_RESET=1 to discard it."
    exit 1
  fi
  git -C "$REPO_DIR" reset --hard --quiet origin/main
  ok "refreshed $REPO_DIR to origin"
fi
cd "$REPO_DIR"

# --- Activate ----------------------------------------------------------------
step "Activate"
info "Brewfile + config links (install.sh) — first run downloads a lot, be patient"
./install.sh
info "macOS defaults (macos.sh)"
./macos.sh
ok "Mac configured"

# --- Done -------------------------------------------------------------------
printf '\n%s%s  ✓ dotfiles ready%s\n' "$GREEN" "$B" "$R"
info "opening Rex — your terminal…"
open -a Rex 2>/dev/null \
  || warn "Rex is not installed — install it, then open it"
info "configs are live symlinks into the repo; after Brewfile edits run: ${B}./install.sh${R}"
