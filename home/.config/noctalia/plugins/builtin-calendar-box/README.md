# Built-in Calendar Box

Rounded desktop calendar widget styled to match Noctalia's built-in calendar cards more closely than the minimal community calendar widget.

## Notes

- Uses Noctalia's own `Color`, `Style`, `Time`, and `CalendarService` imports.
- Pulls calendar events through `CalendarService` and shows up to three dots per day when event display is enabled in Noctalia.
- Keeps the widget self-contained so it works as a desktop widget without the full panel layout.

## Install

Copy or symlink this folder into `~/.config/noctalia/plugins/`, then enable the plugin in Noctalia and add it from the desktop widgets picker.
