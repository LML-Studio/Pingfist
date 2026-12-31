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

Build [SpotiFight Studio](SpotiFight/README.md) separately from the phone. Use Python 3.10 or newer with Tk, FFmpeg and ffprobe. From the repository root, give the builder a new destination outside the client and the checkout. Each folder in the ZIP has a double-click importer.

```sh
python -B tools/SpotiFight/build_studio.py ../SpotiFight-Studio.zip
python -B -m unittest discover -s tests -p "import_music*.py"
```

Keep the empty public `LocalMusic.lua` index in source. Never commit converted tracks or a private index. The kit verifies all three original demos, the launcher and both empty media indexes. See the [SpotiFight guide](../docs/wiki/SpotiFight.md) for channel behavior and recovery.

The player still uses its original internal route for KekTok. Run `node tools/wartalk-art.cjs --media-only` to refresh the Media folder after a launcher change. The full generator also writes sprite data and scenery. Use `node tools/kektok-art.cjs` for the four films and `node tools/music-icon.cjs --check` for the separate SpotiFight launcher.

[Photo import and recovery](../docs/BETA3.md#private-camera-roll) covers the optional Windows picker and the CLI. Never place desktop tools in AddOns. The Match art pipeline uses the public WebP sheets with `python tools/match-blp.py` and Pillow 12. Keep source sheets and compressed previews together.
