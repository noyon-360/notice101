# CLAUDE.md — Notice 101 (Flutter assessment, 10 Minute School)

## 1. Goal
Build **Notice 101**: a small, polished notice board on a **single screen** in Flutter.
Students see notices, unread ones stand out, tapping a notice **expands it in place** and
**marks it read instantly**. A failed save must **roll back kindly** (item becomes unread again,
snackbar with Retry, no raw error text).

Finishing the core well beats starting everything. I (the developer) must be able to explain every
file and every design choice, so keep the code small, readable and consistent. No clever tricks.

## Design source of truth (Figma)
File: https://www.figma.com/design/Wg8j1qgdHrtGGE1ReiHg11/Notice-101---Flutter-Assessment
(fileKey `Wg8j1qgdHrtGGE1ReiHg11`, page 1, frames are 390×844)

| Screen | Node ID | Use for |
|---|---|---|
| 1 · Notices | `1:15` | list, chips, unread badge, unread vs read cards |
| 2 · Notice opened (in place) | `1:101` | expanded card: body, "✓ Read", attachment chip, Mark unread |
| 3 · Save failed (rollback) | `1:188` | snackbar "Couldn't mark as read" + RETRY, item back to unread |
| 4 · Loading (skeleton) | `1:263` | skeleton cards |
| 5 · Empty (Unread filter) | `1:311` | "You're all caught up" |
| 6 · Error (Retry) | `1:338` | error view + Retry button |
| 7 · Notices (Dark) | `1:367` | dark theme |

How to use it: if the Figma MCP is available, call `get_design_context` / `get_screenshot` with the
fileKey and node IDs above and follow the layout, spacing, radii and states. Colour tokens are Figma
variables in collection **Notice101 Colors** (Light/Dark): bg, surface, primary, primaryTint, text, muted,
danger, border, onPrimary, skeleton, snack, onSnack — map them 1:1 to the Flutter ThemeExtension
(`AppColors`). Card radius 16, chip/pill radius 100, icon tile 40×40 radius 12, screen padding 20,
list gap 12. The Figma is English-only (font has no Bangla); Bangla uses the same layout.
The "EN | BN" pill in the header is the language toggle. If the Figma tools are unavailable, follow
the descriptions in this file. The brief's own wireframes show the same three core screens.

Mood: calm, clear, scannable. Unread = obvious at a glance; read items fade back.
Palette: primary `#0891B2`, tint `#E6F6FA`, ink `#0F2530`, danger `#E5484D`. Light + dark mode.

## 2. Hard rules (from the brief — never break)
- Latest stable Flutter, Dart 3.
- Packages: `flutter_riverpod` + `riverpod_annotation` (+ `riverpod_generator`, `build_runner`),
  `go_router`, `dio`, `freezed` (+ `freezed_annotation`, `json_serializable`), `easy_localization`,
  `shared_preferences`.
- Folder per feature: `lib/features/<name>/{data,domain,presentation}`.
  **Presentation never imports data.** Presentation talks only to domain + Riverpod providers.
- English + Bangla via `easy_localization`. **No hard-coded user-visible text.**
- Colours and spacing come from the theme (ThemeExtension for spacing/radii). No magic numbers in widgets.
- Light and dark mode.
- Mock data only. No real API keys.
- `flutter analyze` clean, `dart format .` applied.
- No separate detail screen. The card expands in place.

## 3. Functional scope
### Must have
1. Fetch notices through a **repository** from a **mock API** (local JSON asset, answered after a
   configurable delay, default **5 s**; brief also says ~0.5 s — keep it one constant `kMockLatency`).
2. List with **All / Unread** filter chips and an **unread count badge**. Pull-to-refresh.
3. **Optimistic mark-as-read on open** and **Mark all read**, both with **rollback** if the mock save fails.
   **Protect against double taps** (in-flight guard per id + one for mark-all).
4. Tap a notice → expands in place to full text. Unread badge counts down immediately.
5. Read state **survives app restart** (shared_preferences).
6. States on every list/fetch: **Loading** (skeleton placeholders, visible during the 5 s delay),
   **Empty** (empty-state UI; Unread filter shows "You're all caught up"),
   **Error** (message + Retry; turn internet off to see it, Retry works after reconnecting).
7. Unread is obvious **without colour alone** (bold title + "NEW" label + accent border + filled icon).

### Bonus (only after Must-haves are done and committed)
- Category filter chips (Exams / Classes / General).
- Swipe to mark read/unread with Undo.
- Attachment chip when a notice has a link.

## 4. Mock API (Dio mock adapter preferred; plain fake is acceptable)
| Call | Returns | Notes |
|---|---|---|
| `GET /notices` | 200 `{server_time, notices:[...]}` | all |
| `GET /notices?filter=unread` | 200 same shape | only `is_read:false` |
| `POST /notices/{id}/read` | 200 `{id, is_read:true}` | mark one |
| `POST /notices/read-all` | 200 `{updated:<count>}` | mark all |

- Read flags are kept **in memory inside the mock API**; next GET reflects them.
- Read flags are also persisted locally (shared_preferences: set of read ids) and merged on load.
- **Debug switch** (`DebugFlags`, toggle exposed in a small debug menu/long-press on title in debug mode only):
  "fail next load" and "fail next save" — each fails **once**, then resets. No random errors.
