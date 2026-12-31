# iPeel · Device specification

[Run the sequence](https://lml-studio.github.io/iPeel/phone/#ipeel) · [Interactive build plan](https://lml-studio.github.io/iPeel/phone/#build) · [Native requirements](../../docs/IPEEL-MIGRATION.md) · [Brand history](../../docs/WORLD-NAMES.md)

**iPeel** is the phone. **Tel'Abim Mobile** is its fictional maker. The selected design, **01**, pairs the name with a broad banana crescent. Keep the short stem and the open cut through the peel visible at every size.

[![The gold iPeel with the crescent on its case and beside its name](../../docs/media/phone/ipeel-gold.png)](../../docs/media/phone/ipeel-gold.png)

Use the [wordmark for dark backgrounds](wordmark-dark.svg) or the [wordmark for light backgrounds](wordmark-light.svg). Both include the lettering as paths. The [gold symbol](symbol.svg) and [single-color mark](mark.svg) share the same three paths.

[Explore the 30 design studies](https://lml-studio.github.io/iPeel/signatures.html) or open [the self-contained gallery](signatures.html) offline. It starts on 01. The other designs remain available for comparison. The gallery stays outside the add-on package.

## Earlier browser tour

The captures below preserve the earlier artwork. Open the [interactive phone](https://lml-studio.github.io/iPeel/phone/#ipeel) to see the current mark. See the [beta handoff](../../docs/HANDOFF.md) for Forever behavior.

| Power on | Unlock |
| --- | --- |
| ![Startup](../../docs/media/phone/tour-boot.jpg) | ![Lock screen](../../docs/media/phone/tour-unlock.jpg) |
| **Home** | **Rear shell** |
| ![Home](../../docs/media/phone/tour-home.jpg) | ![Back](../../docs/media/phone/tour-back.jpg) |

[Watch the silent 14-second storyboard capture](../../docs/media/phone/ipeel-preview.mp4). The recording shows the full startup, unlock, back cover and a simulated three-enemy report at Blacksmith.

## Reproduce the browser sequence

1. A plain visit shows the mark on black and reaches Home automatically. Direct routes skip the intro. A player who requests reduced motion goes straight to Home on a normal visit.
2. **Power on** and the dedicated [intro link](https://lml-studio.github.io/iPeel/phone/#ipeel) demonstrate the two-stage version. Bring up the gold silhouette over 1.85 s, run the decorative 168 × 6 progress track for 2.18 s and transition at 2.45 s. Tapping advances to the lock screen. An explicit reduced-motion replay uses a still frame for 1.1 s. Escape exits the preview. A progress track is decorative and must never stand in for real game readiness.
3. Show the maker at the top of a yellow gradient. Follow the primary pointer vertically and turn the bottom corner upward. Release above 20% of actual display height with more vertical than lateral travel to unlock. A movement under eight screen pixels is a tap. Any other short drag or cancelled pointer returns the sheet. Enter and Space also unlock. The 300 ms lift keeps its input target until the release clears. No tap may fall through to an app. Keep all actions usable without motion.
4. Use **View back** for the dual cameras, maker signature and reversed side keys. Tap or press Escape to return. The study changes the view only. A short power press docks or wakes the device without a new boot. Holding three seconds powers down. The simulated launcher and the typed commands `/ipeel` or `/pingfist` bring it back. In Forever, use `/ipeel`.
5. Test while an alarm is due, while holding an input and after changing the map. Do not block a native invitation or run a mandatory unlock in combat. Keep the opening optional before native rollout.

## Dimensions and textures

Use [screen.css](../../storyboard/phone/screen.css) for reference geometry and [device.css](../../storyboard/phone/device.css) for materials. The 430 × 820 reference body has a 15-unit lip and 400 × 790 display. Body and glass corner radii are 65 and 51. The three side keys sit outside the display. Keep their hit areas within screen bounds after scaling. The status bar and dock stay on Home and every add-on page. Inside apps, a chevron replaces the extra dock and navigation buttons. The status lock controls independent docked and open sizing.

| Asset | Usage |
| --- | --- |
| [Source SVG](mark.svg) | The [browser mark](../../storyboard/phone/world.js) uses a 100-unit view box. The lock screen uses a 144-unit dark stamp. The startup mark is 112 units in gold. |
| [64 px](Peel64.tga) and [256 px](Peel256.tga) white masks | The [phone](../../iPeel/Phone.lua) tints the larger mask for startup and unlock. The [tablet](../../iPeel/Dashboard.lua) uses it for the report header. |
| [Key.tga](../../iPeel/Media/Phone/Key.tga) and [Logo.tga](../../iPeel/Media/Logo.tga) | Color icons at 64 px. The [launcher](../../iPeel/Integration.lua) and [AddOns list](../../iPeel/iPeel.toc) use Key. Compact views use Logo. |
| [Back.tga](../../iPeel/Media/Phone/Back.tga) | The rear case includes the dark crescent in its 512 × 1024 texture. **View back** hides the separate startup mask. |

Run [`node tools/ipeel-art.cjs`](../../tools/ipeel-art.cjs) from the repository root. It compares all three symbol paths, samples at four times the final size and writes uncompressed 32-bit BGRA with a bottom-left origin. Both white masks go here and in [Media/Phone](../../iPeel/Media/Phone). The same run exports the two color icons above.

For the rear case, rebuild the [offline phone](../../storyboard/README.md) with `npm run build`, then run [`node tools/phone-media.cjs --back-only`](../../tools/phone-media.cjs) with FFmpeg available. This captures the current browser case and writes only `Back.tga`.

In Forever, check the cut at 16 to 32 logical pixels, then inspect orientation and edge blending at startup and on the lock screen. [Native review remains open](https://github.com/LML-Studio/iPeel/issues/53).

## Native handoff

[Build plan](https://lml-studio.github.io/iPeel/phone/#build) links each feature to a browser example and three checks. The browser trials use fictional data. Keep match state, calls, timing, alert routing and storage separate from device presentation. Follow the [first private milestone](../../docs/IPEEL-MIGRATION.md#first-playable-build) before exposing any chat or party operation.

![Arathi example](../../docs/media/phone/tour-build.jpg)
