# Contributing to Pingfist

Start with the [first call](docs/wiki/First-Call.md). A useful observation names the map, faction, selected objective, gesture, expected text and actual result. For a new proposal, describe the decision it helps a player make during combat.

## Where feedback belongs

- [Discussions](https://github.com/LML-Studio/Pingfist/discussions) for design tradeoffs and questions.
- [Issues](https://github.com/LML-Studio/Pingfist/issues/new/choose) for reproducible preview defects and sanitized evidence. Search existing work before opening a duplicate.
- [Private reporting](SECURITY.md) for vulnerabilities or sensitive material.

## Local verification

Use Node.js 22 or newer and a current Chrome or Edge installation. The test dependency is pinned in the lockfile. No separate browser download is required if a supported browser is already installed. Windows defaults to Edge and other systems to Chrome. To select Edge elsewhere, set `PF_BROWSER` to `msedge`. To select Chrome on Windows use `chrome`.

```sh
npm ci --ignore-scripts
npm run build
npm run check
npm test
node storyboard/build.cjs --web
node tests/storyboard.cjs --web
```

The first test opens a file. The second uses a short-lived loopback server. The builds stay separate under `dist/offline` and `dist/web`. Generated files under `storyboard/dist` stay out of Git. The [workflow](.github/workflows/storyboard.yml) runs both modes before publishing the web output on the default branch.

## Review expectations

1. Use a focused branch and a draft pull request. Link the issue. Explain how to reproduce the original problem and what changed.
2. For a visible change, include before/after evidence at full and compact size. Exercise both factions, reduced motion and keyboard navigation. Keep samples synthetic.
3. Keep player text, media rights and [delivery boundaries](docs/validation.md) intact. Describe missing data honestly. Browser checks can never establish live combat behavior.
4. Update the owning guide under [docs/wiki](docs/wiki) and the [decision log](docs/decisions.md) when behavior changes. Record what remains untested. Maintainers publish the guide from a reviewed revision using [the wiki tool](tools/README.md).

Contributions must be yours to share. Read the [media and permissions notice](NOTICE.md) before adding assets or distributing anything.
