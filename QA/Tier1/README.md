# SweetFocus quality audit

This audit covers the December Tier-1 matrix and the existing Brazilian Portuguese localization. The app defaults to US English. English and French regional variants share copy where it fits, and formatting follows the system region.

- The built app and widget carry all 340 localization keys and all 188 catalog fields in each of 19 bundled localizations. These cover the 15 Tier-1 markets, Brazilian Portuguese and three existing language aliases. The audit checks stable IDs for 12 gardens, 36 rituals and 52 weekly programs. [Compiled audit](compiled-localization-audit.json)
- iPhone and iPad passed the session flow, locale resolution and fallback, bundle naming, plurals, and reversible onboarding checks. German and Japanese garden and onboarding captures came from those same simulator runs. [iPhone results](iPhone/locale-results.json) · [iPad results](iPad/locale-results.json)
- Copy review clarified when to use two Italian weekly programs and corrected the German harvest notification. The compact iPhone layout brings the task action above the tab bar. A second iPhone run verified it during the session, after completion and after reopening the app. [Verification](Polished/iPhone/home-results.json) The full-height iPad garden keeps the timer and task below the scene.
- The garden, bud, fruit and opening sequence use original drawings. Focus sessions stay quiet. Optional reminders follow the existing notification settings. The icon is unchanged.

[Original iPhone home capture](iPhone/home-en-US.png) · [Updated iPhone home](Polished/iPhone/home-en-US.png) · [English overview](../Visual/overview.png) · [iPad home capture](iPad/home-en-US.png) · [German garden](iPhone/market-garden-de-DE.png) · [Japanese garden](iPhone/market-garden-ja-JP.png) · [Onboarding recording from the preceding visual QA run](../Visual/onboarding.mp4)

The localization review sampled meaning and verified every compiled key. Visual checks covered the iPhone and iPad simulators in US English, German and Japanese. Physical devices, the live widget gallery and native-speaker review of every string remain outside that visual coverage.
