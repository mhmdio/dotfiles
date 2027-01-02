# ============================================================================
# dotfiles — repo operations (macOS): Homebrew (Brewfile) + install.sh symlinks.
#
#   make            # list every target
#   make apply      # install packages + apply configs
#   make home       # configs only — no package changes
# ============================================================================

.DEFAULT_GOAL := help
.PHONY: help apply switch home macos outdated check lint test update gc cleanup \
        bootstrap demo

help: ## List every target
	@printf '\n  \033[1mdotfiles\033[0m — make targets\n\n'
	@awk 'BEGIN{FS=":.*## "} /^[a-z0-9_-]+:.*## /{printf "  \033[36m%-13s\033[0m %s\n",$$1,$$2}' $(MAKEFILE_LIST)
	@printf '\n'

# ── apply ───────────────────────────────────────────────────────────────────
apply: ## Install packages + apply configs (Brewfile + links)
	./install.sh

switch: apply ## Alias for `apply`

home: ## Configs only, no package changes (relink)
	./install.sh --no-brew

macos: ## Re-apply macOS defaults — Dock, Finder, keyboard, trackpad (macos.sh)
	./macos.sh

outdated: ## What Homebrew would upgrade, and what's installed but not in the Brewfile
	brew outdated
	@echo "── installed but not declared in Brewfile (remove: brew bundle cleanup --force):"
	@brew bundle cleanup --file Brewfile || true

# ── maintain ────────────────────────────────────────────────────────────────
check: lint test ## Everything CI runs — lint + tests

lint: ## shellcheck the scripts
	shellcheck bootstrap.sh install.sh macos.sh home/bin/wallpaper-shuffle home/bin/ticket

test: ## Isolated bootstrap/shell regressions — nothing is installed
	python3 tests/test_workflows.py

update: ## brew update + upgrade, then the nvim plugins
	brew update
	brew upgrade
# nvim's lazy-lock.json links into this checkout, so this writes straight here
# and shows up in `git diff`.
	@if command -v nvim >/dev/null 2>&1; then nvim --headless '+Lazy! update' +qa; \
	 else echo "  nvim not installed — skipped its plugins"; fi
	@git diff --stat -- home/config/nvim/lazy-lock.json | tail -1

gc: ## brew cleanup
	brew cleanup --prune=all

cleanup: ## Reclaim disk — docker prune + go/brew/pnpm caches (skips missing tools)
	@echo "▸ docker prune (skipped if the daemon is down)…"
	-@command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 && docker system prune -a --volumes -f
	@echo "▸ tool caches — go / brew / pnpm (skipped if absent)…"
	-@command -v go   >/dev/null 2>&1 && go clean -cache
	-@command -v brew >/dev/null 2>&1 && brew cleanup --prune=all
	-@command -v pnpm >/dev/null 2>&1 && pnpm store prune

# ── setup ───────────────────────────────────────────────────────────────────
bootstrap: ## Fresh machine / full re-provision (runs ./bootstrap.sh)
	./bootstrap.sh

demo: ## Re-record the README showcase gif (needs vhs: brew install vhs)
	vhs .github/demo.tape
