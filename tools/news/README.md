# The Daily Crit

The phone carries a dated edition of WoW Forever news and an illustrated satire desk. The paper works offline. Opening a story never reads a character, checks a website, sends chat or publishes a submission.

Open **Apps > Daily Crit** or use `/ipeel dailycrit` in phone mode. Choose **WoW Forever** or **Satire**, then a headline. Every joke says **Fiction** on the front page and inside. **Larger text** trades the illustration for space. **With art** brings it back. **Next** cycles through that desk. **Headlines** or Back returns to the page with the current story. Back again returns to Apps. Use the phone's existing Previous, Next, Use and Back bindings for keyboard navigation. The print size choice lasts for the current session.

## Add a personal story

Use a separate, private copy of the source tree. Create `tools/news/edition/local/` and save this example as `my-paper.json` inside it, in UTF-8. Replace the example with your own public-safe text. Leave out names, chat logs and private information.

```json
[
  {
    "id": "meet-the-press",
    "date": "2026-12-28",
    "kind": "local",
    "art": "press",
    "title": "Letters to the editor",
    "body": [
      "Dear editor, please print the fishing column on waterproof paper.",
      "Your last issue is still circling the drain in Booty Bay."
    ]
  }
]
```

Run this single command at the repository root with Python 3.10 or later. It uses only the standard library.

```sh
python -B tools/news/build.py
```

It rebuilds [NewsEdition.lua](../../iPeel/Apps/NewsEdition.lua) and prints its SHA-256. A validation error leaves the previous file intact. No installation or network access occurs. Include the rebuilt module in your next private iPeel update using the [installation guide](../../docs/INSTALL.md). Your **My page** desk carries the label **Unverified**. Moving all personal JSON files outside the edition folder and rebuilding removes that desk.

**Keep the generated file private too.** The local input directory is ignored by Git. The generated Lua file is tracked and contains your text. Never commit a personal edition or include it in a shared kit. Run `python -B tools/news/build.py --check --public` in the clean distribution checkout before packaging. This rejects local contributions and any stale or missing edition. It cannot identify personal information placed in public editorial copy.

## Refresh the public edition

An editor can request a new edition by specifying a cutoff date and supplying source articles or asking for fresh research on Wowhead Forever and Blizzard. Confirm the game, region, date, scope, details and any later correction on each original page. Keep first-hand observations separate from reported changes. Write a brief original summary in English, then review its translations. Only include verified reports in [news.json](edition/news.json). Put clearly invented jokes in [satire.json](edition/satire.json). Rebuild with the same command. No background updater, scraper, dynamic Lua import or remote feed is used.

Dates on the reporting desk identify **the change**, in ISO calendar format. A rolling hotfix article can list several days. Satire uses editorial issue dates. The December edition includes three reports and three original jokes.

| Change date | Story | Evidence |
| --- | --- | --- |
| 2026-12-18 | Camp buffs get a second wind | [Blizzard, December 18, Camping](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-18-2026) explains the temporary suppression of Mana Well. |
| 2026-12-18 | Winter helpers return to port | [Blizzard, December 18, Holidays](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-18-2026) records the Powderfuse Port fix. |
| 2026-12-17 | A shortcut for fallen raiders | [Wowhead Forever, December 17, The Barrow Deeps](https://www.wowhead.com/forever/news/more-mana-potions-and-herbalism-changes-wow-forever-hotfixes-for-december-17th-384290) and [Blizzard, December 17, Dungeons and Raids](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-18-2026) describe the ghost route. |

The [Wowhead Forever index](https://www.wowhead.com/forever/news) required JavaScript during this review. The direct story and Blizzard's dated notes were readable. This is a selection of reports, with no claim of complete or live coverage. Source URLs stay outside the game. Only the publication name is compiled.

### Format

Each JSON file is a nonempty array. Files can sit directly under `edition/` or one directory below it. The compiler accepts up to 48 articles total, 256 KiB per file and 2 MiB across all inputs. Stories sort by descending date, then ascending id. Each desk displays three headlines per page. Turn pages with the buttons, swipe across a story or use the mouse wheel over a headline.

| Field | Rule |
| --- | --- |
| `id` | Unique lowercase ASCII words or digits separated by single hyphens, up to 64 characters. |
| `date` | Valid `YYYY-MM-DD`. |
| `kind` | `news` and `satire` outside the local folder. Only `local` inside it. |
| `source` | Only for news, required. A canonical HTTPS article on Wowhead Forever or Blizzard. Exclude tracking, fragments and redirects. The compiler checks syntax and domain. Editors verify the facts. |
| `art` | `forge` (campfire), `gate`, `harbor`, `sheep`, `fish`, `chest` or `press`. |
| `title`, `body` | A title up to 42 characters and an array of two or three paragraphs, up to 106 characters each. Keep them short for small screens. Use plain text without hyperlinks, control characters, WoW escape codes, backslashes or em dashes. |
| `translations` | Optional object keyed by `deDE`, `esES`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`. Each entry has its own title and body. English covers both English locales. Mexican Spanish uses the Spanish entry. Missing entries fall back to the master. |

No duplicate keys or extra fields are allowed. Files must be ordinary files. Linked and redirected paths are rejected. Keep the output under version control in a clean source tree. The compiler replaces only its own output and checks for changes before replacement.

## Checks and artwork

```sh
python -B tools/news/build.py --check --public
python -B tests/news_build.py
lua5.1 tests/news.lua
```

The reader fixture runs the phone and manifest with synthetic player data. It expects the public edition with at least three stories on each public desk. It also simulates personal pages and a missing issue. Check the final kit in Forever, especially the font fallback, keyboard selection, large print, swipes, Back, combat interruption and both themes.

[art.cjs](art.cjs) contains the original vector illustrations, hand lettering and launcher. Rebuild art separately with `node tools/news/art.cjs` or verify it with `node tools/news/art.cjs --check`. Use Sharp 0.35.5 on the Node module path. The ten existing 32-bit TGA files are sufficient for editorial updates. No game art is extracted.
