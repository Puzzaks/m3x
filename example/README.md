<div align="center">
  <h1>m3x UI Playground</h1>
  <h3>Material 3 eXtended (m3x) Design System & Component Showcase</h3>
    An interactive testing playground and showcase app for the Material 3 eXtended (m3x) package ecosystem by Puzzak
    <br>
    (so I don't have to fix the same overflow bug in six repositories ever again!)
    <br>
  <!-- Badges -->
  <a href="https://github.com/Puzzaks/m3x">
    <img src="https://img.shields.io/badge/release-v1.0.0--PLAYGROUND-009688?style=flat-square" height="20" alt="Latest Release"></a>
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Flutter-Material_3_eXtended_(m3x)-02569B?style=flat-square&logo=flutter&logoColor=white" height="20" alt="Flutter Material 3 eXtended"></a>
  <a href="https://github.com/Puzzaks/m3x/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/Puzzaks/m3x?style=flat-square" height="20" alt="License"></a>
</div>

<br>

> You MUST find each and every way to make mistakes while still adhering to the prompt — and then build a playground so you can spot them all on one screen.

---

### Features
 - **Modular Material 3 eXtended (m3x) Ecosystem**: Built on the `m3x` umbrella package and modular leaf/complication packages (`m3x_ui`, `m3x_chat`, `m3x_core`, `m3x_dict`, `m3x_gh`, `m3x_mesh`, and `m3x_storage`).
 - **100% Backwards-Compatible `elements.dart`**: Drop-in compatible with `Cards`, `CardContents`, `Category`, and `TextPart`, with responsive `Expanded`/`LayoutBuilder` internals replacing hardcoded physical screen-width math.
 - **Interactive Component Playground**: Live theme/seed switching, viewport width simulator (stress-testing narrow foldables to wide desktop layouts), multi-column & reorderable segmented card groups, sparkline telemetry cards, onboarding wizard, and dictionary/logger debuggers.
 - **Adaptive Layouts & Complications**: Showcases `SliverPageScaffold`, `AdaptiveNavScaffold`, `M3xAdaptiveMasterDetail`, `M3xAdaptiveSplitHero`, `M3xAdaptiveContentFrame`, `SettingsBentoHeader`, `MotionBlurContainer`, and chat/GitHub complications.

### Packages in This Repo

| Package | Path | Dependencies | Purpose |
| :--- | :--- | :--- | :--- |
| **`m3x`** | [`../packages/m3x`](../packages/m3x) | Re-exports all 7 `m3x_*` packages | Umbrella package providing `M3x.init()` to auto-derive app identity, version dates, dependencies, native launcher icons, storage box names, and GitHub coordinates from `pubspec.yaml`. |
| **`m3x_ui`** | [`../packages/m3x_ui`](../packages/m3x_ui) | Pure `flutter` SDK | Core Material 3 eXtended (m3x) `elements.dart` (`Cards`, `CardGroup`, `ReorderableCardGroup`, `CardContents`, `Category`, `TextPart`) + `bento.dart`, `scaffolds.dart`, `pickers.dart`, `onboarding.dart`, `telemetry.dart`, `motion_blur.dart`, and `monetization.dart`. |
| **`m3x_chat`** | [`../packages/m3x_chat`](../packages/m3x_chat) | `m3x_ui`, `flutter_markdown_plus`, `url_launcher` | AI/assistant chat UI complication (`ChatMessage`, `ChatBubbleList`, `ChatMessageBubble`, `ChatAnimatedSkeleton`, `ChatThoughtsBlock`). |
| **`m3x_core`** | [`../packages/m3x_core`](../packages/m3x_core) | Pure `flutter` SDK | Shared non-UI utilities: consecutive-deduplicating `AnalyticsService` logger and unified byte/throughput/duration formatters (`M3xFormatters`). |
| **`m3x_dict`** | [`../packages/m3x_dict`](../packages/m3x_dict) | `flutter`, `http` | Standalone 3-tier JSON localization engine (`Dictionary`, `DictionaryStorage`) with pluggable cache, bundled assets, and non-blocking SWR remote HTTP refresh. |
| **`m3x_gh`** | [`../packages/m3x_gh`](../packages/m3x_gh) | `m3x_ui`, `m3x_core`, `http`, `flutter_markdown_plus`, `url_launcher` | Standalone GitHub Repository Explorer (root Markdown doc tabs, Issues & comments, Releases with asset downloads, Security Advisories, and PAT auth). |
| **`m3x_mesh`** | [`../packages/m3x_mesh`](../packages/m3x_mesh) | `m3x_core` (Android plugin) | Inter-App Agentic Mesh Protocol over Android `ContentProvider` IPC, headless native Kotlin tool calling, MCP-compatible tool schemas, and Gemma/JSON tool-call parsing. |
| **`m3x_storage`** | [`../packages/m3x_storage`](../packages/m3x_storage) | `m3x_core`, `m3x_dict`, `hive_ce_flutter` | Opinionated Hive persistence middleware with type-safe primitive accessors, chat history helpers, and `asDictionaryStorage()` adapter. |

### Resources
- **Repository Overview**: [Main README](../README.md)
- **Changelog**: [Full history](CHANGELOG.md)
- **Roadmap**: [Future plans](ROADMAP.md)
- **License**: [The Unlicense](../LICENSE)

---

### Disclaimer
Material 3 eXtended (`m3x`) is an independent design system and testing playground created for Puzzak's application ecosystem (`PTK`, `PAIOS / geminilocal`, `the2k48`, `Website`, `ggscanus`, `binotool`) and is not affiliated with or endorsed by Google. All trademarks are property of their respective owners.

### Credits
 - [Google Antigravity](https://antigravity.google/) for AI reviews, cross-project auditing, and suggestions during development!<br>
 - And to Armed forces of Ukraine for keeping me safe. [Stand with Ukraine](https://war.ukraine.ua/support-ukraine/)!
