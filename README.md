# DailyWork

An offline daily-work reminder app for Android, in Flutter.

Write down the day's work in Marathi, and the phone keeps alarming until every
item is ticked off.

## How the reminders work

There are no per-task times. There is one **daily window**:

- A start time, an end time, and a gap of 10 or 15 minutes
- Between start and end, an alarm fires every gap showing everything still pending
- The moment every task is ticked, the rest of the day's alarms are cancelled

> Window 7:00 AM-10:00 PM, gap 15 min, 4 tasks. 7:00 rings showing 4, you tick 2,
> 7:15 rings showing 2, you tick both, silence until tomorrow 7:00.

## Rules

- The list shows **only pending** work. 4 tasks show 4; tick one and 3 remain.
- Ticking clears a task for today. It returns tomorrow, because the work repeats.
- Work not finished by the end time **carries over**. Nothing is auto-deleted.
- Each task has an on/off switch, so it can be silenced without deleting it.
- Fully offline: local SQLite, no backend, no account, no internet.

## Phases

| | |
|---|---|
| **1** | Core app and alarms &mdash; *in progress* |
| 2 | In-app Marathi voice input (`mr-IN`) with spoken times |
| 3 | Lock-screen mic button and Google Assistant shortcut |
| 4 | Optional wake word |

Voice comes after alarms are proven on a real phone. Indian OEM builds
(Xiaomi, Realme, Oppo, Vivo, Samsung) kill background alarms aggressively, and
that has to surface before more is built on top of it.

## Building

There is no committed `android/` directory. CI regenerates the platform
scaffolding and then copies `android_overlay/` over it, which holds the manifest,
the Kotlin alarm code and the Gradle settings this app actually needs.

The APK is built by GitHub Actions and attached to the workflow run.

## Architecture

Riverpod for state, MVVM, feature-first folders, `go_router` for routing.
View, then Notifier (the view model), then an abstract Repository, then the data
source. Notifiers import no UI widgets and never touch SQL.

```
lib/core/{theme,widgets,db,alarm,router}
lib/features/{tasks,alarm,settings,onboarding}
```
