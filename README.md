# ChildCare

Repository bootstrap for the ChildCare project.

## Ownership

- Agent A: `docs/`
- Agent B: `docs/arch/`, `lib/models/`, `lib/services/`, `test/`
- Agent C: `lib/screens/`, `lib/widgets/`, `android/`
- Agent D: `docs/content/`, `assets/`, `assets/symbols/`

## Structure

```text
docs/
  Phase1_PRD.md
  arch/
  content/
lib/
  models/
  services/
  screens/
  widgets/
assets/
  symbols/
test/
android/
```

## Notes

- `android/` is reserved for the Android host app, with a target minimum SDK of 26 when the platform scaffold is added.
- Empty directories are tracked with `.gitkeep` placeholders.
