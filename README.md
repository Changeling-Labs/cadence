# Cadence

A local-first iOS app for keeping up with the rhythms of everyday life — haircuts, family calls, car maintenance, the people you mean to see. Add something once with how often you want to do it; Cadence shows what's due, what's overdue and what's slipping.

Built with SwiftUI and SwiftData. No account, no network, no tracking: everything stays on your iPhone.

**Live page:** https://changelinglabs.com/cadence/ — served from `docs/` by GitHub Pages.

![Cadence list](docs/screenshot.png) ![Cadence edit sheet](docs/edit.png)

## What it does

- **Rhythms** — each item has a cadence in days (`every 21d`) and a **last done** date. The list shows the whole-day gap to the next due date and how far through the rhythm you are (`138%` means 38% past due).
- **Gap / Neglect sort** — order by days remaining, or by the proportion of the rhythm elapsed.
- **Importance** — a 1–3 visual marker (**Nice** / **Matters** / **Important**) drawn as dots beside the name. It never changes sorting, due dates or reminders.
- **Done, snooze, pause** — tap the circle to mark done; swipe left to finish, snooze 3 days or delete; swipe right to pause or resume. Touch and hold a row to edit it.
- **Undo toast** — marking something done shows a toast with **Note** and **Undo** that clears itself after four seconds.
- **Local history** — each completion is stored with an optional short note.

## Requirements

- Xcode 27 or later
- iOS 18.0+ (simulator or device)

## Running it

1. Open `Cadence.xcodeproj` in Xcode.
2. Pick the **Cadence** scheme and an iOS Simulator.
3. Run. A fresh install seeds a small demo list so the screen isn't empty.

Or build from the command line:

```sh
xcodebuild -project Cadence.xcodeproj -scheme Cadence \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' build
```

## Project layout

- `Cadence/CadenceApp.swift` — app entry point, SwiftData container and first-launch seeding
- `Cadence/Models/CadenceItem.swift` — item model, `ImportanceLevel`, scheduling maths
- `Cadence/Models/Completion.swift` — one completion (date + optional note)
- `Cadence/Views/CadenceListView.swift` — list, sorting, swipe actions, done toast
- `Cadence/Views/ItemRowView.swift` — one row, importance dots, neglect bar
- `Cadence/Views/ItemEditorView.swift` — add/edit form
- `Cadence/SeedData.swift` — first-launch demo items
- `Cadence.xcodeproj` — Xcode 27 project (folder-synchronised, so new files in `Cadence/` are picked up automatically)
- `docs/` — screenshots used in this README

## Privacy

Cadence keeps everything on your device in a local SwiftData store. It has no accounts, no analytics and makes no network requests. See [changelinglabs.com/privacy](https://changelinglabs.com/privacy.html).
