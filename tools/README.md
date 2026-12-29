# Publishing the field guide

The [source pages](../docs/wiki/Home.md) live alongside the storyboard. GitHub stores the published wiki in a separate repository. A maintainer first reviews and publishes the main revision, then updates a clean copy of the wiki. Use a sibling checkout named `iPeel.wiki`. Inspect the latest wiki changes for edits that must be brought into the source first.

```sh
git -C ../iPeel.wiki pull --ff-only
node tools/wiki.cjs ../iPeel.wiki $(git rev-parse HEAD)
git -C ../iPeel.wiki status --short
git -C ../iPeel.wiki diff
```

The tool checks the remote, revision and working tree. It links sibling guides by wiki URL, pins technical references and the header image to the source commit, and writes the reviewed pages. It never commits, pushes or deletes pages. Inspect added files separately. After an authorized wiki push, compare the published Home, navigation, media and guide links with the source. A site deployment alone does not update the wiki.

## Local tools

[Photo import and recovery](../docs/BETA3.md#private-camera-roll) covers the optional Windows picker and the CLI. Never place desktop tools in AddOns. The Match art pipeline uses the public WebP sheets with `python tools/match-blp.py` and Pillow 12. Keep source sheets and compressed previews together.
