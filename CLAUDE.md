# DailyWork — project notes

Offline Android reminder app in Flutter, for a Marathi-speaking user. Keep this
file current: it is the memory between working sessions.

## The product rule, in one line

One daily window (start, end, gap of 10 or 15 min). Inside it an alarm fires
every gap showing every job still pending. The moment the last job is ticked,
the rest of the day's alarms are cancelled.

The list shows **pending only**. Four jobs show four; tick one and three remain.
Unfinished work **carries over** to tomorrow. Nothing is auto-deleted.

## Decisions, and why

| Decision | Why |
|---|---|
| Completion in its own table, keyed by `due_date` | The work repeats daily, so "ticked" has to reset each morning. Keying by date also makes carry-over automatic: the date key moves on and yesterday's row stops matching. No cleanup job. |
| One global window, not per-task times | The user asked for exactly this after first describing per-task times. One alarm chain is also far less likely to be killed by an OEM battery manager than many. |
| One-shot alarms in two id blocks (today 1000+, tomorrow 2000+) | A daily-repeating notification cannot be stopped for *today* without also killing tomorrow. Stopping once the work is done is the entire point. |
| Tomorrow booked in advance | The alarms restart even if the app is never opened again. |
| Chain rebuilt, never appended to | A settings change or a new task cannot strand a stale alarm. |
| `AndroidScheduleMode.alarmClock` | `setAlarmClock` survives Doze; `exactAllowWhileIdle` does not. A reminder that sleeps through the night is worse than none. |
| `audioAttributesUsage: alarm` | Uses the alarm volume stream, not the notification stream, which is often silenced. |
| Pending count read at **fire** time, not schedule time | Whether to ring depends on what is still pending *now*. |
| `pendingToday` and `pendingCount` share one `NOT EXISTS` query | The number shown and the number that decides whether to ring cannot drift apart. |
| `TodayKey` injected, not read from the clock | Carry-over is testable without waiting for midnight. |
| **Mukta** as the only font | Poppins, Inter, Montserrat and Plus Jakarta have **no Devanagari glyphs**. Marathi titles would render as empty boxes. Do not swap this for a Latin-only face. |
| Riverpod, no code generation | No Flutter toolchain on the dev box, so `build_runner` could only run in CI. Plain providers remove a whole class of build failure. |
| No `android/` in the repo | CI regenerates the platform scaffold, then copies `android_overlay/` over it. |

## Rejected, on purpose

- **Always-on wake word.** Android blocks background mic access without a
  foreground service; it drains the battery and Xiaomi/Realme/Oppo/Vivo/Samsung
  kill such services. Hands-free input will be a lock-screen notification mic
  button plus a Google Assistant shortcut instead.
- **Abstract interfaces for the scheduler and the window store.** Added, then
  removed on request: indirection with no payoff in a single-user offline app.
  `TaskRepository` stays abstract because it is what makes the tests possible.
- **Per-task alarm times.** Superseded by the window.

## Conventions

- Riverpod + MVVM, feature-first folders. View → Notifier → Repository → data source.
- Notifiers import no UI widgets and run no SQL. All queries live in
  `task_local_datasource.dart`.
- Every padding, radius and colour comes from `core/theme/tokens.dart`.
- One frosted surface: `GlassCard`. Do not repeat `BackdropFilter`.
- Commits use `167958444+riteshlahabar@users.noreply.github.com` so the real
  address stays off a public repo.

## Security and speed

- **No `INTERNET` permission.** The app cannot phone home even if a dependency
  tries. Keep it that way; adding it needs a real reason.
- `allowBackup=false` so task text is not swept into cloud backups.
- Release builds obfuscate and split debug info.
- Task text is never logged. `avoid_print` is a lint error.

## Phase history

- **Phase 1 (current)** — core app and alarms.
- Phase 2 — in-app Marathi mic (`speech_to_text`, `mr-IN`), with the time spoken
  in the same sentence ("सकाळी सात वाजता दूध घेणे") and a confirm card before
  saving. Time words to parse: सकाळी/दुपारी/संध्याकाळी/रात्री, एक–बारा, वाजता,
  साडे, सव्वा, पावणे, रोज. The recognizer returns digits or words
  inconsistently, so handle both.
- Phase 3 — lock-screen notification mic button, Google Assistant shortcut.
- Phase 4 — optional wake word, off by default.

## Still unverified

Everything about the alarm firing on a locked screen. There is no emulator and
no Flutter toolchain on the dev box, so CI only proves it compiles. The real
gate is the on-device checklist in the plan: fires when locked, rings until
ticked, stops when all done, returns tomorrow, survives an idle night, survives
a reboot, and Marathi renders with no empty boxes.
