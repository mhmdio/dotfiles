export EDITOR="nvim"
export VISUAL="$EDITOR"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
# PATH order (~/.local/bin, Homebrew, …) is owned by path.zsh.
# Obsidian ships its CLI inside the .app bundle.
[[ "$OSTYPE" == darwin* ]] && export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"
# zsh history (HISTFILE/HISTSIZE/SAVEHIST): home/zsh/zshrc on the Mac,
# programs.zsh.history in home/shared.nix on Linux

# fzf env vars (FZF_*) + integration live in ~/.config/shell/fzf.zsh
