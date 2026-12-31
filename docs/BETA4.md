# First impressions

The phone rang. Nobody saw why. [The first welcome in beta 3](https://github.com/LML-Studio/iPeel/issues/81) was easy to miss, especially with the phone tucked away. This pass gives the incoming text the top of the screen. The clock moved into the status strip. Tel'Abim Mobile has stopped texting you to let you know you have a phone.

## One message, three states

<a href="media/native/home.png"><img src="media/native/home.png" width="240" alt="First message with portrait, pink edge and a red one on Messages"></a>
<a href="media/native/read.png"><img src="media/native/read.png" width="240" alt="The message stays, loses its accent and can be reopened"></a>
<a href="media/native/heat.png"><img src="media/native/heat.png" width="240" alt="A new message above an earlier read card, with ten K.O.s this life"></a>

These are offline renders of the Lua layouts with fictional examples. Text, blending and scale can differ in Forever.

1. **Arrival.** The first hello waits until Home is open and safe. A pink outline, a portrait and a short pulse introduce the fictional sender. The number on Messages counts unread incoming texts. A card can be read with sound off or with less motion. Nothing opens automatically.
2. **Read.** Open the card. The conversation shows the message you tapped. Return Home. The count falls, the accent fades and the preview stays in place. If you have two recent alerts, the newest is first. Reading one guide card does not silently read an unseen tip.
3. **Dismiss.** Swipe the preview left or tap its small x. The conversation survives. A dismissed introduction stays out of the preview list. Choosing a portrait replaces the introduction with a personal welcome.

![The small phone with one unread message beside the clock](media/native/docked.png)

The launcher pages keep the same Messages count. The short phone puts the number beside the clock because the app icons are below the fold. Hold the power key for three seconds to turn the phone off. That hides the device. It is different from docking.

## What the phone remembers

The phone keeps up to 30 recent alerts for the session and shows at most two. Incoming whispers get a generic preview. No whisper text or contact is written to the new saved fields. Sending your own message does not increase the count. A Match alert leads to Match. It does not add a text to Messages.

The existing local guide saves read and dismissed flags on its own cards. On upgrade, an unanswered beta 3 hello can reappear once as unread, silently. New arrivals in a live battleground take priority over tutorial cards. Existing conversation limits, privacy controls, audio preferences and custom portraits stay in place. See [the original welcome and photo rules](BETA3.md).

## Heat with a short memory

The large number is the match total. The smaller line and five segments track this life. At five finishing blows the meter fills and the rail catches fire. By ten, the flame reaches full intensity. A death cools the meter and keeps the match total. Reduced motion and docking preserve the signal without continuous flame animation. No match or history is generated for the illustration in the game.

## The tablet has a home button

[![PvP overview with the cable behind the panel and earbuds resting on the top bezel](media/native/tablet-overview.png)](media/native/tablet-overview.png)

The fingerprint returns to the phone app that opened the report. In compact mode it minimizes the report. The side keys, lead and earbuds are decorative. The cable never claims a click outside the tablet. The browser uses a simpler frame on small screens. The five views, filters, projection rules and source labels stay available. An unavailable measurement remains unknown until the client supplies enough data. [How to read the report](wiki/Queue.md).

## A new peel

Look for the [gold banana crescent](media/phone/ipeel-gold.png) beside iPeel in the AddOns list and on the minimap launcher. Try [Power on in the browser](https://lml-studio.github.io/iPeel/phone/#ipeel) to see it in gold on black. Then choose **View back** to see the dark stamp on the case. Your launcher preferences carry over. If SMBHUD is active, use `/ipeel` to open the phone.

## Verify the change

Use [the field checklist](PLAYTEST.md) and the [source and test map](PARITY.md). The [browser phone](https://lml-studio.github.io/iPeel/phone/) uses samples. For native observations, record the build, mode, UI scale, sound and motion choices and the action that led to the result in [the Forever review](https://github.com/LML-Studio/iPeel/issues/53). Omit personal conversations, character names and screenshots containing them.
