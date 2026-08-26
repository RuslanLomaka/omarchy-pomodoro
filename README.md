# Pomodoro

A minimal Pomodoro timer bar widget for [Omarchy](https://omarchy.org/). Just
a time readout — no buttons, no clutter. Everything is driven by a single
keyboard shortcut.

## Why it's built this way

- **State survives shell reloads.** The timer's truth lives in a small JSON
  file on disk (`~/.local/state/pomodoro/state.json`), computed from
  timestamps rather than an in-memory countdown. A display-scale change,
  monitor hotplug, or `omarchy restart shell` — none of it resets your
  progress.
- **One shortcut controls everything.** No mouse needed, and no reliance on
  right-click/middle-click gestures that don't exist on a trackpad. Press
  count within a short window decides the action.
- **Concurrency-safe.** Every read-modify-write of the state file is guarded
  by `flock`, with atomic (write-then-rename) writes — the bar polls the
  timer every second while key presses can land at any moment, and this
  keeps that from ever corrupting the state.

## Install

```bash
omarchy plugin add https://github.com/RuslanLomaka/omarchy-pomodoro.git --enable --yes
```

Or by hand:

```bash
git clone https://github.com/RuslanLomaka/omarchy-pomodoro.git ~/.config/omarchy/plugins/ruslanlomaka.pomodoro
omarchy-shell shell rescanPlugins
omarchy plugin enable ruslanlomaka.pomodoro
```

The widget appears on the right side of the bar by default; move it with
`omarchy bar move ruslanlomaka.pomodoro --section <left|center|right>`.

### Keyboard shortcut (required)

The plugin ships the timer engine and the bar readout, but Hyprland
keybindings are your own config, not something a plugin can install for you.
Add this to `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + SHIFT + T", "Pomodoro: press 1x start/pause · 2x reset · 3x skip",
  "$HOME/.config/omarchy/plugins/ruslanlomaka.pomodoro/bin/pomodoro key-press")
```

Then `hyprctl reload`.

## Controls

Everything goes through **SUPER + SHIFT + T**, pressed within ~450ms of
itself:

| Presses | Action |
|---|---|
| 1x | start / pause |
| 2x | reset (back to a fresh Focus session) |
| 3x | skip to the next phase |

Hover the bar widget for a tooltip reminder of the same.

## Behavior

- 25 min focus → 5 min short break, repeating, with a 15 min long break
  every 4th focus session.
- A gentle sound plays on start/pause (quiet) and on every phase transition
  (a bit louder), plus a desktop notification on transitions.
- If your session was asleep/locked through a phase boundary, the next
  status check fast-forwards through however many transitions actually
  elapsed (firing their sounds/notifications) rather than getting stuck.

## Configuration

Optional overrides in `~/.config/pomodoro/config` (shell variable syntax):

```bash
WORK_MIN=30
SHORT_MIN=5
LONG_MIN=20
INTERVAL=4   # long break every Nth focus session
```

## License

MIT
