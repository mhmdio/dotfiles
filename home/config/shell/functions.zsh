# Scale to 1080p tall, width from the source aspect. `-2` (not `-1`) keeps the
# width even, which H.264 4:2:0 requires. A fixed 1920:1080 instead encodes
# every input into that exact box and leans on a non-square SAR to display it
# right — wasted bitrate, and wrong on anything that ignores SAR.
transcode-video-1080p() {
  ffmpeg -i "$1" -vf scale=-2:1080 -c:v libx264 -preset fast -crf 23 -c:a copy "${1%.*}-1080p.mp4"
}

# Re-encode to HEVC at the SOURCE resolution — this does not scale anything, so
# feed it 4K if you want 4K out. Slower preset and a real audio encode, for
# archiving rather than sharing.
transcode-video-hevc() {
  ffmpeg -i "$1" -c:v libx265 -preset slow -crf 24 -c:a aac -b:a 192k "${1%.*}-optimized.mp4"
}

# Transcode any image to JPG image that's great for shrinking wallpapers
img2jpg() {
  local img="$1"
  shift

  magick "$img" "$@" -quality 95 -strip "${img%.*}-converted.jpg"
}

# Transcode any image to JPG image that's great for sharing online without being too big
img2jpg-small() {
  local img="$1"
  shift

  magick "$img" "$@" -resize 1080x\> -quality 95 -strip "${img%.*}-small.jpg"
}
# Transcode any image to JPG image that's great for sharing online without being too big
img2jpg-medium() {
  local img="$1"
  shift

  magick "$img" "$@" -resize 1800x\> -quality 95 -strip "${img%.*}-medium.jpg"
}

# Transcode any image to compressed-but-lossless PNG
img2png() {
  local img="$1"
  shift

  magick "$img" "$@" -strip -define png:compression-filter=5 \
    -define png:compression-level=9 \
    -define png:compression-strategy=1 \
    -define png:exclude-chunk=all \
    "${img%.*}-optimized.png"
}

