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

# Open (or reuse) the work session in Rex: code, shell, git and ai tabs.
work() {
  emulate -L zsh
  # Machine-specific WORK_SESSION and WORK_DIR live outside this repo.
  local WORK_SESSION=$WORK_SESSION WORK_DIR=$WORK_DIR
  local defaults=$HOME/Developer/devenv/work.zsh
  [[ -r $defaults ]] && source $defaults
  local name=${WORK_SESSION:-work}
  local dir=${1:-${WORK_DIR:-$PWD}}
  (( ${+commands[rex]} )) || { print -u2 "work: run this inside a Rex terminal"; return 1; }
  [[ -d $dir ]] || { print -u2 "work: no such directory: $dir"; return 1; }

  local session
  session=$(rex session ls --json | jq -r --arg n "$name" 'first(.sessions[] | select(.label == $n) | .session_id) // empty') || return 1

  if [[ -z $session ]]; then
    local out block tab cmd
    out=$(rex new "$name" -c "$dir" --window code --json) || return 1
    session=$(jq -r '.session_id' <<<"$out")
    block=$(jq -r '.initial_windows[0].block_ids[0]' <<<"$out")
    rex send -s "$session" -b "$block" 'nvim .' && rex send-key -s "$session" -b "$block" enter

    # Commands are typed into a shell so direnv loads and quitting keeps the tab.
    for tab cmd in shell '' git lazygit ai claude; do
      out=$(rex window new -s "$session" -c "$dir" --focus=false --json "$tab") || return 1
      block=$(jq -r '.block_ids[0]' <<<"$out")
      [[ -n $cmd ]] && rex send -s "$session" -b "$block" "$cmd" && rex send-key -s "$session" -b "$block" enter
    done
  fi

  rex do session.select session_id="$session" >/dev/null 2>&1 ||
    print "work: session '$name' is ready; switch to it in Rex"
}

# Live diff of everything this branch changed (`git changes`), for a tab beside
# the agents. Refreshes itself and follows light/dark; q quits, F1 lists the keys.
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

  local view=--side-by-side; (( COLUMNS < 140 )) && view=--unified # s switches
  local git_params=$GIT_CONFIG_PARAMETERS style opt
  local -x DIFFNAV_THEME DIFFNAV_USE_USER_DELTA_THEME GIT_CONFIG_PARAMETERS
  local read_style='defaults read -g AppleInterfaceStyle 2>/dev/null'

  # diffnav has one theme for both appearances, so it's picked here, like ghd.
  # When the Mac switches, the next refresh ends diffnav and the loop reopens it.
  while true; do
    style=$(eval $read_style)
    DIFFNAV_THEME=catppuccin_mocha DIFFNAV_USE_USER_DELTA_THEME=0
    GIT_CONFIG_PARAMETERS=$git_params
    if [[ $OSTYPE == darwin* && $style != Dark ]]; then
      # It darkens the diff colours of every theme, so in light mode delta's own
      # config draws the diff instead, with GitHub's light colours on top.
      DIFFNAV_THEME=catppuccin_latte DIFFNAV_USE_USER_DELTA_THEME=1
      for opt in light=true syntax-theme=GitHub wrap-right-percent=1 hunk-header-style=omit \
        'plus-style=syntax #e6ffec' 'plus-emph-style=syntax #abf2bc' \
        'minus-style=syntax #ffebe9' 'minus-emph-style=syntax #ffc0bb'; do
        GIT_CONFIG_PARAMETERS+="${GIT_CONFIG_PARAMETERS:+ }'delta.${opt%%=*}'='${opt#*=}'"
      done
    fi
    diffnav $view --watch-interval 3s --watch-cmd \
      "[ \"\$($read_style)\" = '$style' ] || kill \$PPID; git changes${base:+ ${(q)base}}"
    [[ $(eval $read_style) == $style ]] && return
  done
}

# hcloud with its token read from 1Password on each call, so none is kept on disk.
hcloud() {
  local token
  token=$(op read --account my.1password.com "op://tpfxbto4uhqcrhclkuejbgkzlm/tpmhh5npotjxdareijkpyxbkda/credential") || return 1
  HCLOUD_TOKEN=$token command hcloud "$@"
}
