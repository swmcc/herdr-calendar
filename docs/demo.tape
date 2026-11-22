# The README's demo: `make demo` records it with vhs, from test/fake-icalbuddy's meetings.
Output docs/demo.gif
Set Shell "bash"
Set FontSize 15
Set Width 1400
Set Height 820
Set Padding 16
Set Theme "Catppuccin Mocha"
Set TypingSpeed 0

Hide
Type "export ICALBUDDY=$PWD/test/fake-icalbuddy AGENDA_CONF=$PWD/calendars.example.conf HERDR_PLUGIN_STATE_DIR=$(mktemp -d) AGENDA_VIEW=week && clear"
Enter
Type "bin/agenda"
Enter
Sleep 1.5s
Show

Sleep 2s
Type "n"
Sleep 2.5s
Right
Sleep 1s
Enter
Sleep 2s
Down
Sleep 700ms
Down
Sleep 700ms
Down
Sleep 1.2s
Enter
Sleep 3s
Escape
Sleep 800ms
Type "m"
Sleep 3s
Type "a"
Sleep 3s
Type "q"
Sleep 500ms
