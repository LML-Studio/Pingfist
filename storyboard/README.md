# Interactive storyboard

**[Play in a browser](https://lml-studio.github.io/Pingfist/#AB)** · [First call](../docs/wiki/First-Call.md) · [Controls](../docs/wiki/Controls.md) · [Build and test](../CONTRIBUTING.md)

This is an interactive browser preview of Pingfist for WoW Forever. It needs no login, client files or game connection. The French review tools preserve the original workshop. Tactical messages are in English. Every in-game action and every match is simulated.

## Try it offline

Download the [source archive](https://github.com/LML-Studio/Pingfist/archive/refs/heads/main.zip) and extract it. With Node.js 22 or newer, run this command in the repository root.

```sh
node storyboard/build.cjs
```

Open `storyboard/dist/offline/index.html` in a modern desktop browser. Keep the entire `offline` folder together. Building the preview only uses Node's standard library. No package install or local server is needed. For a static web host use `node storyboard/build.cjs --web` and serve `storyboard/dist/web` over HTTPS. The two outputs stay separate.

## Pick a starting point

| Preview | Try this |
| --- | --- |
| [Farm](https://lml-studio.github.io/Pingfist/#AB) | INC → Renforts 2 → Annoncer. Check for **Farm - 12 incoming, send 2!** |
| [Warsong](https://lml-studio.github.io/Pingfist/#WSG) | Hover ToT, then use each mouse button. Change the simulated flag state. |
| [Darkspear](https://lml-studio.github.io/Pingfist/#DS) | Compare the two bridges with the central crossing. Inspect each flag action. |
| [Alterac](https://lml-studio.github.io/Pingfist/#AV) | Locate Relief Hut. Try a site by its name and by its symbol. |
| [Queues](https://lml-studio.github.io/Pingfist/#queue) | Add four queues, then simulate one invitation. |
| [Design studies](https://lml-studio.github.io/Pingfist/#styles) | Compare study 26 in the small and large formats. |
| [Name archive](https://lml-studio.github.io/Pingfist/#names) | Inspect why the shortlist led to Pingfist. The shortlist is historical. |

Preferences and design notes are local to the browser and origin. File and web copies have separate storage. Keep your exported review private. Do not import untrusted files. No review is automatically posted to GitHub.

The [architecture guide](../docs/wiki/Architecture.md) maps features to source. Report problems with the [preview issue form](https://github.com/LML-Studio/Pingfist/issues/new/choose).