- Data: `assets/mock/notices.json` — **12 notices**, English + Bangla
  (`id, category, title_en, title_bn, body_en, body_bn, published_at, is_read`, optional `link`).
  Categories: classes, exams, general. The brief's PDF text for Bangla is garbled — write correct Bangla
  yourself. Mix of read/unread (about 5 unread). All fictional.

## 5. Architecture
```
lib/
  main.dart                      # bootstrap: EasyLocalization, ProviderScope, MaterialApp.router
  app/
    router.dart                  # go_router (single route "/")
    theme/ (app_theme.dart, app_colors.dart, app_spacing.dart)   # ThemeExtensions, light+dark
  core/
    network/ (dio_client.dart, mock_adapter.dart, debug_flags.dart)
    storage/ (local_store.dart)  # shared_preferences wrapper
    error/ (app_failure.dart)    # typed failures; UI never shows raw exceptions
    widgets/ (skeleton.dart, state_views.dart)
  features/notices/
    domain/    notice.dart (freezed), notice_category.dart, notice_repository.dart (abstract), failures
    data/      notice_dto.dart, notices_remote_source.dart (dio), notice_repository_impl.dart, providers
    presentation/
      notices_screen.dart, notice_card.dart, filter_chips.dart, unread_badge.dart,
      notices_controller.dart (riverpod_annotation AsyncNotifier), snackbar helpers
assets/ mock/notices.json, translations/{en,bn}.json
test/  unit tests: repository merge of local read flags, controller optimistic update + rollback + double-tap
```
Rules: repository interface lives in **domain**; its implementation + providers wiring in **data**;
the presentation layer reads providers exposed from a `notices_providers.dart` in **domain-facing** API
(controller depends on the abstract repository only). Keep DTO ↔ entity mapping in data.

### State model
`NoticesState { List<Notice> all, NoticeFilter filter, Set<String> pendingIds, bool markingAll, String? expandedId }`
- `unreadCount` derived. Filtered list derived.
- `open(id)`: toggle expansion; if unread and not in `pendingIds` → optimistic set read, add to pending,
  call repo, on failure revert to unread + emit one-shot "save failed" event → snackbar with Retry (re-runs open/mark).
- `markAllRead()`: snapshot previous, optimistic update, repo call, rollback snapshot on failure + snackbar Retry.
- `refresh()`: pull-to-refresh keeps list visible, shows skeleton only on first load.
- Errors surface as `AppFailure` → localized message. Never `e.toString()` in UI.

## 6. Delivery plan (commit after each phase — at least 3 meaningful commits, aim for 8+)
1. **chore: scaffold** — `flutter create`, deps, analysis options, folder skeleton, easy_localization setup, theme (light/dark), README stub, `PROMPTS.md`.
2. **feat: domain + mock api** — Notice entity, repository interface, mock JSON (12), Dio mock adapter, debug flags, local store.
3. **feat: notices list** — controller, list, filter chips, unread badge, pull-to-refresh, skeleton/empty/error states.
4. **feat: open + mark read** — in-place expansion, optimistic read, persistence, double-tap guard.
5. **feat: rollback + mark all** — failure handling, snackbar Retry, mark all read.
6. **feat: localization + dark mode polish** — all strings in en/bn, language toggle, a11y labels/semantics, dark mode check.
7. **test:** unit/widget tests for the logic above.
8. **bonus (optional):** category chips, swipe with undo, attachment chip.
9. **docs:** README (how to run, key decisions, what I cut, what I'd do with more time, AI usage log pointer), screenshots list.

## 7. Quality bar / definition of done
- `flutter analyze` → no issues. `dart format .` → no changes.
- `flutter test` passes.
- Loading skeleton visibly stays 5 s; Empty (comment out mock response or Unread filter) shows empty UI;
  Error (debug "fail next load" or airplane mode) shows message + working Retry.
- Failed save: item flips back to unread, badge count restores, snackbar with Retry, no raw error.
- Kill and relaunch the app: read state is kept.
- Both languages and both themes checked on one phone-size layout.
- Accessibility: tap targets ≥ 48dp, `Semantics` labels for unread state ("Unread notice: …"), text scales.

## 8. Deliverables checklist
- [ ] Public Git repo, ≥ 3 meaningful commits (conventional-commit style)
- [ ] flutter analyze clean, code formatted
- [ ] README: how to run, key decisions, what I cut, what I'd do with more time
- [ ] **AI usage log:** every prompt I send, one by one, in `PROMPTS.md` (README links to it). Append each prompt verbatim.
- [ ] Screenshots of every screen on one phone (list, opened, save failed, loading, empty, error, dark) in `docs/screenshots/`
- [ ] 30-second screen recording (I will record this myself)
- [ ] Repo stays **public** during hiring; paste link into the application form

## 9. Working agreements for Claude Code
- Work phase by phase. After each phase: run analyze + format + tests, then commit with a clear message.
- Before writing a file, say in one line what it is for; keep files small (<200 lines when possible).
- Don't add packages outside the list in §2 without asking.
- Don't invent features beyond §3. Ask when something is ambiguous.
- After each phase, give me a 3-line summary I can explain in an interview ("what / why / trade-off").
- Append my prompts to `PROMPTS.md` as we go.