# Your first call at Farm

**Goal** — Report twelve incoming enemies and request exactly two reinforcements. The two numbers are independent.

## Open the preview

[Open Farm in the browser](https://lml-studio.github.io/Pingfist/#AB) and skip to the gestures below.

### Offline alternative

Download and extract the [repository](https://github.com/LML-Studio/Pingfist) or use a local checkout. With Node.js installed, run this from the repository root.

```sh
node storyboard/build.cjs
```

Open `storyboard/dist/offline/index.html` in a browser. See the [storyboard guide](https://github.com/LML-Studio/Pingfist/blob/main/storyboard/README.md) for build details. No WoW login or game files are required.

## Three gestures

Select **Arathi Basin** at the top. Farm starts selected and allied in a fresh preview.

| Step | Action | What to check |
| --- | --- | --- |
| 1 | Click **INC** on Farm or on its action panel. | The picker names Farm. No call has gone out. |
| 2 | Choose **2** under **Renforts**. | The exact enemy count under **Nombre exact** stays at **12**. |
| 3 | Click **Annoncer**. | The confirmation reads **Farm — 12 incoming, send 2!** |

Prefer a rough estimate? Open **INC** again and choose a range. **Choosing a range commits the call immediately.** Choose any reinforcements first, or hold **Shift** while confirming to request two. Press **Esc** before committing to cancel.

## Try a different count

Start from Farm again with two calls available. Select **Stables** on the map. Open **INC**, choose **1** under **Renforts**, replace **12** with **7** under **Nombre exact**, then confirm with **Annoncer**. Expect **Stables — 7 incoming, send 1!**

This time you changed the site and both numbers. The [comparison protocol](https://github.com/LML-Studio/Pingfist/blob/main/docs/validation.md#can-a-teammate-act-on-the-call) tests whether that extra work pays off.

## Watch the confirmation

The counter shows how many calls remain in a rolling five-second window. After two calls, it shows the time until the oldest call expires. A blocked third attempt never plays back later.

Try **À l’échelle** to judge the controls at corner size. Hover over an action or focus it with **Tab** to inspect the hint without spending a call.

[Try another battleground](Battlegrounds.md) · [Recover a missing control](Troubleshooting.md)
