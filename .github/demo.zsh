# Shell for demo.tape: a throwaway clone with one edit, and no history, so the
# recording shows nothing private.
DEMO=$(mktemp -d)
git clone -q . $DEMO/dotfiles && cd $DEMO/dotfiles
source ~/.config/zsh/.zshenv
source ~/.config/zsh/.zshrc
# atuin would suggest and record real commands.
add-zsh-hook -d precmd _atuin_precmd; add-zsh-hook -d preexec _atuin_preexec
ZSH_AUTOSUGGEST_STRATEGY=()
HISTFILE=; fc -p
git switch -qc demo
sed -i '' "s/^alias top='btop'/alias top='btop' # prettier than top\nalias du='dust'/" home/config/shell/aliases.zsh
clear
