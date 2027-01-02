# `help` — cheatsheet of the modern CLI tools this machine installs: the legacy
# command each one replaces + a copy-paste example to try. Only tools actually on
# PATH are shown, so it always reflects what's installed. Display-only: gum draws
# the banner, ANSI (gum-palette 256 colours) draws the aligned rows. Learn a tool
# in more depth with `tldr <tool>`.
help() {
  emulate -L zsh
  local tool=$'\e[1;38;5;212m' arrow=$'\e[38;5;245m' ex=$'\e[38;5;117m'
  local hdr=$'\e[1;38;5;223m' subhdr=$'\e[3;38;5;223m' dim=$'\e[38;5;245m' rst=$'\e[0m'

  if command -v gum &>/dev/null; then
    gum style --border rounded --border-foreground 212 --foreground 212 --bold \
      --padding "0 3" --margin "1 0 0 0" "✦  modern CLI cheatsheet"
  else
    print -r -- ""; print -r -- "  ${tool}✦  modern CLI cheatsheet${rst}"
  fi
  print -r -- "  ${dim}what each replaces · a one-liner to try · 'tldr <tool>' for more${rst}"

  # section | command (what you type) | binary to check | replaces | example
  # section || subsection: a smaller heading for the rows below it
  local cur="" sub="" section name check replaces example block=0 rows=0
  local -A icon=(
    'rex keys' 🦖 workflow 🎫 git 🌿 'ai agents' 🤖 'files & nav' 📁 'search & text' 🔍 'system & monitor' 📊
    network 🌐 'http & json' 📦 'shell & docs' 🐚 'tui apps' 💻 media 🎬
  )
  local -i w
  local -a cells plain heights # one entry per section; cells joined by newlines
  while IFS='|' read -r section name check replaces example; do
    [[ -z "$section" || "$section" == \#* ]] && continue
    [[ -z "$name" ]] && { sub="$section|$check"; continue; }
    command -v "$check" &>/dev/null || continue # only list what's installed
    if [[ "$section" != "$cur" ]]; then
      cur="$section"; (( ++block ))
      # zsh counts newer emoji such as 🦖 as 0 wide, so measure two letters instead.
      plain[block]="${icon[$section]:+xx }$section"
      cells[block]="$hdr${icon[$section]:+$icon[$section] }$section$rst" heights[block]=2
    fi
    if [[ "${sub%%|*}" == "$section" ]]; then
      cells[block]+=$'\n'"$subhdr▸ ${sub#*|}$rst" plain[block]+=$'\n'"▸ ${sub#*|}" sub=""
      (( ++heights[block] ))
    fi
    # Slash commands are longer, so they take room from the next column.
    w=9; [[ $name == /* ]] && w=13
    cells[block]+=$'\n'"$tool${(r:w:)name}$rst $arrow← ${(r:26-w:)replaces}${replaces:26-w}$rst $ex$example$rst"
    plain[block]+=$'\n'"${(r:w:)name} ← ${(r:26-w:)replaces}${replaces:26-w} $example"
    (( ++heights[block] ))
  done <<'DATA'
rex keys|⌘J|ticket|typing each step|tickets and their next steps
rex keys|⌃⌥↑ ⌃⌥↓|rex|clicking tabs|previous / next tab
rex keys|⌘R|rex|dragging borders|arrows resize · = evens out
workflow|tk|ltui|Linear website|tk · w opens the ticket
workflow|wk|rex|git worktree|wk <branch> · wk -d abc-12 (done)
workflow|pr|gh|GitHub website|pr · W ready · w checks · m merge
git||review
git|dw|hunk|git diff, live|dw (opens hunk) · dw -t (new Rex tab)
git|hunk|hunk|git show / log|hunk show · hunk log · hunk status
git|delta|delta|git diff|git diff · git ds (side by side)
git||commit
git|lg|lazygit|git add / commit|lg (stage, commit, undo, rebase)
git||worktrees
git|wt|wt|git worktree|wt list · wt remove <branch>
ai agents||terminal
ai agents|cc|claude|Claude, auto mode|cc · cc -c (last chat) · cc -r (pick)
ai agents|ccx|claude|Claude, no checks|ccx (never asks, so take care)
ai agents|cx|codex|Codex, no checks|cx (never asks, so take care)
ai agents|cxr|codex|Codex review|cxr (this branch, before a PR)
ai agents|ai-update|claude|update both|ai-update
ai agents||inside claude
ai agents|/boat-test|claude|local tests|test in the ticket's sandbox
ai agents|/codex-review|claude|cxr|findings in the chat and in diff
ai agents|/pr-draft|claude|gh pr create|push, draft PR, report checks
ai agents|/pr-comments|claude|GitHub page|judge each comment, then wait
files & nav|eza|eza|ls|eza -l --icons --git
files & nav|bat|bat|cat / less|bat README.md
files & nav|fd|fd|find|fd ".zsh$"
files & nav|z|zoxide|cd|z dotfiles
files & nav|spf|spf|Finder / ranger|spf
files & nav|dust|dust|du|dust ~/Downloads
files & nav|duf|duf|df|duf
search & text|rg|rg|grep|rg TODO
search & text|sd|sd|sed|sd foo bar file.txt
search & text|choose|choose|cut / awk|echo a b c | choose 1
search & text|fzf|fzf|fuzzy picker|nvim "$(fzf)"
search & text|ast-grep|ast-grep|grep for code|ast-grep -p 'console.log($A)'
system & monitor|btop|btop|top / htop|btop
system & monitor|viddy|viddy|watch|viddy -n2 date
system & monitor|lzd|lazydocker|docker ps/logs|lzd
system & monitor|scc|scc|cloc / wc -l|scc .
system & monitor|hyperfine|hyperfine|time|hyperfine 'sleep 0.1'
system & monitor|killport|killport|lsof + kill|killport 3000
system & monitor|fastfetch|fastfetch|neofetch|fastfetch
network|doggo|doggo|dig / nslookup|doggo example.com
network|trip|trip|ping / traceroute|sudo trip example.com
network|bandwhich|bandwhich|iftop / nethogs|sudo bandwhich
network|gping|gping|ping|gping example.com
network|rclone|rclone|rsync for cloud|rclone ls remote:
http & json|xh|xh|curl / httpie|xh httpbin.org/get
http & json|jnv|jnv|raw jq|jnv package.json
http & json|fx|fx|jq / less|fx package.json
http & json|posting|posting|Postman|posting
http & json|yq|yq|jq for YAML|yq '.name' f.yaml
shell & docs|starship|starship|PS1 prompt|(already your prompt)
shell & docs|atuin|atuin|Ctrl+R history|press Ctrl-R · atuin stats
shell & docs|tldr|tldr|man|tldr tar
shell & docs|glow|glow|less for .md|glow README.md
shell & docs|mdd|mdd|Markdown preview|mdd README.md · mdd (pick a file)
shell & docs|pandoc|pandoc|doc converter|pandoc in.md -o out.pdf
shell & docs|gum|gum|shell-script UI|gum choose a b c
shell & docs|pwgen|pwgen|password gen|pwgen -s 20 1
tui apps|bagels|bagels|expense tracker|bagels
tui apps|harlequin|harlequin|psql / DB GUI|harlequin file.db
media|yt-dlp|yt-dlp|youtube-dl|yt-dlp -f mp4 <url>
DATA

  # As many columns as fit; each section goes in the shortest, so they read across.
  local width=70 cols col row line n b c
  (( cols = COLUMNS / width, cols = cols < 1 ? 1 : cols > 3 ? 3 : cols ))
  local -a used=(0 0 0)
  local -A grid gap
  for (( b = 1; b <= block; b++ )); do
    for (( col = 1, c = 2; c <= cols; c++ )); do (( used[c] < used[col] )) && col=$c; done
    local -a lines=("${(@f)cells[b]}") bare=("${(@f)plain[b]}")
    for (( n = 1; n <= $#lines; n++ )); do
      (( row = used[col] + n ))
      grid[$row,$col]=$lines[n] gap[$row,$col]=${(m)#bare[n]}
    done
    (( used[col] += heights[b], rows = used[col] > rows ? used[col] : rows ))
  done
  for (( row = 1; row < rows; row++ )); do
    line="  "
    for (( col = 1; col <= cols; col++ )); do
      line+=$grid[$row,$col]
      (( n = width - ${gap[$row,$col]:-0} ))
      (( col < cols )) && line+=${(l:n:)}
    done
    print -r -- "$line"
  done
}
