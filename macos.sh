#!/usr/bin/env bash
# ============================================================================
# macOS preferences — what nix-darwin's `system.defaults` used to apply. They
# live in preference plists and persist on their own, so this only needs to run
# on a fresh Mac or after changing a value here. Some take effect at next login.
#
#   ./macos.sh
# ============================================================================
set -euo pipefail
[ "$(uname -s)" = Darwin ] || { echo "macos.sh is macOS-only" >&2; exit 1; }

dw() { defaults write "$@"; }

# ── Dock (left edge, autohide, no recents) ──────────────────────────────────
dw com.apple.dock autohide -bool true
dw com.apple.dock orientation -string left
dw com.apple.dock tilesize -int 54
dw com.apple.dock show-recents -bool false
dw com.apple.dock mru-spaces -bool false # don't reorder Spaces by recent use
dw com.apple.dock autohide-delay -float 0
dw com.apple.dock autohide-time-modifier -float 0.4
dw com.apple.dock launchanim -bool false
dw com.apple.dock mineffect -string scale
dw com.apple.dock show-process-indicators -bool true
dw com.apple.dock workspaces-auto-swoosh -bool false # don't jump Spaces on app activate
dw com.apple.dock mcx-expose-disabled -bool true # no Mission Control on drag-to-top
# Pinned apps, top → bottom (the dock is on the left). No pinned folders.
dw com.apple.dock persistent-others -array
dw com.apple.dock persistent-apps -array
for app in /Applications/{1Password,Rex} /System/Applications/Mail \
  /Applications/{Obsidian,Claude,"Google Chrome",Slack}; do
  dw com.apple.dock persistent-apps -array-add \
    "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://${app// /%20}.app/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>"
done

# ── Finder ──────────────────────────────────────────────────────────────────
dw com.apple.finder ShowPathbar -bool true
dw com.apple.finder ShowStatusBar -bool true
dw com.apple.finder AppleShowAllExtensions -bool true
dw com.apple.finder FXEnableExtensionChangeWarning -bool false
dw com.apple.finder _FXShowPosixPathInTitle -bool true
dw com.apple.finder FXPreferredViewStyle -string Nlsv # list view
dw com.apple.finder _FXSortFoldersFirst -bool true
dw com.apple.finder FXDefaultSearchScope -string SCcf # search the current folder

# ── Window manager ──────────────────────────────────────────────────────────
dw com.apple.WindowManager StandardHideWidgets -bool true
dw com.apple.WindowManager EnableTilingByEdgeDrag -bool false
dw com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false

# ── Global ──────────────────────────────────────────────────────────────────
dw NSGlobalDomain _HIHideMenuBar -bool true # auto-hide the menu bar
dw NSGlobalDomain InitialKeyRepeat -int 15
dw NSGlobalDomain KeyRepeat -int 2
dw NSGlobalDomain com.apple.swipescrolldirection -bool false # traditional scroll
dw NSGlobalDomain AppleShowAllExtensions -bool true
dw NSGlobalDomain ApplePressAndHoldEnabled -bool false # key repeat, not accent popup
dw NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
dw NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
dw NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
dw NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
dw NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
dw NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
dw NSGlobalDomain PMPrintingExpandedStateForPrint -bool true

# ── Trackpad: tap to click, three-finger drag ───────────────────────────────
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  dw "$domain" Clicking -bool true
  dw "$domain" TrackpadThreeFingerDrag -bool true
done

# ── Screenshots ─────────────────────────────────────────────────────────────
dw com.apple.screencapture type -string png
dw com.apple.screencapture disable-shadow -bool true

# ── Free ⌘Space for Tinycast: disable Spotlight's hotkeys (64 = search,
#    65 = Finder search window). -dict-add leaves every other shortcut alone.
dw com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>'
dw com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 65 '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1572864</integer></array><key>type</key><string>standard</string></dict></dict>'

