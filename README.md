# keystats

macOS daemon that records modifier-chord keystrokes (e.g. `cmd+v`) per
application into SQLite, plus a CSV report.

## Build

    swift build -c release

## Run the daemon

    swift run keystats daemon

First run prompts for **Accessibility** permission (System Settings >
Privacy & Security > Accessibility). Re-run after granting.

## Install as a login agent

    ./dist/install.sh

## Report

    swift run keystats report --since 7d --app chrome -o report.csv

Options:
- `--tz <IANA>`     override timezone for date bucketing
- `--since <win>`   `7d` or `yyyy-MM-dd`
- `--app <substr>`  case-insensitive app-name filter
- `-o/--output`     CSV path (default `report.csv`)

CSV columns: `app,chord,date,count`. Each event is bucketed to a local
date using the timezone captured at the moment it was recorded (unless
`--tz` overrides).

## Privacy

Only keystrokes with a modifier held (cmd/ctrl/opt/shift/fn) are stored.
Plain typing is dropped at capture and never written to disk.

## Data

SQLite at `~/Library/Application Support/keystats/keystats.db`.
