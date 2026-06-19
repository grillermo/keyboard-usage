# keystats — macOS Chord Usage Tracker

**Date:** 2026-06-19
**Status:** Approved design

## Goal

A macOS daemon that records every modifier-chord keystroke (e.g. `cmd+v`,
`cmd+shift+t`) along with the frontmost application, so the user can answer
questions like "which key combinations do I use most in iTerm vs Chrome."
Reporting produces a CSV aggregated by app, chord, and local date.

## Scope

**In scope**
- Passive global capture of modifier chords only.
- Per-app attribution (bundle id + friendly name).
- Raw event log in SQLite with per-event timezone.
- A report command that emits a CSV aggregated by `(app, chord, date)`.

**Out of scope (YAGNI)**
- Menu bar / GUI.
- Plain (non-modifier) keystroke counts.
- Key sequences / n-grams (would make it a text keylogger).
- Live querying, dashboards, notifications.

**Platform:** macOS only. Swift. No portability requirement.

## Privacy

Only keystrokes where a modifier flag (cmd/ctrl/opt/shift/fn) is held AND the
key is a non-modifier are stored. Plain typing is dropped at the event tap and
never reaches storage. No text can be reconstructed from the data — chords like
`cmd+v` carry no content.

## Architecture

Single Swift binary, two subcommands sharing one SQLite file:

- `keystats daemon` — long-running, started by a launchd LaunchAgent. Installs
  a `CGEventTap`, filters to chords, batches inserts into SQLite.
- `keystats report` — short-lived. Reads SQLite, aggregates, writes CSV.

The two are decoupled through the database file; the daemon never blocks on
reporting and vice versa.

## Capture (daemon)

- `CGEventTap` at session level, on `keyDown`, **listen-only** (passive — never
  consumes or modifies events).
- Filter rule: keep the event only if at least one modifier flag is set
  (`maskCommand | maskControl | maskAlternate | maskShift | maskSecondaryFn`)
  AND the keycode is not itself a modifier key. Everything else is discarded
  immediately.
- Chord string: derived from `event.flags` + keycode. Modifiers emitted in a
  fixed canonical order — `ctrl+opt+shift+cmd` — so the same physical chord
  always yields the same string. Key portion is the physical key's base symbol
  (keycode → key name), independent of shift, e.g. `cmd+shift+v` not
  `cmd+shift+V`.
- Frontmost app: `NSWorkspace.shared.frontmostApplication` →
  `bundleIdentifier` and `localizedName`.
- Timezone: `TimeZone.current.identifier` read at flush time, stamped on each
  buffered event.

### Permissions

Capturing global key events requires the **Accessibility** permission. On
start the daemon calls `AXIsProcessTrusted()`; if untrusted it prompts the user
(via `AXIsProcessTrustedWithOptions` with the prompt option) and exits with a
clear message, since the tap cannot function until granted.

## Data model (SQLite)

```sql
CREATE TABLE events (
  id        INTEGER PRIMARY KEY,
  ts_utc    INTEGER NOT NULL,   -- epoch seconds, UTC
  tz        TEXT    NOT NULL,   -- IANA id live at capture, e.g. America/Mexico_City
  bundle_id TEXT    NOT NULL,   -- com.google.Chrome
  app_name  TEXT    NOT NULL,   -- Chrome
  chord     TEXT    NOT NULL    -- cmd+shift+v
);
CREATE INDEX idx_events_ts ON events(ts_utc);
```

- DB location: `~/Library/Application Support/keystats/keystats.db`
  (mac-native). Directory created on first run.
- Inserts are batched: the daemon buffers events in memory and flushes every N
  seconds or M events (whichever first), so there is no per-keystroke disk
  write. On flush, each event is stamped with the current epoch and tz.
- Schema is created if absent on daemon start (idempotent `CREATE TABLE IF NOT
  EXISTS`).

## Report command

```
keystats report [--tz <IANA>] [--since <window>] [--app <substr>] -o report.csv
```

- Default: aggregates the whole DB.
- `--since` accepts a relative window (`7d`, `30d`) or an ISO date
  (`2026-06-01`). Filters on `ts_utc`.
- `--app` is a case-insensitive substring match against `app_name` (so `chrome`
  matches `Chrome`).
- Date bucketing: each event's `ts_utc` is converted to a calendar date using
  that event's own stored `tz`. `--tz` overrides and re-buckets every event with
  the given timezone instead.
- Aggregation: group by `(app_name, chord, date)`, count rows.
- Output CSV columns: `app,chord,date,count` using the friendly `app_name`.
  Rows sorted by count descending. A comment/header note records whether
  per-event tz or an override tz was used.

Example output:

```
app,chord,date,count
iTerm2,cmd+v,2026-06-19,42
Chrome,cmd+t,2026-06-19,17
```

## Daemon lifecycle

- Installed as a launchd **LaunchAgent** (`~/Library/LaunchAgents/`), `RunAtLoad`
  + `KeepAlive`, so it starts at login and restarts on crash.
- Logs to a file under the Application Support dir for debugging.

## Testing

Unit-test the pure, bug-prone logic (no event tap needed):

1. **Chord string builder** — flags + keycode → canonical chord string, across
   modifier combinations and shifted keys.
2. **Date bucketing** — `ts_utc` + tz → local date, including DST edges and
   `--tz` override.
3. **CSV aggregation** — grouping/counting/sorting of a known event set.

The capture layer is kept deliberately thin (tap → filter → buffer) so it stays
trivial and is verified manually.

## Open questions

None — design approved section by section.
