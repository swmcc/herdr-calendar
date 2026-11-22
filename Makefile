.PHONY: link unlink lint test check demo remind-on remind-off remind-test

LABEL := cc.swm.herdr-calendar.remind
PLIST := $(HOME)/Library/LaunchAgents/$(LABEL).plist

# Link this checkout into herdr, so edits take effect next time the popup opens.
link:
	herdr plugin link "$(CURDIR)"

unlink:
	herdr plugin unlink swmcc.calendar

lint:
	shellcheck bin/* test/*.sh test/fake-icalbuddy

# Runs the scripts against made-up meetings (test/fake-icalbuddy), so no calendar is needed.
test:
	sh test/run.sh

check: lint test

# Records docs/demo.gif with vhs (brew install vhs), from the same made-up meetings.
demo:
	vhs docs/demo.tape

# Meeting reminders: launchd runs bin/remind every minute.
remind-on:
	mkdir -p "$(HOME)/.local/state/herdr-calendar" "$(HOME)/Library/LaunchAgents"
	sed -e 's|__DIR__|$(CURDIR)|g' -e 's|__HOME__|$(HOME)|g' launchd/remind.plist.in > "$(PLIST)"
	-launchctl bootout gui/$$(id -u)/$(LABEL) 2>/dev/null
	launchctl bootstrap gui/$$(id -u) "$(PLIST)"
	@echo "reminders on: $(PLIST)"

remind-off:
	-launchctl bootout gui/$$(id -u)/$(LABEL)
	rm -f "$(PLIST)"
	@echo "reminders off"

# Sends a test notification now, the way the reminders do.
remind-test:
	herdr notification show "📅 Test meeting in 10 min" --body "09:00–09:30 · 🎥 call link · prefix i to open" --position top-right --sound none
