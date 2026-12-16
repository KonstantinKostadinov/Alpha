# Bulgarian and English

## Catalogs (`Resources/`)

| File | Content |
| --- | --- |
| `Localizable.xcstrings` | The app's texts. The key is the Bulgarian text from the code |
| `SampleData.xcstrings` | Names and texts of the dummy data. Delete it together with `SampleData.swift` |
| `InfoPlist.xcstrings` | App name under the icon |

## Adding a text

1. Write it in Bulgarian. In SwiftUI a literal is enough: `Text("Запази")`.
2. Where a `String` is expected, it must be `String(localized: "…")`. A plain literal there is never translated.
3. Build in Xcode, open the catalog, fill in English. `TranslationTests` fails while English is missing.

- **Same Bulgarian word, two meanings:** give it its own key, like `LocalizedStringResource.startTime` ("Начало" is both "Home" and "Start").
- **Counts:** use a number in the text and plural forms in the catalog, not `count == 1 ? … : …`. The exception is a label under a number, such as the cards in the diary, where the text itself has no number.
- **Dates and times:** only through `Dates.swift`. Bulgarian has fixed patterns from the design, other languages follow the system, including the 12-hour clock.
- **What users type** is shown as written, never translated.

Terms in English: session, drill, advice, log (what a player writes), note (what a coach writes), block.

## Switching the language

iOS does it: Settings → Apps → Tennis Diary → Language. This also changes system texts such as the date picker, search and the photo picker, which a switch inside the app cannot do. `UIPrefersShowingLanguageSettings` in `TennisDiary-Info.plist` shows the row even on a phone with one language.

## Do not set the development language to English

It must match the language of the texts in code. With `en`, iOS fills every text that has no explicit Bulgarian entry with the English one, so Bulgarian phones show English. This was tried.
