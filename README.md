# Catholic Library

Catholic Library is an iPhone app in the Lumen Viae look. It holds Holy Scripture (Douay-Rheims beside the Latin Vulgate), the catechisms, the Fathers and Doctors of the Church, the councils, papal documents, lives of the saints, spiritual classics, prayers in Latin and English, and the liturgical calendar (traditional and modern).

The look is Lumen Viae's: "a dark chapel lit by one candle". Night grounds, cream type in Cinzel and EB Garamond, gold used sparingly, and one gold act per screen.

## What is here

| Path | What it is |
|---|---|
| `Packages/LumenDesign` | The design system as a Swift package: themes, colours, fonts, motion, buttons, sheets, ledger rows. The app depends on it and never writes a colour or font of its own. |
| `design/tokens.json` | The design tokens, the same file as the Lumen Viae design system artifact. |
| `docs/design-tokens.md` | The tokens explained, with the rules for using them. |
| `docs/screens.md` | The five screens from the design canvas and how each is built. |
| `CLAUDE.md` | The short guide Claude reads in every session. |
| `.claude/skills/` | Project skills: building a screen, applying the design system, and handling Catholic texts. |

The design canvas: [Catholic Library: iOS screens](https://claude.ai/artifact/EroqLNWXzpJrMpPn1ZGLBi).

## Getting started

1. Open Xcode 16 or later and create the iOS app project at the repo root (`App/CatholicLibrary.xcodeproj`, product name Catholic Library, SwiftUI, iOS 17). The Xcode project is not checked in yet.
2. Add the local package: File > Add Package Dependencies > Add Local, choose `Packages/LumenDesign`.
3. In the app's `init`, call `FontRegistrar.registerBundledFonts()`.
4. On the root view, apply `.dynamicTypeSize(...DynamicTypeSize.appMaximum)` and `.pageGround()`.
5. Set `UIUserInterfaceStyle` to `Dark` in the target's Info settings. All three themes are dark.

## Fonts and icons

Cinzel and EB Garamond are bundled under the SIL Open Font License (`Packages/LumenDesign/Sources/LumenDesign/Resources/Fonts/OFL.txt`). The `ph-*` icons are Phosphor Light (MIT).

## Not copied

iPieta is a functional reference only. Nothing of its name, branding, artwork or text is used here.
