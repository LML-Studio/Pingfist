# Contributing to iPeel

Start with the [phone review](docs/PHONE.md) for the prototype or the [first call](docs/wiki/First-Call.md) for the native candidate. A useful observation names the map, faction, selected objective, gesture, expected text and actual result. For a new proposal, describe the decision it helps a player make in a match or between queues. For a service, include who receives the request, what the player must confirm and how to cancel.

Use the [source history](docs/HISTORY.md) and [project handoff](docs/HANDOFF.md) for the current storyboard, the Forever candidate and open validation work.

## Where feedback belongs

- [Share an idea](https://github.com/LML-Studio/iPeel/discussions/21) or browse [Discussions](https://github.com/LML-Studio/iPeel/discussions) for design tradeoffs and questions.
- [Issues](https://github.com/LML-Studio/iPeel/issues/new/choose) for reproducible native or browser defects and sanitized evidence. Search existing work before opening a duplicate.
- [Private reporting](SECURITY.md) for vulnerabilities or sensitive material.

## Native verification

Use Lua 5.1 and Python 3.10 or newer. The tests supply synthetic game events. No WoW installation is used.

```sh
lua5.1 tests/alpha/run.lua
lua5.1 tests/alpha/run.lua --audit
lua5.1 tests/alpha/run.lua --regressions
lua5.1 tests/phone.lua
lua5.1 tests/wake.lua
lua5.1 tests/heart.lua
lua5.1 tests/heart-rewards.lua
lua5.1 tests/partner_choice.lua
lua5.1 tests/guard_radio.lua
lua5.1 tests/wartalk.lua
lua5.1 tests/music-engine.lua
lua5.1 tests/music-ui.lua
lua5.1 tests/music.lua
lua5.1 tests/localization.lua
lua5.1 tests/issue53_town.lua
lua5.1 tests/issue53_field.lua
lua5.1 tests/issue53_consent.lua
lua5.1 tests/issue53_results.lua
lua5.1 tests/camera.lua
lua5.1 tests/comedy.lua
lua5.1 tests/dial.lua
lua5.1 tests/social.lua
lua5.1 tests/insights.lua
lua5.1 tests/stats-controls.lua
lua5.1 tests/stats-history.lua
lua5.1 tests/stats-login.lua
lua5.1 tests/stats-tablet.lua
lua5.1 tests/stats-trends.lua
lua5.1 tests/tablet.lua
lua5.1 tests/factions.lua
lua5.1 tests/letters.lua
lua5.1 tests/unread.lua
lua5.1 tests/glance.lua
lua5.1 tests/inbox.lua
lua5.1 tests/utilities.lua
lua5.1 tests/bank-ui.lua
lua5.1 tests/bank.lua
lua5.1 tests/bank-persistence.lua
lua5.1 tests/city.lua
lua5.1 tests/craft.lua
lua5.1 tests/craft_scan.lua
lua5.1 tests/craft_wire.lua
lua5.1 tests/discovery.lua
lua5.1 tests/discovery_phone.lua
lua5.1 tests/wuber_rider.lua
lua5.1 tests/wuber_eats.lua
lua5.1 tests/dispatch_locales.lua
lua5.1 tests/equestfax.lua
lua5.1 tests/field_chat.lua
lua5.1 tests/early_search.lua
lua5.1 tests/edition.lua
lua5.1 tests/flicker.lua
lua5.1 tests/music_login.lua
lua5.1 tests/news.lua
lua5.1 tests/pickups.lua
lua5.1 tests/warsong_phone.lua
lua5.1 tests/side_volume.lua
lua5.1 tests/edge_notices.lua
lua5.1 tests/pvpmark.lua
lua5.1 tests/taxi.lua
lua5.1 tests/widget-music.lua
lua5.1 tests/worldmap.lua
lua5.1 tests/worldmap_data.lua
python -B tools/news/build.py --check --public
python -B tests/news_build.py
python tests/migrate-profile.py
python tests/photos.py
python tests/read-field-check.py
python -B tests/kit.py
python -B -m unittest discover -s tests -p "import_music*.py"
python tools/kit.py
```

Run each top-level file in `tests/*.lua` in its own Lua process, including any later additions to the list. The [field matrix](docs/PLAYTEST.md#city-checks) covers the new routes. After building a clean kit, extract it into a fresh directory outside the game. Copy only the matching `tests` directory alongside the extracted `iPeel` folder. From there, run `lua5.1 tests/alpha/run.lua`, then `lua5.1 tests/alpha/run.lua --regressions`, then repeat every top-level Lua check in a separate process. Keep that test directory outside the distributable archive.

Both audit and regression modes enforce [the thirteen cases](docs/qa.md). Audit prints issue numbers for triage. The Lua checks cover the working tree. The kit records ZIP and installed sizes beside the archive in a .sizes.json file and checks the 1 GB limit. The kit reads committed HEAD from Git and verifies each archive entry, including the public fallback effect. Record the file count and SHA-256 printed by the builder with your test revision. It ignores uncommitted changes and local audio. Keep developer ZIPs outside the client until you explicitly choose to test.

For the [SpotiFight Studio](tools/SpotiFight/README.md) checks, install Python 3.10 or newer, Tk, FFmpeg and ffprobe. Tests generate disposable fixtures. Keep personal music and the generated index outside the checkout.

Record client build, commit, mode, faction and combat state for field evidence. Do not send test messages to unsuspecting players. Never include character names, profile dumps or private audio. Use the [field protocol](docs/validation.md).

## Browser verification

Use Node.js 22 or newer and a current Chrome or Edge installation. The test dependency is pinned in the lockfile. No separate browser download is required if a supported browser is already installed. Windows defaults to Edge and other systems to Chrome. To select Edge elsewhere, set `PF_BROWSER` to `msedge`. To select Chrome on Windows use `chrome`.

```sh
npm ci --ignore-scripts
node tools/music-controls.cjs --check
npm run build
npm run check
npm test
node storyboard/build.cjs --web
node tests/storyboard.cjs --web
node tests/phone-routes.cjs
node tests/dialweb.cjs
node tests/dispatch.cjs
node tests/city.cjs
node tests/phone-social.cjs
node tests/direction.cjs
node tests/identities.cjs
node tests/ipeel.cjs
node tests/launchers.cjs
node tests/timepiece.cjs
node tests/feedback.cjs
node tests/cheers.cjs
node tests/romance.cjs
node tests/partner-albums.cjs
node tests/standing.cjs
node tests/tablet.cjs
node tests/glance.cjs
node tests/pocket.cjs
node tests/camera.cjs
node tests/heart-copy.cjs
node tests/wartalk.cjs
node tests/music-engine.cjs
node tests/music.cjs
node tests/stories.cjs
node tests/plays.cjs
node tests/phones.cjs
node tests/handsets.cjs
node tests/quiet.cjs
```

The first two tests cover the original map. The handset checks cover both builds and shared dialogue data, including iPeel startup and unlock, the migration plan, the 128 name studies, the studio, the two call routes, Match, launchers, Clock, sound feedback, private K.O. texts, end-of-match messages, the partner albums, editable voices, Factions, KekTok, SpotiFight, camera recovery, the signal indicator and the tablet. The final four protect the archived studies. The first test opens a file. The second uses a short-lived loopback server. The builds stay separate under `dist/offline` and `dist/web`. Generated files under `storyboard/dist` stay out of Git. The [workflow](.github/workflows/storyboard.yml) runs both modes before publishing the web output on the default branch.

## Source and guide review

- With Sharp 0.35.5 available on `NODE_PATH`, run `node tools/stats-art.cjs --check` for the 16 PvP Stats textures, `node tools/pvp-mark.cjs --check` for the launcher and `node tools/news/forever.cjs --check` for the ten story illustrations. The [Lua tile check](tests/pvpmark.lua) exercises the phone route separately. Keep generated and private files out of the kit.
- The [wiki load order](docs/wiki/Architecture.md#load-order) must match the manifest exactly. Keep local translations in their owning modules. Check all twelve locale selections, the outgoing call language, two themes, reduced motion and keyboard focus. Leave imported text, player names and media tags alone.
- Run the [edition checks](tools/news/build.py) with the approved input only. Review attribution and dates against primary sources before changing the paper. A format check cannot verify an article. Keep local articles and both personal libraries outside the shared build.
- For screenshots, run the actual frame code under synthetic inputs. Record the source revision, example, language, theme and fallback assets. Caption the result as offline. Point to a full-size still for any animation. Verify small and desktop widths and follow enlarged images. Review sibling links and wiki media against [the wiki publisher](tools/README.md). Publication is separate.
- [Release review](docs/wiki/Release-and-Credits.md) covers the 868-file, 69-module test target. The packager reads committed HEAD. Never use a ZIP built from an older commit to qualify local changes. The 804-file build and the last 868-file test both say Apps 2. Keep the Apps 4 manifest and Core version in sync. Check that all 16 textures in `Media/Stats/` and ten added illustrations in `Media/News/` come from the intended revision. See [what changed under the same version](docs/HISTORY.md#same-label-different-phone).

## Review expectations

Use short sentences or a keyboard hyphen in callouts and project text. The repository check also catches encoded em dashes.

1. Use a focused branch and a draft pull request. Link the issue. Explain how to reproduce the original problem and what changed.
2. For a visible change, include before/after evidence at full and compact size. Exercise both factions, reduced motion and keyboard navigation. Keep samples synthetic.
3. Keep player text, media rights and [delivery boundaries](docs/validation.md) intact. Describe missing data honestly. Browser checks can never establish live combat behavior.
4. Update the owning guide under [docs/wiki](docs/wiki) and the [decision log](docs/decisions.md) when behavior changes. Record what remains untested. Maintainers publish the guide from a reviewed revision using [the wiki tool](tools/README.md).

Contributions must be yours to share. Read the [media and permissions notice](NOTICE.md) before adding assets or distributing anything.
