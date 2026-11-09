# Asset naming

All images live in `SproutGarden/Assets.xcassets`. Every image has 1x, 2x and 3x PNGs with transparent backgrounds.

Names are lowercase with hyphens. The part after the prefix matches the Swift enum case exactly, so code can build the name with string interpolation (for example `"tree-\(kind)-\(stage)"`).

## Trees – `Trees/`

`tree-<TreeKind>-<stage>`

| Stage | Name | physical | mental | social |
|---|---|---|---|---|
| 0 | Seed | `tree-physical-0` | `tree-mental-0` | `tree-social-0` |
| 1 | Sprout | `tree-physical-1` | `tree-mental-1` | `tree-social-1` |
| 2 | Sapling | `tree-physical-2` | `tree-mental-2` | `tree-social-2` |
| 3 | Blooming | `tree-physical-3` | `tree-mental-3` | `tree-social-3` |

- Size: 160 × 200 pt (4:5). The tree's base sits at the bottom centre, so `anchor: .bottom` animations pivot from the trunk.
- Physical blooms with apples. Mental and social bloom with flowers.
- Use in code: `TreeView(kind: .physical, stage: 2)`

## Characters – `Characters/`

`buddy-<BuddyKind>` (full body) and `buddy-<BuddyKind>-head` (head only, for round profile buttons)

`sprout`, `puppy`, `kitty`, `bunny`, `bear`, `panda`, `cow`, `pigtails`, `glasses`

- Full body: 120 × 149 pt. Head: 120 × 120 pt.
- All characters use the happy face.
- Use in code: `BuddyView(kind: .sprout, size: 86)` or `BuddyView(kind: .sprout, size: 42, headOnly: true)`

## Mood faces – `MoodFaces/`

`mood-<case>`, covering both the `Mood` enum (check-in) and the `Feel` enum (after a challenge).

| Name | Used for |
|---|---|
| `mood-happy` | Mood, Feel |
| `mood-calm` | Mood, Feel |
| `mood-okay` | Mood, Feel |
| `mood-stressed` | Mood |
| `mood-tired` | Mood, Feel |
| `mood-down` | Mood |
| `mood-energised` | Feel |
| `mood-notSure` | Feel |

- Size: 60 × 60 pt.
- Use in code: `MoodFace(mood: .happy)` or `MoodFace(feel: .notSure)`

## Weather – `Weather/`

`weather-<sky>`: one icon for each garden sky. Each check-in mood maps to a sky, the same as in the prototype.

| Name | Label | Mood |
|---|---|---|
| `weather-sunny` | Sunny | happy |
| `weather-soft` | Soft sunshine | calm |
| `weather-partly` | Partly cloudy | okay |
| `weather-rain` | Gentle rain | stressed |
| `weather-overcast` | Overcast | tired |
| `weather-quiet` | Quiet and cloudy | down |

- Size: 64 × 64 pt.
- Use in code: `Image("weather-rain")`

## App icon – `AppIcon.appiconset/`

`sprout-icon-any.png`, `sprout-icon-dark.png`, `sprout-icon-tinted.png` (1024 × 1024 each).

## Adding a new image

1. Name it with the pattern above, using the exact enum case.
2. Drag the PNGs into the right folder in Xcode's asset catalog.
3. Add a line to `docs/credits.md`.
