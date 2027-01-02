# The Daily Crit

The paper has three desks. One checks sources, one promoted a sheep to raid leader and one just put your face on a wanted poster. Luckily, the artist drew a question mark.

Open **Apps → Daily Crit** or type `/ipeel dailycrit` in phone mode. With a recorded battleground, the latest result leads **Crime News**, the third tab. Otherwise you start on **WoW Forever**. The paper works offline and sends nothing to other players.

[![The Daily Crit in dark mode with three WoW Forever headlines, their publishers and dates](../media/city/news.png)](../media/city/news.png)

## Read a story between pulls

1. Pick **WoW Forever**. The date beside **Offline edition** shows when the paper was checked. In the [light theme](../media/city/news-light.png), find the same pot of chili as in the dark edition above.
2. Open [Chili loses its spell power kick](../media/city/news-story.png). Wowhead published the source on **2026-12-22**. This is the story date. Later changes may affect the advice.
3. Tap [Larger text](../media/city/news-large.png). The picture makes room for larger print. Choose **With art** to bring it back. This choice lasts through other articles in the same session.
4. Scroll with the wheel or drag vertically across a headline or article. Release after dragging to stop without opening a story. The phone's Previous, Next and Use bindings select and activate controls. Long stories also have **Up** and **Down** buttons.
5. **Next** inside a story opens the following article and wraps at the end. **Headlines** or Back returns to your place in the list. If you followed Next, the current headline comes into view. **Read** marks last until a UI reload.
6. Tap **Tavern Talk** to [check the humor desk](../media/city/satire.png). Read the new gate, forge and harbor stories, then scroll down to [Sheep passes ready check](../media/city/satire-story.png). The sheep has no authority over your loot. Switch back to **WoW Forever** to pick up where you left off. Back from the index returns to Apps and resets scroll positions.

## Why am I wanted?

**Crime News** opens five case files. The most recent recorded match comes first across Warsong Gulch, Arathi Basin, Darkspear Islands and Alterac Valley. A character with two recorded matches gets two reports and three **Fiction** stories about invented characters. With no records, all five are fiction.

The guard's accusations are jokes. The result and figures come from [this character's iPeel history](Queue.md). Only personal killing blows count as KOs. A draw is identified and counts as a loss in PvP Stats. A recorded zero appears as zero. Missing figures stay out of the article. Late corrections can update a report.

The paper reuses saved match history after a reload, session reset or sign-in. It ignores practice games, other characters and lifetime totals. It prints no character names from the match, chat or roster. Keep your screenshots private if you prefer to keep your results to yourself.

## Who printed this?

| Section | How to read it |
| --- | --- |
| **WoW Forever** | Dated summaries with Blizzard or Wowhead credit. The [edition file](https://github.com/LML-Studio/iPeel/blob/main/tools/news/edition/news.json) keeps the original source links for readers outside the game. |
| **Tavern Talk** | [Six original jokes](https://github.com/LML-Studio/iPeel/blob/main/tools/news/edition/satire.json) with their own illustrations and no news byline. |
| **Crime News** | English crime stories with a real match outcome or a **Fiction** label. |
| **My page** | Appears only in an edition built with local contributions. Those articles carry **Unverified**. There is no posting button or message to other players. |

The app uses the phone language when a translation exists. Missing translations fall back to the original text. For a different phone language, follow [Controls](Controls.md). If the paper opens with no stories, check that you installed the complete build. Waiting for a better signal won't bring the press back.

### For editors

Players can read the bundled paper without running anything. Editors can check a public edition from the root of a clean source copy with this read-only command.

```sh
python -B tools/news/build.py --check --public
```

The [edition builder](https://github.com/LML-Studio/iPeel/blob/main/tools/news/build.py) rejects local contributions in public mode. It also checks that `iPeel/Apps/NewsEdition.lua` matches the source articles. It checks formatting and source addresses. A human still needs to check the reporting.

### Print a private page

In a separate, private source copy, save a UTF-8 file such as `tools/news/edition/local/kitchen.json`. Use a nonempty array with a unique ID for each story. Use lowercase letters or digits and separate words with hyphens. Here's a small edition for the guild cook.

```json
[
  {
    "id": "kitchen-spoon",
    "date": "2026-12-18",
    "kind": "local",
    "art": "press",
    "title": "Soup ladle missing after raid",
    "body": [
      "The kitchen has checked both banks and the lost property chest.",
      "Please inspect your off hand."
    ]
  }
]
```

Use a title of up to 42 characters and two or three paragraphs of up to 106 characters each. Keep the text plain and omit links and the `source` field. The entire edition can hold 48 stories, including the two regular sections. From that private copy, build and check the file.

```sh
python -B tools/news/build.py
python -B tools/news/build.py --check
```

The resulting edition shows local stories under **My page** with **Unverified**. Git ignores the local input folder, but the generated Lua file contains the same private words. Keep both out of commits, kits and shared screenshots. Use the [editor tests](https://github.com/LML-Studio/iPeel/blob/main/tests/news_build.py) for more examples.

The screenshots show the earlier two-desk edition in an offline simulation. The current phone uses continuous scrolling and adds Crime News.

[Apps](Media.md) · [Troubleshooting](Troubleshooting.md) · [Field checks](Validation.md) · [Home](Home.md)
