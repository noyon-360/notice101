# Notice 101

A small notice board for students, built in Flutter as a hiring assessment for
10 Minute School (Junior Product Engineer, Flutter).

> Work in progress. Full README (how to run, key decisions, what I cut, what I'd do
> with more time) is written in the final phase.

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Stack

Riverpod (+ generator) · go_router · dio · freezed / json_serializable ·
easy_localization (English + বাংলা) · shared_preferences. Light and dark theme.

## AI usage

Every prompt I sent to the AI assistant is logged verbatim in [PROMPTS.md](PROMPTS.md).