# SSH Port Forwarding Functions
fip() {
  [[ $# -lt 2 ]] && echo "Usage: fip <host> <port1> [port2] ..." && return 1
  local host="$1" port
  shift
  for port in "$@"; do
    ssh -f -N -L "$port:localhost:$port" "$host" && echo "Forwarding localhost:$port -> $host:$port"
  done
}

dip() {
  [[ $# -eq 0 ]] && echo "Usage: dip <port1> [port2] ..." && return 1
  local port
  for port in "$@"; do
    pkill -f "ssh.*-L $port:localhost:$port" && echo "Stopped forwarding port $port" || echo "No forwarding on port $port"
  done
}

lip() {
  # pgrep -a (full command line) is Linux-only — macOS pgrep silently ignores it.
  # Resolve PIDs, then ps each so both platforms show the full forward command.
  local pid found=0
  for pid in $(pgrep -f "ssh.*-L [0-9]+:localhost:[0-9]+"); do
    found=1; ps -o pid=,args= -p "$pid"
  done
  (( found )) || echo "No active forwards"
}

# AI coding tools — `cc`/`ccx`/`cx` and `ai-update` — live in ~/.config/shell/ai.zsh

# Open (or reuse) the work session in Rex: code, git (lazygit beside a live
# diff), worker (Claude) and reviewer (Codex) tabs.
#   work            WORK_DIR, in the WORK_SESSION session
#   work <dir>      another folder
#   work <branch>   its worktree, made from the remote's default branch if new, in
#                   a session named after the ticket: you/abc-12-fix-it -> abc-12,
#                   so `work abc-12` opens it again, with its last chats. New
#                   chats get the ticket id, their role and how to reach each
#                   other, then stand by
#   work -d <name>  done: remove that worktree, its branch if merged, and its session
work() {
  emulate -L zsh
  if [[ $1 == (-h|--help) ]]; then
    print -r -- "wk                 open the main checkout
wk <branch>        make the branch's worktree, or open it if it exists
wk <ticket>        open a ticket again, with its last chats
wk <folder>        open another folder
wk -d <ticket>     done: remove the worktree, its branch if merged, its sandbox and session

Repo:  WORK_DIR (now ${WORK_DIR:-set in ~/Developer/devenv/work.zsh, or this folder})
Tabs:  code, git, worker (Claude), reviewer (Codex)
Then, in worker:  /boat-test, /codex-review, /draft-pr, /pr-comments
Or ⌘J in Rex for a menu of all this"
    return
  fi
  [[ $1 != -* || $1 == -d ]] || { print -u2 "work: unknown option $1 (see work --help)"; return 1; }
  local finish; [[ $1 == -d ]] && { finish=1; shift; }
  # Machine-specific WORK_SESSION and WORK_DIR live outside this repo.
  local WORK_SESSION=$WORK_SESSION WORK_DIR=$WORK_DIR
  local defaults=$HOME/Developer/devenv/work.zsh
  [[ -r $defaults ]] && source $defaults
  local name=${WORK_SESSION:-work}
  local dir=${1:-${WORK_DIR:-$PWD}}
  (( ${+commands[rex]} )) || { print -u2 "work: run this inside a Rex terminal"; return 1; }
  if [[ -n $finish ]]; then
    _work_done "$1" "${WORK_DIR:-$PWD}" "$2"; return
  fi
  if [[ -n $1 && ! -d $1 && $1 != [/.]* ]]; then
    _work_tree "$1" "${WORK_DIR:-$PWD}" || return 1
    name=$reply[1] dir=$reply[2]
  fi
  [[ -d $dir ]] || { print -u2 "work: no such directory: $dir"; return 1; }

  local session
  session=$(rex session ls --json | jq -r --arg n "$name" 'first(.sessions[] | select(.label == $n) | .session_id) // empty') || return 1

  if [[ -z $session ]]; then
    local out block tab cmd
    out=$(rex new "$name" -c "$dir" --window code --json) || return 1
    session=$(jq -r '.session_id' <<<"$out")
    block=$(jq -r '.initial_windows[0].block_ids[0]' <<<"$out")
    rex send -s "$session" -b "$block" 'nvim .' && rex send-key -s "$session" -b "$block" enter

    local worker=claude reviewer='codex --approve-for-me'
    if [[ $name =~ '^[A-Za-z]+-[0-9]+$' ]]; then
      local id=${(U)name} notes
      # In the worktree's git dir, so never committed and gone with the worktree.
      notes=$(git -C "$dir" rev-parse --absolute-git-dir) || return 1
      # ltui runs `work` with the ticket's title and text in LINEAR_PROMPT.
      [[ $LINEAR_ISSUE_IDENTIFIER == $id && -n $LINEAR_PROMPT ]] && print -r -- "$LINEAR_PROMPT" >$notes/ticket.md
      _work_prompt $id worker Codex reviewer 'You make the changes.' $notes/ticket.md >$notes/worker.md
      _work_prompt $id reviewer Claude worker 'You review and never edit files.' $notes/ticket.md >$notes/reviewer.md
      # Reopen this folder's last chat; both CLIs fail when there is none.
      worker="claude --continue || $worker \"\$(<${(q)notes}/worker.md)\""
      reviewer="codex resume --last --approve-for-me || $reviewer \"\$(<${(q)notes}/reviewer.md)\""
    fi

    # --approve-for-me is Codex's auto mode; Claude's is the default in its settings.
    # Commands are typed into a shell so direnv loads and quitting keeps the tab.
    for tab cmd in git lazygit worker "$worker" reviewer "$reviewer"; do
      out=$(rex window new -s "$session" -c "$dir" --focus=false --json "$tab") || return 1
      block=$(jq -r '.block_ids[0]' <<<"$out")
      if [[ $tab == git ]]; then
        out=$(rex split -s "$session" -b "$block" -c "$dir" --focus=false --json) || return 1
        out=$(jq -r '.block_ids[0]' <<<"$out")
        rex send -s "$session" -b "$out" dw && rex send-key -s "$session" -b "$out" enter
      fi
      rex send -s "$session" -b "$block" "$cmd" && rex send-key -s "$session" -b "$block" enter
    done
  fi

  # While the quick terminal shows, the main window ignores the switch, so hide it.
  local here=$(rex whoami --json 2>/dev/null | jq -r '.session_id // empty')
  if [[ -n $here ]] && rex session ls --json | jq -e --arg s "$here" 'any(.sessions[]; .session_id == $s and .label == "quick-terminal")' >/dev/null; then
    rex do client.quick_terminal.toggle >/dev/null && open -a Rex && sleep 0.3
  fi
  rex do session.select session_id="$session" >/dev/null 2>&1 ||
    print "work: session '$name' is ready; switch to it in Rex"
}

# First prompt for an agent in `work`: ID ROLE OTHER-AGENT OTHER-TAB DUTY TICKET-FILE.
# The sleep keeps Codex from taking the Enter as part of a paste.
_work_prompt() {
  local details="I will give you the details, so do not look the ticket up."
  [[ -s $6 ]] && details="The ticket is below. It is background, not a go-ahead."
  print -r -- "$1: you are the $2. $5 $3 is the $4, in the Rex tab \"$4\" of this session." \
    "See its screen with: rex capture -w $4 --trim." \
    "Message it only when I ask: rex send -w $4 TEXT; sleep 1; rex send-key -w $4 enter." \
    "$details For now stand by: run nothing, say you are ready and wait for me."
  [[ -s $6 ]] && print -r -- $'\n'"<ticket>"$'\n'"$(<$6)"$'\n'"</ticket>"
  return 0
}

# Find or make BRANCH's worktree of the repo at DIR; sets reply=(short-name path).
_work_tree() {
  emulate -L zsh
  setopt extended_glob
  local branch=$1 repo=$2 name=${1:t} root dir base
  local -a match mbegin mend
  [[ ${(L)name} == (#b)([a-z]##-[0-9]##)(-*|) ]] && name=$match[1]
  # The first worktree listed is the main checkout, even from inside another one.
  root=$(git -C "$repo" worktree list --porcelain 2>/dev/null) || { print -u2 "work: not a git repo: $repo"; return 1; }
  root=${${root%%$'\n'*}#worktree }
  dir=$HOME/Developer/worktrees/${root:t}/$name

  if [[ -d $dir ]]; then
    local have=$(git -C "$dir" branch --show-current)
    if [[ $branch != $name && $have != $branch ]]; then
      print -u2 "work: $dir is on '$have', not '$branch'"; return 1
    fi
  else
    git check-ref-format --branch "$branch" >/dev/null 2>&1 || { print -u2 "work: not a folder or a branch name: $branch"; return 1; }
    git -C "$root" fetch -q origin || return 1
    if git -C "$root" show-ref -q "refs/heads/$branch" "refs/remotes/origin/$branch"; then
      git -C "$root" worktree add "$dir" "$branch" || return 1
    else
      base=$(git -C "$root" symbolic-ref --short refs/remotes/origin/HEAD) || return 1
      git -C "$root" worktree add --no-track -b "$branch" "$dir" "$base" || return 1
    fi
    # The ignored files the repo lists for new worktrees, such as .env.
    if [[ -f $dir/.worktreeinclude ]] && (( ${+commands[wt]} )); then
      wt -C "$dir" step copy-ignored --require-include || print -u2 "work: could not copy the .worktreeinclude files"
    fi
  fi
  reply=("$name" "$dir")
}

# `work -d NAME [-y]`. wt refuses when files are uncommitted and keeps an unmerged
# branch. -y deletes the ticket's Boat sandbox without asking.
_work_done() {
  emulate -L zsh
  local name=$1 repo=$2 yes=$3 root dir session boxes
  root=$(git -C "$repo" worktree list --porcelain 2>/dev/null) || { print -u2 "work: not a git repo: $repo"; return 1; }
  root=${${root%%$'\n'*}#worktree }
  dir=$HOME/Developer/worktrees/${root:t}/$name
  [[ -n $name && $name != */* && -d $dir ]] || { print -u2 "work: no worktree called '$name' in ${dir:h}"; return 1; }
  git -C "$root" fetch -q origin || return 1
  wt -C "$root" remove --foreground "$dir" || return 1
  if (( ${+commands[boat]} && ${+commands[ticket]} )); then
    boxes=$(WORK_DIR=$root ticket boxes "$name") || print -u2 "work: could not check for a Boat sandbox"
  fi
  if [[ -n $boxes ]]; then
    if [[ $yes == -y ]] || { [[ -t 0 ]] && read -q "?Delete its Boat sandbox ${boxes//$'\n'/, } and everything in it? [y/N] "; }; then
      print "\nDeleting its Boat sandbox"
      WORK_DIR=$root ticket unbox "$name" >/dev/null || print -u2 "work: could not delete $boxes"
    else
      print "work: kept the Boat sandbox ${boxes//$'\n'/, }"
    fi
  fi
  session=$(rex session ls --json | jq -r --arg n "$name" 'first(.sessions[] | select(.label == $n) | .session_id) // empty')
  # Last, as this may be running in that session.
  [[ -z $session ]] || rex session kill "$session"
}

# Live diff of everything this branch changed (`git changes`), for a tab beside
# the agents. Refreshes itself; q quits, F1 lists the keys.
# Restart it after the Mac switches between light and dark.
#   dw [base]      here (base: the remote's default branch)
#   dw -t [base]   in a new Rex tab
dw() {
  emulate -L zsh
  local tab; [[ $1 == -t ]] && { tab=1; shift; }
  local base=${1:-}
  git rev-parse --is-inside-work-tree &>/dev/null || { print -u2 "dw: not in a git repo"; return 1; }
  if [[ -n $base ]] && ! git rev-parse -q --verify "$base^{commit}" >/dev/null; then
    print -u2 "dw: no such branch or commit: $base"; return 1
  fi

  if [[ -n $tab ]]; then
    local out block
    out=$(rex window new -c "$PWD" --json diff) || return 1
    block=$(jq -r '.block_ids[0]' <<<"$out")
    rex send -b "$block" "dw${base:+ ${(q)base}}" && rex send-key -b "$block" enter
    return
  fi

  # diffnav has one theme for both appearances, so pick it at launch, like ghd.
  local opt git_params=$GIT_CONFIG_PARAMETERS
  local -x DIFFNAV_THEME=catppuccin_mocha DIFFNAV_USE_USER_DELTA_THEME=0
  local -x GIT_CONFIG_PARAMETERS=$git_params
  if [[ $OSTYPE == darwin* ]] && [[ $(defaults read -g AppleInterfaceStyle 2>/dev/null) != Dark ]]; then
    # It darkens the diff colours of every theme, so in light mode delta's own
    # config draws the diff instead, with GitHub's light colours on top.
    DIFFNAV_THEME=catppuccin_latte DIFFNAV_USE_USER_DELTA_THEME=1
    for opt in light=true syntax-theme=GitHub wrap-right-percent=1 hunk-header-style=omit \
      'plus-style=syntax #e6ffec' 'plus-emph-style=syntax #abf2bc' \
      'minus-style=syntax #ffebe9' 'minus-emph-style=syntax #ffc0bb'; do
      GIT_CONFIG_PARAMETERS+="${GIT_CONFIG_PARAMETERS:+ }'delta.${opt%%=*}'='${opt#*=}'"
    done
  fi
  local view=--side-by-side; (( COLUMNS < 140 )) && view=--unified # s switches
  diffnav $view --watch-cmd "git changes${base:+ ${(q)base}}" --watch-interval 3s
}

# hcloud with its token read from 1Password on each call, so none is kept on disk.
hcloud() {
  local token
  token=$(op read --account my.1password.com "op://tpfxbto4uhqcrhclkuejbgkzlm/tpmhh5npotjxdareijkpyxbkda/credential") || return 1
  HCLOUD_TOKEN=$token command hcloud "$@"
}
