# 📅 herdr-calendar

**Your calendar in a herdr popup: month, week and day, one keypress away.**

A [herdr](https://herdr.dev) plugin that shows the macOS Calendar (Google calendars
included) over your workspace. Drill from the month into a week or a day, pick an event,
read its details, join its call or open it in Google Calendar. Meeting reminders pop up
in whichever herdr workspace you're in.

<p align="center">
  <img src="docs/demo.gif" alt="The week view, then a day, an event's details, the month and the agenda" width="100%">
</p>

<p align="center"><sub>Made-up meetings, from <code>make demo</code>.</sub></p>

It reads Calendar.app through [icalBuddy](https://hasseg.org/icalBuddy/), so there's no
Google Cloud project, OAuth client or token to look after. Add your Google account under
**System Settings → Internet Accounts** and it shows up.

## Install

Needs macOS, [herdr](https://herdr.dev) 0.9.1 or later, and icalBuddy:

```sh
brew install ical-buddy
herdr plugin install swmcc/herdr-calendar
```

The first time it runs, macOS asks whether your terminal can use your calendars. Allow it.

To open it with `prefix i`, add this to `~/.config/herdr/config.toml` and run
`herdr server reload-config`:

```toml
[[keys.command]]
key = "prefix+i"
type = "plugin_action"
command = "swmcc.calendar.show"
description = "calendar"
```

What changed in each version is in the [changelog](CHANGELOG.md).

## Views

- **Month (`m`):** the month as a grid of days. Each day has its event count and first few
  events, then "+n more". Today is gold, and the selected day has a heavy gold border.
- **Week (`w`):** seven columns on a timeline from 08:00 to 18:00. Events are blocks in
  their calendar's colour, at their real time and length. Overlapping meetings sit side by
  side, all-day events sit under the day name, `↑2` / `↓1` count events outside the hours,
  and a red line marks now.
- **Day (`d`):** the same timeline at full width, with the time, title, location and
  calendar on each block. Events before or after the hours get an "earlier" or "later" line.
- **Agenda (`a`):** a plain list of the next seven days.

Finished events fade. Holidays that several calendars list appear once. The popup reopens
in the view you used last.

## Keys

| Key | Does |
| --- | --- |
| `m` / `w` / `d` / `a` | month, week, day or agenda |
| `←` `→` | previous or next day (a week at a time in the agenda) |
| `↑` `↓` | pick an event in the day and week views; move a week in the month; scroll the agenda |
| `⏎` | open the day (from month or week), then the event's details |
| `o` | open Google Calendar in the browser on that day, signed in as the calendar's account |
| `j` | join the selected event's Meet, Zoom or Teams call |
| `n` / `p` | next or previous month, week or day |
| `t` | back to today |
| `r` | refresh now (it also refreshes every minute) |
| `Esc` | back up: details → day → week → month → close |
| `q` | close |

`o` opens the event's day rather than the event itself, because macOS Calendar's event IDs
don't map reliably to Google's links for repeating meetings.

## Your calendars

Each calendar gets an icon and a colour. Out of the box, holidays get 🎉, birthdays 🎂 and
everything else 📅 in green. To choose your own, copy the example into the plugin's config
directory and edit it:

```sh
cp calendars.example.conf "$(herdr plugin config-dir swmcc.calendar)/calendars.conf"
```

Each line is a rule: a pattern matched against the calendar's name (ignoring case), an
icon, a hex colour and, optionally, a name to show. The first rule that matches wins.

```text
you@company\.com      🏢   1f6feb   Work
holiday               🎉   d4a72c
*                     🏠   2da44e
```

The name is handy for Google calendars, which are called by their email address. Changes
show the next time the popup opens.

## Meeting reminders

`bin/remind` sends a herdr notification to whichever window and workspace you're in:

- **10 minutes before** a meeting, quietly: "📅 Design review in 10 min", with the time,
  📍 the room and 🎥 when there's a call link.
- **When it starts**, with a sound: "🔔 Design review is starting".

Each reminder is sent once. If the Mac was asleep at the ten-minute mark, you get
"in 4 min" when it wakes instead of nothing. All-day events, Lunch and Focus time are
skipped. herdr plugins can't run in the background, so launchd runs `bin/remind` every
minute. Turn it on from the plugin's directory, which `herdr plugin list` shows:

```sh
make remind-on     # install and start the launchd job
make remind-off    # stop and remove it
make remind-test   # show a sample notification now
```

The job logs errors to `~/.local/state/herdr-calendar/remind.log`.

## Settings

| Variable | Default | Does |
| --- | --- | --- |
| `AGENDA_START` / `AGENDA_END` | `8` / `18` | the hours the day and week views show |
| `AGENDA_SKIP` | none | calendars to hide, as a regex on the name, e.g. `Todoist\|Birthdays` |
| `AGENDA_REFRESH` | `60` | seconds between refreshes |
| `AGENDA_VIEW` | `week` | the view to start in the first time |
| `REMIND_BEFORE` | `10` | minutes of warning before a meeting |
| `REMIND_SKIP_TITLES` | `^(Lunch\|Focus time)$` | event titles that get no reminder (regex) |

Reminders run under launchd, so set the `REMIND_*` variables in the
`EnvironmentVariables` of `launchd/remind.plist.in`, then run `make remind-on` again.

## How it works

One POSIX `sh` script, [`bin/agenda`](bin/agenda), with awk doing the drawing. Dates are
whole days since 1970, using Howard Hinnant's civil-date algorithms, so moving around the
calendar is plain arithmetic. icalBuddy fetches only the days the current view needs. The
script picks the call link out of each event's notes and drops the dial-in text Google adds.
herdr plugins can't run background daemons, so the popup refreshes itself on a one-second
key timeout.

## Development

```sh
git clone https://github.com/swmcc/herdr-calendar && cd herdr-calendar
make link     # link this checkout into herdr instead of an installed copy
make check    # shellcheck, then the tests
make demo     # record docs/demo.gif with vhs
make unlink
```

The tests and the demo use [`test/fake-icalbuddy`](test/fake-icalbuddy), which prints a
made-up week of meetings, so they need no calendar. Set `ICALBUDDY` to its path to try the
popup with them.

## Linux

Not yet. The calendar comes from macOS's Calendar.app, so Linux would need another source,
such as CalDAV or `.ics` files. Open an issue if you'd use it.

## Licence

[MIT](LICENSE)
