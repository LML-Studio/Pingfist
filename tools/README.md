# Publishing the field guide

The [source pages](../docs/wiki/Home.md) live alongside the storyboard. GitHub stores the published wiki in a separate repository. A maintainer first reviews and publishes the main revision, then updates a clean copy of the wiki. Use a sibling checkout named `Pingfist.wiki`. Inspect the latest wiki changes for edits that must be brought into the source first.

```sh
git -C ../Pingfist.wiki pull --ff-only
node tools/wiki.cjs ../Pingfist.wiki $(git rev-parse HEAD)
git -C ../Pingfist.wiki status --short
git -C ../Pingfist.wiki diff
```

The tool checks the remote, revision and working tree. It links sibling guides by wiki URL, pins technical references and the header image to the source commit, and writes the reviewed pages. It never commits, pushes or deletes pages. Inspect added files separately. After an authorized wiki push, compare the published Home, navigation, media and guide links with the source. A site deployment alone does not update the wiki.