# ── Free ⌃arrows and ⌃1 for the terminal ────────────────────────────────────
# Arrow pairs are the shortcut and its Shift variant; 118 is "Switch to Desktop 1".
while read -r id key mods; do
  dw com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" "<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>65535</integer><integer>$key</integer><integer>$mods</integer></array><key>type</key><string>standard</string></dict></dict>"
done <<'KEYS'
32 126 8650752
34 126 8781824
33 125 8650752
35 125 8781824
79 123 8650752
80 123 8781824
81 124 8650752
82 124 8781824
118 18 262144
KEYS

# ── Input source (ABC / Arabic) on Hyper+Space, freeing ⌃Space ──────────────
dw com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1966080</integer></array><key>type</key><string>standard</string></dict></dict>'

# ── Rectangle: everything on ⌥⌘ ────────────────────────────────────────────
# Same keys as the "Recommended" ⌃⌥ set. Moving between displays stays ⌃⌥⌘←/→.
# These win over browser dev tools (⌥⌘I/J/C) and tab switching (⌥⌘←/→).
# 1572864 = ⌥⌘, 1703936 = ⌥⌘⇧. Quit Rectangle first and reopen it after.
dw com.knollsoft.Rectangle alternateDefaultShortcuts -bool true
while read -r action key mods; do
  dw com.knollsoft.Rectangle "$action" -dict keyCode -int "$key" modifierFlags -int "$mods"
done <<'KEYS'
leftHalf 123 1572864
rightHalf 124 1572864
bottomHalf 125 1572864
topHalf 126 1572864
maximize 36 1572864
almostMaximize 36 1703936
maximizeHeight 126 1703936
topLeft 32 1572864
topRight 34 1572864
bottomLeft 38 1572864
bottomRight 40 1572864
firstThird 2 1572864
centerThird 3 1572864
lastThird 5 1572864
firstTwoThirds 14 1572864
centerTwoThirds 15 1572864
lastTwoThirds 17 1572864
center 8 1572864
restore 51 1572864
larger 24 1572864
smaller 27 1572864
KEYS
# macOS owns ⌥⌘D (show/hide the Dock) and would beat Rectangle's first third.
dw com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 52 '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>100</integer><integer>2</integer><integer>1572864</integer></array><key>type</key><string>standard</string></dict></dict>'

# ── Tinycast: ⌘Space palette; Hyper (Right Option, from Karabiner) + key ───
# 256 = ⌘, 6912 = Hyper. Key codes: 49 space, 18 1, 50 `, 8 C (Ardia), 1 S, 15 R,
# 37 L, 46 M, 31 O, 0 A
# Quit and reopen Tinycast (and Rectangle) to pick these up.
tc() { dw com.abueammar.tinycast "hotkey.$1" -string "{\"combo\":{\"_0\":{\"carbonKeyCode\":$2,\"carbonModifiers\":$3}}}"; }
tc togglePalette 49 256
tc app.com.ardia.browser 8 6912
tc app.com.tinyspeck.slackmacgap 1 6912
tc app.com.1password.1password 18 6912
tc app.com.superlogical.rex 15 6912
tc app.com.linear 37 6912
tc app.com.apple.mail 46 6912
tc app.md.obsidian 31 6912
tc app.com.anthropic.claudefordesktop 0 6912
tc command:clipboard-history 50 6912
dw com.abueammar.tinycast boundAppBundleIDs -array \
  com.1password.1password com.ardia.browser com.tinyspeck.slackmacgap \
  com.superlogical.rex com.linear com.apple.mail md.obsidian com.anthropic.claudefordesktop

killall Dock Finder SystemUIServer >/dev/null 2>&1 || true

# Root-owned, so not run here — once, by hand, on a fresh Mac:
#   sudo defaults write /Library/Preferences/com.apple.loginwindow GuestEnabled -bool false
# Touch ID for sudo (pam-reattach is in the Brewfile; works inside tmux too):
#   printf 'auth       optional       /opt/homebrew/lib/pam/pam_reattach.so ignore_ssh\nauth       sufficient     pam_tid.so\n' | sudo tee /etc/pam.d/sudo_local
echo "macOS defaults applied — some take effect after logout."
