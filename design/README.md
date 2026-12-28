> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](../docs/HANDOFF.md) for current behavior.

# The design behind Pingfist

**Archive.** The current [phone design](../docs/PHONE.md) is free to change these earlier visual choices. This record explains the compact alpha.

[See the live studies](https://lml-studio.github.io/iPeel/#styles) · [Terrain notebook](history/terrain.fr.md) · [Decisions](../docs/decisions.md)

## A fist, a glance, a call

[![The chosen interface study, Counterattack, with a portrait breaking the frame and angled controls](../docs/media/style-26.png)](../docs/media/style-26.png)

**Study 26, Counterattack.** The portrait anchors the panel. The pressure strip leads the eye to the active commands. Its color describes the situation around the player, even when the selected objective is on the other side of the map. The upper corner now counts personal K.O.s. The two-call limit still applies in the background. Heal and Dispel belong to the portrait because they address players nearby.

The early comparison explored illustration styles. The useful question was how fast a player could read the interface. The next gallery compared 40 working panel studies, including ten neon directions. After a recolor failed the player review, each terrain and the surrounding controls were rebuilt from the chosen panel's geometry. The study is a reference for composition. The [current portrait and map](../docs/media/sent.jpg) show the selected base, its actions and the player's own call. A [teammate's alert](../docs/media/arcade.mp4) gets a separate horn card.

## Review at corner size

1. Compare **Studio** and **Game size** on [Arathi](https://lml-studio.github.io/iPeel/#AB). Identify objectives by silhouette. Compare both factions against the same terrain.
2. Trace the three approaches on each map in the [route viewer](https://lml-studio.github.io/iPeel/#relief). Check the elevation change at the mine, the overhead ledge at the tunnel, the sand crossing and the single northern bridge.
3. In **Game size**, unlock the layout in **Settings** and drag the portrait to the opposite half of the screen. Lock it with the floating padlock. Fold the panel with the chevrons, move the edge tab vertically and restore it. Both states point left on the right half and right on the left half. Check that the map follows the actions without a duplicate footer.
4. Turn sound and movement off. An accepted call, a refusal and an unknown observation still need distinct readable outcomes.

## Follow the revisions

These selected French design records preserve the language of the original reviews. Earlier passes document intermediate ideas. Use the [decision log](../docs/decisions.md) and [validation matrix](../docs/validation.md) for the current scope.

| Record | Design question |
| --- | --- |
| [Terrain history](history/terrain.fr.md) | Which turns, bridges and differences in height matter at a glance? |
| [08 · New composition](history/08.fr.md) | How should the portrait and actions fit together? |
| [09 · Pressure](history/09.fr.md) | Can players tell which observations are local or uncertain? |
| [10 · Warsong](history/10.fr.md) | Can two gestures replace a carrier mode switch? |
| [11 · Feedback](history/11.fr.md) | What deserves an audible or animated response? |
| [12 · Queue](history/12.fr.md) | Can a player understand the time range and sample behind every number? |
| [13 · Identity and simultaneous queues](../CHANGELOG.md) | Which name survived, and what happens when one of four queues pops? |

## Source material

- [Banner composition](cover.html) and [project art](../storyboard/art) support the cover and preview.
- [Sound masters](sound) and [playback cues](../storyboard/audio) support a mix with independent controls. [Listen to the sampler](../docs/media/sound-sampler.mp3).
- [Panel catalog](../storyboard/src/styles.json), [identity shortlist](../storyboard/src/brands.json) and [map records](../storyboard/src/carnet.json) keep the reference data editable.

See [media credits and permissions](../NOTICE.md).
