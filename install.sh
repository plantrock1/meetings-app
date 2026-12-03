#!/bin/bash
# Meetings installer and updater (Hallwood).
#   Install: curl -fsSL https://raw.githubusercontent.com/plantrock1/meetings-app/main/install.sh | bash -s -- <invite code>
#   Update:  meetings update   (or Settings > Update in the app)
# Downloads the newest ready-built Meetings.app into ~/Applications. Your
# settings, groups and sign-ins live in ~/Library/Application Support/Meetings
# and are never touched (an invite code only fills in what isn't set yet).
set -euo pipefail

REPO="plantrock1/meetings-app"
APP_DIR="$HOME/Applications"
APP="$APP_DIR/Meetings.app"
SUPPORT="$HOME/Library/Application Support/Meetings"
BIN="$HOME/.local/bin"
ARG="${1:-}"

say() { printf '%s\n' "$*"; }

if [ "$(uname -s)" != "Darwin" ]; then say "Meetings is a Mac app."; exit 1; fi

say "Getting the newest Meetings..."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/$REPO/releases/latest/download/Meetings.zip" -o "$tmp/Meetings.zip"
ditto -x -k "$tmp/Meetings.zip" "$tmp/x"
[ -d "$tmp/x/Meetings.app" ] || { say "The download didn't contain Meetings.app."; exit 1; }

# An invite code (from someone's Settings > Invite a teammate): groups, the
# team list and the Airtable token. The app takes it in when it opens.
if [ -n "$ARG" ] && [ "$ARG" != "--update" ]; then
  mkdir -p "$SUPPORT"
  if printf '%s' "$ARG" | base64 -D 2>/dev/null | gunzip > "$tmp/invite.json" 2>/dev/null && [ -s "$tmp/invite.json" ]; then
    install -m 600 "$tmp/invite.json" "$SUPPORT/invite.json"
    say "Invite found: your team's groups and artists will be there when Meetings opens."
  else
    say "That invite code didn't read right; installing without it. Ask for a fresh one."
  fi
fi

# Quit the running copy, swap the app, keep everything in Application Support.
if pgrep -x Meetings >/dev/null; then
  pkill -x Meetings || true
  for _ in $(seq 1 50); do pgrep -x Meetings >/dev/null || break; sleep 0.2; done
fi
mkdir -p "$APP_DIR"
rm -rf "$APP"
mv "$tmp/x/Meetings.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

# The `meetings` command (start, stop, update, ...). Optional for most people.
mkdir -p "$BIN"
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/bin/meetings" -o "$BIN/meetings" && chmod +x "$BIN/meetings" || true

open "$APP"
version="$(defaults read "$APP/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo '?')"
if [ "$ARG" = "--update" ]; then
  say "Meetings updated to $version."
else
  say ""
  say "Meetings $version is installed. Look for the calendar icon in your menu bar."
  say "Click it, then sign in to Outlook and Zoom when it asks."
  say "Tip: right-click the icon and choose Open at login."
fi
case ":$PATH:" in *":$BIN:"*) ;; *) say "(The 'meetings' command is in $BIN, which isn't on your PATH. You don't need it; the app updates itself.)";; esac
