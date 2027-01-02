# The Daily Crit

The paper has two desks. One checks sources. The other just promoted a sheep to raid leader.

Open **Apps → Daily Crit** or type `/ipeel dailycrit` in phone mode. The title bar says **Offline edition**. The stories and art come with the add-on. Nothing refreshes from the web when you open it, change zones or reload.

[![The Daily Crit in dark mode with three WoW Forever headlines, their publishers and dates](../media/city/news.png)](../media/city/news.png)

## Read a story between pulls

1. Pick **WoW Forever**. The date beside **Offline edition** shows when the paper was checked. In the [light theme](../media/city/news-light.png), find the same pot of chili as in the dark edition above.
2. Open [Chili loses its spell power kick](../media/city/news-story.png). Wowhead published the source on **2026-12-22**. This is the story date. Later changes may affect the advice.
3. Tap [Larger text](../media/city/news-large.png). The picture makes room for larger print. Choose **With art** to bring it back. This choice lasts through other articles in the same session.
4. Use **Next** to read the next article in that section. **1/10** means you're reading the first of ten. After the last one, Next circles back to the first. **Headlines** or the phone's back arrow returns to the page containing the current story. Opened stories stay **Read** until a UI reload.
5. Tap **Troll News** to [check the humor page](../media/city/satire.png). Open [Sheep passes ready check](../media/city/satire-story.png). The sheep has no authority over your loot. Return to the headlines and switch back to **WoW Forever** to pick up on the same page. Going back from the index returns to Apps and resets page positions.

Each page holds up to three headlines. When a section has more, use **Previous** and **Next** on the front page, swipe sideways across a headline or turn the mouse wheel over it. A three-story section fits on one page.

## Who printed this?

| Section | How to read it |
| --- | --- |
| **WoW Forever** | Dated summaries with Blizzard or Wowhead credit. The [edition file](https://github.com/LML-Studio/iPeel/blob/main/tools/news/edition/news.json) keeps the original source links for readers outside the game. |
| **Troll News** | [Three original jokes](https://github.com/LML-Studio/iPeel/blob/main/tools/news/edition/satire.json) with their own illustrations and no news byline. |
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

The illustrations on this page are offline renders of the phone with the bundled edition.

[Apps](Media.md) · [Troubleshooting](Troubleshooting.md) · [Field checks](Validation.md) · [Home](Home.md)
