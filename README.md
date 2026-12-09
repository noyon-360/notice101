# Notice 101

A small, single-screen notice board for students, built in Flutter for the
10 Minute School **Junior Product Engineer (Flutter)** assessment.

Students see their school's notices. Unread notices stand out, and tapping one
**opens it in place** and **marks it read instantly**. If saving fails, the
notice **goes back to unread** and a snackbar offers **Retry**, without showing
a raw error. The app works in **English and বাংলা**, in **light and dark** mode.

## Demo

<img src="docs/demo.gif" width="300" alt="Notice 101 demo: loading skeleton, opening a notice, filters, a failed save rolling back with Retry, mark all read, dark mode and Bangla">

[Watch the full-quality video (docs/demo.mp4)](docs/demo.mp4)

Shown in order: loading skeleton (5 s mock latency) → open a notice in place
(badge counts down) → Unread / All filters → debug menu "Fail next save" →
the notice rolls back to unread with a **RETRY** snackbar → Retry succeeds →
Mark all read → "You're all caught up" → dark mode → বাংলা → back.

It was recorded on an iPhone 18 Pro simulator by a scripted walkthrough
([integration_test/demo_test.dart](integration_test/demo_test.dart)), so anyone can replay it:

```bash
flutter test integration_test/demo_test.dart -d <simulator-id>
```

| List | Opened | Save failed | Loading | Empty | Error | Dark |
|---|---|---|---|---|---|---|
| ![](docs/screenshots/1-list.png) | ![](docs/screenshots/2-opened.png) | ![](docs/screenshots/3-save-failed.png) | ![](docs/screenshots/4-loading.png) | ![](docs/screenshots/5-empty.png) | ![](docs/screenshots/6-error.png) | ![](docs/screenshots/7-dark.png) |

