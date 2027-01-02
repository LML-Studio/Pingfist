# The Daily Crit

The paper works offline. **WoW Forever** carries ten dated reports with Wowhead credit. **Tavern Talk** has six illustrated jokes. **Crime News** builds five case files from this character's saved match history and fills any empty slots with labeled fiction. The reader sends nothing to other players or websites.

Open **Apps > Daily Crit** or use `/ipeel dailycrit` in phone mode. The date beside **Offline edition** shows when the editor checked the bundled issue. Select a headline to mark it **Read**. **Larger text** trades the illustration for space. **With art** brings it back. **Next** cycles through that section. **Headlines** or Back restores your place in the list. Each desk keeps its scroll position until you return to Apps. Read marks and print size last until a UI reload. The phone's Previous, Next, Use and Back bindings also work.

The [reader](../../iPeel/Apps/News.lua) owns the PvP desk and selects six original watch illustrations from `Media/DailyCrit/`. It reads up to five valid results in reverse insertion order from the existing per-character ledger. Never add these results or a player's data to the edition JSON. The [player guide](../../docs/wiki/Daily-Crit.md#why-am-i-wanted) explains the labels and the difference between a measured zero and an absent figure.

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

1. Choose a cutoff and compare the [Wowhead Forever index](https://www.wowhead.com/forever/news) with its [public RSS feed](https://www.wowhead.com/news/rss/forever). Filter on **Forever**. Even this feed includes general WoW stories. Follow each original article and check the scope, timing and any corrections. Separate a player's observation from a confirmed change. Mark temporary events with their original dates.
2. Write short original summaries in English and review translations. Update [news.json](edition/news.json) with the canonical articles and feed times, and [updated.txt](updated.txt) with the date you checked the issue. Keep the six jokes in [satire.json](edition/satire.json) under the internal key `satire`. Only the publisher name and story date travel to the reader. The source links and timestamps stay here.
3. Run `python -B tools/news/build.py --public` from the repository root. Review the generated text and art. Update the reviewed digest in [kit.py](../kit.py), the snapshot expectations in [news_build.py](../../tests/news_build.py) and [news.lua](../../tests/news.lua), and the source table below. Update matching browser tests and player screenshots. Run the checks below. The builder has no network access.

### Edition checked on 2027-01-01

The public feed snapshot at 22:16:33 UTC-06:00 and the index agreed on the following ten **Forever** stories in order. The December 23 item 384336 was filed under general WoW. The dates below are publication dates, not a promise that a weekly quest or balance change is still current.

| Published (UTC-06:00) | Summary and primary article | Art |
| --- | --- | --- |
| 2026-12-22 14:31:02 | [Chili loses its spell power kick](https://www.wowhead.com/forever/news/nerfs-to-dragonbreath-chili-and-oil-consumables-in-wow-forever-384329) | `chili` |
| 2026-12-22 13:20:00 | [A faster cast from your helm](https://www.wowhead.com/forever/news/arcanum-of-rapidity-enchant-buffed-for-casters-in-wow-forever-hotfix-384328) | `haste` |
| 2026-12-22 12:40:03 | [A hitch in the tribute run](https://www.wowhead.com/forever/news/another-solo-farm-bites-the-dust-rogue-dmt-nerfed-384327) | `daggers` |
| 2026-12-22 10:27:09 | [Three names on the bounty](https://www.wowhead.com/forever/news/complete-stratholme-and-scholomance-for-this-weeks-gold-quest-in-wow-forever-384325) | `bounty` |
| 2026-12-22 09:00:00 | [New name, same elusive moose](https://www.wowhead.com/forever/news/rare-mount-drop-from-hyjal-summit-renamed-in-wow-forever-384296) | `moose` |
| 2026-12-21 20:58:16 | [The terrace bites back](https://www.wowhead.com/forever/news/another-mage-gold-farm-removed-shapers-terrace-hotfixed-in-wow-forever-384321) | `venom` |
| 2026-12-21 16:40:30 | [Less bite from the shadows](https://www.wowhead.com/forever/news/eighth-boss-of-barrow-deeps-nerfed-in-wow-forever-384318) | `orb` |
| 2026-12-21 12:59:46 | [Fire and Arcane get a lift](https://www.wowhead.com/forever/news/mage-buffs-coming-tomorrow-with-weekly-reset-384317) | `comet` |
| 2026-12-21 12:18:59 | [Token rumors meet a locked door](https://www.wowhead.com/forever/news/blizzard-once-again-confirms-no-plans-for-wow-token-or-boost-in-forever-384316) | `lock` |
| 2026-12-21 09:00:00 | [Your first tier token is a quest](https://www.wowhead.com/forever/news/everything-about-tier-1-tokens-in-wow-forever-boss-drops-and-required-dungeons-384297) | `tier` |

Blizzard also specified [base damage for the mage adjustments](https://us.forums.blizzard.com/en/wow/t/mage-tuning-incoming-december-22/2457893/1). The jokes use their original editorial dates.

### Format

Each JSON file is a nonempty array. Files can sit directly under `edition/` or one directory below it. The compiler accepts up to 48 articles total, 256 KiB per file and 2 MiB across all inputs. Stories sort by descending date and publication time, then ascending id. Each desk uses a continuous vertical list. Use the wheel or drag vertically over a headline or long article.

| Field | Rule |
| --- | --- |
| `id` | Unique lowercase ASCII words or digits separated by single hyphens, up to 64 characters. |
| `date` | Valid `YYYY-MM-DD`. A report cannot postdate the issue. |
| `published` | Optional on news only. Use `HH:MM:SS` in the feed time zone. Undated times sort after timed stories on the same day. |
| `kind` | `news` and `satire` outside the local folder. Only `local` inside it. |
| `source` | Only for news, required. A canonical HTTPS article on Wowhead Forever or Blizzard. Exclude tracking, fragments and redirects. Duplicate source URLs and repeated Wowhead IDs are rejected. The compiler checks syntax and domain. Editors verify the facts. |
| `art` | Use a key from the table above or `forge` (campfire), `gate`, `harbor`, `sheep`, `fish`, `chest` or `press`. |
| `title`, `body` | A title up to 42 characters and an array of two or three paragraphs, up to 106 characters each. Keep them short for small screens. Use plain text without hyperlinks, control characters, WoW escape codes, backslashes or em dashes. |
| `translations` | Optional object keyed by `deDE`, `esES`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`. Each entry has its own title and body. English covers both English locales. Mexican Spanish uses the Spanish entry. Missing entries fall back to the master. |

No duplicate keys or extra fields are allowed. Files must be ordinary files. Linked and redirected paths are rejected. Keep the output under version control in a clean source tree. The compiler replaces only its own output and checks for changes before replacement.

## Checks and artwork

```sh
python -B tools/news/build.py --check --public
python -B tests/news_build.py
lua5.1 tests/news.lua
```

The reader fixture runs the phone and manifest with synthetic player data. It expects the public edition with ten reports and six jokes. It also simulates personal pages and a missing issue. Check the final kit in Forever, especially the font fallback, keyboard selection, large print, swipes, Back, combat interruption and both themes.

[art.cjs](art.cjs) contains the original vector illustrations, hand lettering and launcher. Rebuild art separately with `node tools/news/art.cjs` or verify it with `node tools/news/art.cjs --check`. Use Sharp 0.35.5 on the Node module path.

[forever.png](forever.png) is an original editorial illustration sheet made with OpenAI image generation. [forever.cjs](forever.cjs) cuts its ten panels into 512 by 256 BGRA textures with the same Sharp version. Run `node tools/news/forever.cjs --check` to compare all ten, or omit `--check` to rebuild those textures from the sheet. Only the TGA files ship in the add-on. No game art or publisher images are used.
