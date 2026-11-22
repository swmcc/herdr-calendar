# Changelog

What changed in each version of herdr-calendar.

## 0.2.0 · Ready for other calendars (2026-11-22)

### Added

- **Your own calendar icons and colours.** Rules in `calendars.conf`, in the plugin's
  config directory, give each calendar an icon, a colour and a friendlier name. See
  `calendars.example.conf`.
- Install with `herdr plugin install swmcc/herdr-calendar`.
- Tests that run the popup and the reminders against made-up meetings, with shellcheck,
  on every push.
- A demo clip in the README, recorded with `make demo`.
- An MIT licence.

### Changed

- Without a config file, calendars other than holidays and birthdays get 📅 in green.
  The icons for particular calendars are no longer built in.
- `ICALBUDDY` points both scripts at another icalBuddy.

## 0.1.0 · First version (2026-11-15)

- Month, week, day and agenda views of the macOS Calendar in a herdr popup.
- Event details, joining calls and opening Google Calendar on the day.
- Meeting reminders as herdr notifications, run every minute by launchd.
