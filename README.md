# Catholic Library

Catholic Library holds Holy Scripture (Douay-Rheims beside the Latin Vulgate), the catechisms, the Fathers and Doctors of the Church, the councils, papal documents, lives of the saints, spiritual classics, prayers in Latin and English, and the liturgical calendar (traditional and modern).

This is a monorepo for three parts that ship together:

| Folder | What it is | Stack |
|---|---|---|
| `ios/` | The iPhone app and its design system package | SwiftUI, iOS 17+ |
| `android/` | The Android app and its design system module | Kotlin, Jetpack Compose |
| `api/` | The hosted API that serves the library's texts and the calendar to both apps | Hono Worker on Cloudflare with D1; Python bulk import |
| `design/` | `tokens.json`: the one source of the look for both apps | |
| `docs/` | Tokens, screens, and how the parts fit | |

The look is Lumen Viae's: "a dark chapel lit by one candle". Night grounds, cream type in Cinzel and EB Garamond, gold used sparingly, one gold act per screen. Design canvas: [Catholic Library: iOS screens](https://claude.ai/artifact/EroqLNWXzpJrMpPn1ZGLBi).

## Specs and tasks

Specs and tasks live in Linear (team Catholic-Library). Begin at [Start here: Catholic Library](https://linear.app/abraham-rodriguez/document/start-here-catholic-library-f6e98bdf9312), which links every spec: design direction, screens, Saved options, the app guide, the API plan, contract, playbook and text sources, onboarding, and v1 remaining work. The markdown in `docs/` mirrors some of these for Claude; change both together.

New to Cloudflare, Claude, MCP or any tool named here? Read the [Primer: the tools, the services and how they connect](https://linear.app/abraham-rodriguez/document/primer-the-tools-the-services-and-how-they-connect-9aa3eca74398). It explains each service in plain words, how the pieces fit, how the project is built with Claude, and has a glossary.

## Working in it with Claude

`CLAUDE.md` at the root covers the whole repo. Each part has its own `CLAUDE.md` (`ios/`, `android/`, `api/`) that loads when you work there. Project skills in `.claude/skills/`:

- `lumen-design-system`: apply or review the look, on either platform
- `new-screen`: build a screen or sheet on iOS or Android
- `catholic-texts`: rules for every text and for the app's voice
- `api-content`: the content model and how the apps read it

## Getting started

- **iOS:** see `ios/README.md`.
- **Android:** open `android/` in Android Studio, or `cd android && ./gradlew :app:assembleDebug`.
- **API:** live at [catholic-library-api](https://catholic-library-api.rodriguez-abraham63.workers.dev/v1/health); see `api/README.md`. To run it on your own machine, follow [docs/api-playbook.md](docs/api-playbook.md).

## Licences

Cinzel and EB Garamond: SIL Open Font License (copies beside the fonts). `ph-*` icons: Phosphor (MIT). Component kits: SwiftUIX and Compose Unstyled (both MIT). The MIT licence asks for its notice in the shipped apps, so list both kits on the apps' acknowledgements page.

## Not copied

iPieta is a functional reference only. Nothing of its name, branding, artwork or text is used here.
