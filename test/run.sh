#!/bin/sh
# Runs bin/remind and bin/agenda against fake-icalbuddy and a fake herdr, and checks
# what they print. `make test` runs it.
set -u
here=$(cd "$(dirname "$0")" && pwd); root=$(dirname "$here")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fails=0
ok() { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fails=$((fails + 1)); }
has() { if grep -qF -- "$2" "$3"; then ok "$1"; else bad "$1 (no \"$2\")"; sed 's/^/      /' "$3"; fi; }
hasnt() { if grep -qF -- "$2" "$3"; then bad "$1 (found \"$2\")"; else ok "$1"; fi; }

export ICALBUDDY="$here/fake-icalbuddy"

# A fake herdr that logs each notification and says it was shown.
cat > "$tmp/herdr" <<'H'
#!/bin/sh
printf '%s\n' "$*" >> "$HERDR_LOG"
echo '{"shown":true}'
H
chmod +x "$tmp/herdr"
export HERDR_BIN="$tmp/herdr" HERDR_LOG="$tmp/notes" XDG_STATE_HOME="$tmp/state"

# remind, on a Monday: the fake standup is 09:30-09:45 with a Meet link.
day=2026-11-23
at() { date -j -f "%Y-%m-%d %H:%M:%S" "$day $1:00" +%s; }
remind() { REMIND_DAY=$day REMIND_NOW=$(at "$1") "$root/bin/remind"; }

: > "$tmp/notes"
remind 09:00
hasnt "nothing 30 minutes before" "Standup" "$tmp/notes"
remind 09:22
has "a reminder 8 minutes before" "📅 Standup in 8 min" "$tmp/notes"
has "the call link is mentioned" "🎥 call link" "$tmp/notes"
remind 09:23
if [ "$(grep -c "Standup in" "$tmp/notes")" = 1 ]; then ok "the reminder goes once"; else bad "the reminder went more than once"; fi
remind 09:30
has "a nudge when it starts" "🔔 Standup is starting" "$tmp/notes"
has "the start makes a sound" "--sound request" "$tmp/notes"
remind 12:55
hasnt "Lunch is skipped" "Lunch" "$tmp/notes"
hasnt "all-day events are skipped" "On call" "$tmp/notes"

# agenda, drawn in a pseudo-terminal: draw KEYS CONF presses KEYS once it has started.
# KEYS must end in q. A watchdog stops it if it doesn't close.
draw() {
  rm -rf "$tmp/agenda"
  (sleep 1; printf '%s' "$1") | HERDR_PLUGIN_STATE_DIR="$tmp/agenda" AGENDA_CONF="$2" AGENDA_VIEW=agenda \
    script -q "$tmp/screen" sh -c "stty rows 40 cols 150; '$root/bin/agenda'" >/dev/null 2>&1 &
  pid=$!
  (sleep 20; kill "$pid" 2>/dev/null) & dog=$!
  wait "$pid" 2>/dev/null; kill "$dog" 2>/dev/null; wait "$dog" 2>/dev/null
  # Drop the colour codes so the checks can read the text.
  LC_ALL=C sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' "$tmp/screen" > "$tmp/text"
}
draw q /nonexistent
has "the agenda lists the standup" "Standup" "$tmp/text"
has "without a config, calendars get 📅" "📅 Standup" "$tmp/text"

cat > "$tmp/calendars.conf" <<'C'
# a comment, and a bad colour that is ignored
personal   🏠   zzzzzz
work       🏢   1f6feb   Day job
personal   🏡   2da44e
C
draw q "$tmp/calendars.conf"
has "a config rule sets the icon" "🏢" "$tmp/text"
hasnt "a rule with a bad colour is ignored" "🏠" "$tmp/text"
has "the next rule is used instead" "🏡" "$tmp/text"

draw wq "$tmp/calendars.conf"
has "the week view opens" "Sprint planning" "$tmp/text"

if [ "$fails" -gt 0 ]; then echo "$fails failed"; exit 1; fi
echo "all passed"
