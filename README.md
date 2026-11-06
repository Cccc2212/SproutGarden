# SproutGarden

A fresh SwiftUI project for check-ins, wellbeing challenges, rewards, and garden growth.

## Run locally

1. Open `SproutGarden.xcodeproj` in Xcode 27.2.
2. Select the **SproutGarden** scheme and an iOS 27.2 simulator.
3. Press **⌘R**. To run on a phone, select your development team under **Signing & Capabilities**.

## Team responsibilities

| Owner | Area | Proposed home |
| --- | --- | --- |
| Tracy | SwiftUI screens, layout, spacing, and reusable interface components | `SproutGarden/Views/` |
| Emme | Animation assets, app icon, and asset credits | `SproutGarden/Assets.xcassets/` and `SproutGarden/Animations/` |
| Chris | App state, interactions, check-ins, challenges, rewards, and garden growth | `SproutGarden/Logic/` |
| Div | ERD, Swift models, UUID primary keys, and relationships | `docs/erd.md` and `SproutGarden/Models/` |

Add folders as their first files land. Keep SwiftUI views focused on rendering and forwarding actions. Keep reward and growth rules in logic. Agree on entity names, UUID relationships, and the data a screen needs before wiring it to the store. Tracy can use sample data for previews and Emme can share proposed asset names early.

## Working together

- Start each task from an up-to-date `main`. Use a short feature branch such as `feature/check-in-models` and open a pull request.
- For changes that cross areas, ask the affected owner to review. Coordinate changes to the app entry point and Xcode project settings in the pull request.
- Include simulator verification and a screenshot for visible UI changes.
- Start with one shared milestone: record a check-in and show the agreed garden response. Settle the model and state interface together before adding the other flows.
