> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](../../docs/HANDOFF.md) for current behavior.

# iPeel · Device specification

[Run the sequence](https://lml-studio.github.io/iPeel/phone/#ipeel) · [Interactive build plan](https://lml-studio.github.io/iPeel/phone/#build) · [Native requirements](../../docs/IPEEL-MIGRATION.md) · [Brand history](../../docs/WORLD-NAMES.md)

**Tel'Abim Mobile** makes **iPeel** in the fiction of this design. Keep the maker secondary. Use the same [banana handset](mark.svg) at startup, on the back and in the launcher. The [native beta](../../iPeel/iPeel.toc) and [browser study](../../storyboard/phone) share this identity.

| Power on | Unlock |
| --- | --- |
| ![Startup](../../docs/media/phone/tour-boot.jpg) | ![Lock screen](../../docs/media/phone/tour-unlock.jpg) |
| **Home** | **Rear shell** |
| ![Home](../../docs/media/phone/tour-home.jpg) | ![Back](../../docs/media/phone/tour-back.jpg) |

[Watch the silent 14-second storyboard capture](../../docs/media/phone/ipeel-preview.mp4). The recording shows the full startup, unlock, back cover and a simulated three-enemy report at Blacksmith.

## Reproduce the sequence

1. A plain visit shows the mark on black and reaches Home automatically. Direct routes skip the intro. A player who requests reduced motion goes straight to Home on a normal visit.
2. **Power on** and the dedicated [intro link](https://lml-studio.github.io/iPeel/phone/#ipeel) demonstrate the two-stage version. Bring up the gold silhouette over 1.85 s, run the decorative 168 × 6 progress track for 2.18 s and transition at 2.45 s. Tapping advances to the lock screen. An explicit reduced-motion replay uses a still frame for 1.1 s. Escape exits the preview. A progress track is decorative and must never stand in for real game readiness.
3. Show the maker at the top of a yellow gradient. Follow the primary pointer vertically and turn the bottom corner upward. Release above 20% of actual display height with more vertical than lateral travel to unlock. A movement under eight screen pixels is a tap. Any other short drag or cancelled pointer returns the sheet. Enter and Space also unlock. The 300 ms lift keeps its input target until the release clears. No tap may fall through to an app. Keep all actions usable without motion.
4. Use **View back** for the dual cameras, maker signature and reversed side keys. Tap or press Escape to return. The study changes the view only. A short power press docks or wakes the device without a new boot. Holding three seconds powers down. The simulated launcher and the typed commands `/ipeel` or `/pingfist` bring it back. In the installed game keep using `/pingfist`.
5. Test while an alarm is due, while holding an input and after changing the map. Do not block a native invitation or run a mandatory unlock in combat. Keep the opening optional before native rollout.

## Dimensions and textures

Use [screen.css](../../storyboard/phone/screen.css) for reference geometry and [device.css](../../storyboard/phone/device.css) for materials. The 430 × 820 reference body has a 15-unit lip and 400 × 790 display. Body and glass corner radii are 65 and 51. The three side keys sit outside the display. Keep their hit areas within screen bounds after scaling. The status bar and dock stay on Home and every add-on page. Inside apps, a chevron replaces the extra dock and navigation buttons. The status lock controls independent docked and open sizing.

| Asset | Usage |
| --- | --- |
| [Source SVG](mark.svg) | Master silhouette with a 100-unit view box. The lock screen uses a 144-unit dark stamp. The startup mark is 112 units in gold. |
| [64 px alpha mask](Peel64.tga) | Candidate small launcher texture. Test the shape between 16 and 32 logical pixels. |
| [256 px alpha mask](Peel256.tga) | Candidate startup and back stamp. Tint with gold `#FFDF58` on black or ink `#261703` on yellow. |

Use `node tools/ipeel-art.cjs` from the repository root to regenerate the masks in this design folder. It checks the SVG path against [the browser mark](../../storyboard/phone/world.js), samples it at four times the output size and writes uncompressed 32-bit BGRA with a bottom-left origin. The textures contain white with straight alpha so the client can tint them. Check orientation, silhouette, edge fringing, missing textures, memory and scale in Forever before including either in a game package. No alpha asset is replaced.

## Native handoff

[Build plan](https://lml-studio.github.io/iPeel/phone/#build) links each feature to a browser example and three checks. The browser trials use fictional data. Keep match state, calls, timing, alert routing and storage separate from device presentation. Follow the [first private milestone](../../docs/IPEEL-MIGRATION.md#first-playable-build) before exposing any chat or party operation.

![Arathi example](../../docs/media/phone/tour-build.jpg)
