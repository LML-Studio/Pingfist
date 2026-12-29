# Security and privacy

Review [Match opt-in and photo imports](docs/BETA3.md#three-pictures-zero-uploads). The logged profile can include a race and appearance code. Never attach private textures, camera roll indexes, whispers or unredacted character data to a public report.

The current scope includes the Forever beta, its build tooling and the browser storyboard. Only a deliberate player action in live mode should request a chat message. Report accidental sends, leaks or unsafe execution privately.

Use [Report a vulnerability](https://github.com/LML-Studio/iPeel/security/advisories/new) for a private report. Include the revision or link, client build or browser, reproducible steps, expected behavior and impact. Use synthetic data. Keep sensitive findings out of public issues, discussions, recordings and pull requests.

- Never send credentials, authentication tokens, account identifiers, player names, chat logs, saved game settings or unfiltered exports.
- Review notes and preferences can be stored locally in the browser. Review exports may contain your own words. Only import files you trust.
- The preview does not require game access, a login, a browser extension or an executable download. It cannot send an in-game message.
- During live group calls, Team alerts can share your customized text through the game’s logged instance add-on channel. Disable **Team alerts** in Settings to opt out at both ends. Practice and local warning tests never transmit. Never put sensitive details in a call.
- The receiving panel checks current group membership, phase, battleground, message age, shape and rate. It displays plain text temporarily. A teammate can be mistaken. Treat any alert as a player report.
- External research links open third-party sites. Their content, permissions and data practices are independent.

The maintainer can triage reports privately and coordinate a fix before sharing a sanitized explanation. No response time is guaranteed.
