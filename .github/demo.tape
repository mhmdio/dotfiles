# A short tour for the README. Record it with `make demo` (`brew install vhs` first),
# from the repo root. Docs: https://github.com/charmbracelet/vhs

Output .github/demo.gif

Set Shell zsh
Set FontFamily "Maple Mono NF"
Set FontSize 20
Set Width 1400
Set Height 800
# GitHub's dark colors, like Rex and Neovim.
Set Theme { "background": "#0d1117", "foreground": "#e6edf3", "cursor": "#e6edf3", "selection": "#264f78", "black": "#484f58", "red": "#ff7b72", "green": "#3fb950", "yellow": "#d29922", "blue": "#388bfd", "magenta": "#bc8cff", "cyan": "#39c5cf", "white": "#b1bac4", "brightBlack": "#6e7681", "brightRed": "#ffa198", "brightGreen": "#56d364", "brightYellow": "#e3b341", "brightBlue": "#79c0ff", "brightMagenta": "#d2a8ff", "brightCyan": "#56d4dd", "brightWhite": "#ffffff" }
Set Padding 28
Set Framerate 20
Set TypingSpeed 55ms

Hide
Type "source .github/demo.zsh"
Enter
Sleep 4s
Show

# Files
Sleep 500ms
Type "lt home/config/nvim"
Enter
Sleep 2.5s
Type "clear"
Enter

# Search
Type "rg catppuccin -i home/config/bat home/config/zed"
Enter
Sleep 2.5s
Type "clear"
Enter

# The branch's changes, live
Type "dw"
Enter
Sleep 3.5s
Type "q"
Sleep 600ms
Type "clear"
Enter

# Git: stage the edit. Commits stay closed, as they show an email address.
Type "lg"
Enter
Sleep 2.5s
Down@400ms 1
Sleep 800ms
Space
Sleep 1.8s
Type "q"
Sleep 600ms
Type "clear"
Enter

# Editor
Type "v home/config/shell/aliases.zsh"
Enter
Sleep 3s
Down@70ms 18
Sleep 1.5s
Escape
Type ":q!"
Enter
Sleep 800ms