Design: [Figma: Notice 101](https://www.figma.com/design/Wg8j1qgdHrtGGE1ReiHg11/Notice-101---Flutter-Assessment)
(7 frames; colour tokens map 1:1 to the app's `AppColors` theme extension).

---

## How to run

Requires **Flutter 3.50+ (stable)** and **Dart 3.14+**.
It was built and tested with Flutter 3.50.1 on an iPhone 18 Pro simulator, and it targets Android and iOS.

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so build_runner is
only needed after changing a model or provider:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Checks:

```bash
flutter analyze   # No issues found
dart format .     # no changes
flutter test      # 61 tests
```

### Seeing every state

| State | How |
|---|---|
| **Loading** | Every request takes **5 s** (`kMockLatency` in `lib/core/network/mock_adapter.dart`), so the skeleton is visible on every launch. |
| **Error + Retry** | Turn on airplane mode and relaunch, then turn it off and tap **Retry**. Or use the debug menu (below). With the list already showing, a failed pull-to-refresh keeps the list and shows a snackbar with RETRY instead. |
| **Save failed + rollback** | Debug menu → **Fail next save**, then open an unread notice. About 5 s later it flips back to unread and shows *"Couldn't mark as read"* with **RETRY**. |
| **Empty** | Tap **Mark all read**, then the **Unread** chip: *"You're all caught up"*. |
| **Read state survives restart** | Open some notices, kill the app, relaunch. |
| **Language / theme** | **EN \| BN** pill and the sun/moon pill in the header. Both choices are remembered. |

**Debug menu:** in debug builds, **long-press the "Notices" title**. It has two
switches, *Fail next load* and *Fail next save*. Each one fails exactly one
request and then turns itself off, so demos are repeatable. There are no
random errors.

---

## What's inside

**Must-haves (all done)**

- Notices come from a **repository**, backed by a **mock API**: a Dio
  `HttpClientAdapter` that serves `assets/mock/notices.json`, which holds
  12 fictional notices in English and Bangla, 5 of them unread.
- **All / Unread** filter chips, an **unread count badge** and **pull-to-refresh**.
- **Tap to expand in place**: the full text, "✓ Read" and **Mark unread**.
  The badge counts down immediately.
- **Optimistic mark-as-read** and **Mark all read**, both with **rollback**
  and a **RETRY** snackbar. **Double taps are ignored** while a save is in
  flight, with a guard per notice and another for mark-all.
- **Read state survives restarts** (shared_preferences, merged on load).
- **Loading** skeleton, **Empty** view and **Error** view with Retry.
- Unread is obvious **without relying on colour**: a bold title, a **NEW**
  label, a thick accent border and a filled icon tile. Read cards fade back.
- **English + Bangla** (Bangla digits too: ৫টি অপঠিত, ২ ঘণ্টা আগে), **light + dark**.
- **Accessibility**: screen-reader labels ("Unread notice: …"), expanded and
  selected states, 48 dp tap targets (checked by tests), and layout tested
  at 2× text size.

**Bonus (all three)**

- **Category chips**: Exams / Classes / General.
- **Swipe** a card to flip read/unread, with **UNDO**. Screen readers get the
  same action as a custom action.
- **Attachment chip** on notices with a link. It copies the link (see "What I cut").

**Mock API contract** (`lib/core/network/mock_adapter.dart`)

| Call | Returns |
|---|---|
| `GET /notices` | `200 {server_time, notices: [...]}` |
| `GET /notices?filter=unread` | same shape, unread only |
| `POST /notices/{id}/read` | `200 {id, is_read: true}` |
| `POST /notices/{id}/unread` | `200 {id, is_read: false}`, added for the Figma "Mark unread" button |
| `POST /notices/read-all` | `200 {updated: <count>}` |

The mock keeps read flags in memory, so the next GET reflects them. It also
does a quick real connectivity check, which is why airplane mode shows the error view.

---

## Architecture

```
lib/
  main.dart                 bootstrap: EasyLocalization, ProviderScope (overrides), MaterialApp.router
  app/                      router (one route) + theme: AppColors, AppSpacing, AppRadii, text styles, theme mode
  core/
    error/                  AppFailure: Network / Server / Unknown → a translation key, never raw text
    network/                Dio client, mock adapter, debug flags
    storage/                LocalStore (read flags), SharedPreferences provider
    l10n/                   Bangla digits
    widgets/                Pill / PillButton, skeleton, empty/error StateView
  features/notices/
    domain/                 Notice (freezed), NoticeCategory, NoticeRepository (abstract), its provider
    data/                   DTOs, Dio remote source, repository impl (merges local flags), factory
    presentation/           controllers/ (controller + state); screens/ (notices screen); widgets/ (header, chips, card, swipe, snackbars)
```

- **Presentation never imports data.** The repository *interface* and its
  provider live in `domain/`. `main.dart` is the only file that knows the data
  layer: it overrides `noticeRepositoryProvider` with the real implementation.
  Tests override it with a fake.
- **State:** a single `NoticesController` (Riverpod `AsyncNotifier`, generated)
  holds `NoticesState { all, filter, pendingIds, markingAll, expandedId }`. The
  unread count and the visible list are derived from it, never stored.
- **Errors:** the data layer turns every Dio or parsing error into an
  `AppFailure`. The UI shows only localized text such as `'errors.network'.tr()`.

## Key decisions

1. **Optimistic update + rollback in one helper.** `_saveReadState` changes the
   screen first, saves, and puts the old value back if the save fails. Open,
   Mark unread, swipe and Undo all use it, so the rules live in one place.
   Mark all read uses the same pattern with a snapshot of every flag.
2. **Actions return `AppFailure?` instead of emitting events.** The widget that
   started an action awaits it and shows the snackbar. That's simpler to read
   and test than a separate event stream.
3. **RETRY sets, never toggles.** Retrying a failed open calls `markRead`, which
   opens the card and marks it read, so a retry can never close a card by mistake.
4. **Read flags stored as `{id: true/false}`, not a set of read ids.** With only a
   set, "Mark unread" on a notice the server says is read would be lost on restart.
   A flag saved on the phone wins over the server value.
5. **The open card stays visible in the Unread filter** after it is marked
   read, so it doesn't vanish under the user's finger. It leaves when closed.
6. **Riverpod auto-retry is off.** Riverpod 3 retries failed providers by
   default, which would hide the error view and use up "Fail next load".
7. **Header, chips and list scroll together** (`CustomScrollView`). At 2× text
   a fixed header overflowed small phones; now nothing overflows, which a test checks.
8. **Dates without `intl`.** Weekday and month names live in the translation
   JSON and digits are converted for Bangla, so no package outside the allowed list was needed.
9. **`material_ui` localization delegates.** In Flutter 3.50, Material is a
   separate package (`material_ui`). Its delegates must be added next to
   easy_localization's, or Material widgets crash in Bangla. A test caught this.
10. **Generated code is committed**, so a reviewer can clone and run without build_runner.

## What I cut

- **Opening links.** `url_launcher` is not in the allowed package list, so the
  attachment chip copies the link and says "Link copied".
- **Inter font.** The design uses Inter, but bundling a font file felt out of
  scope, so the app uses the platform font (SF / Roboto). Bangla uses the system font.
- **Pagination and real-time updates.** There are only 12 mock notices.
- **Golden (pixel) tests.** Visual fidelity was checked by eye against Figma on
  the iOS simulator, in light, dark and Bangla.
- **The 5 s mock delay also applies to saves.** It keeps a single latency
  constant, but a failed save takes 5 s to roll back.

## What I'd do with more time

- A real backend behind the same `NoticeRepository` (only the Dio adapter changes),
  with retry and backoff for saves, and an offline queue that syncs later.
- Push notifications, deep links to a notice, and `url_launcher` for attachments.
- Golden tests for each Figma state, plus an integration test on a device.
- Bundle Inter plus a Bangla-friendly font (e.g. Hind Siliguri) for consistent typography.
- A per-request latency setting (short for saves, long for loads).
- Analytics on which notices are opened, to show schools what students actually read.

## Built with Claude

This application was completed with **Claude Code** (Anthropic) as a pair
programmer.

- **Template file:** the project started from a written template,
  [.claude/CLAUDE.md](.claude/CLAUDE.md). It holds the goal, the hard rules
  from the brief, the folder layout, the state model and the phase-by-phase
  delivery plan. Claude followed it for every step.
- **Template folders:** the code uses the standard feature-first layout from
  that file: `lib/app`, `lib/core` and `lib/features/notices/{data,domain,presentation}`.
- **Workflow:** one phase per prompt, then `flutter analyze`, `dart format`,
  tests and a commit after each phase.
- **Design:** taken from the Figma file through the Figma MCP tools.

I reviewed every file and can explain each design choice.
