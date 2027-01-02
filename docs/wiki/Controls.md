# Controls and chat

**The in-game phone is live.** A valid final choice can send to other players. For a private rehearsal, use the [browser phone or compact exercise](First-Call.md). Keep Match hidden during solo testing.

## Three ways in

- **Minimap**. Left-click the iPeel launcher to toggle the device, right-click for settings. A collector may own placement. While SMBHUD is active, check its drawer or use a different entry point.
- **Native menus**. Esc → AddOns controls activation. Esc → Options → AddOns → iPeel provides Open, Settings, recovery, launcher visibility and the view selector.
- **Keyboard**. Assign **Toggle iPeel** in Key Bindings. No key is assigned by default. Try `/ipeelui` if another add-on owns `/ipeel`. Existing `/pingfist` and `/pingfistui` aliases work when unclaimed.

## Command card

| Command | Action |
| --- | --- |
| `/ipeel` | Dock or wake the phone |
| `/ipeel phone` or `/ipeel compact` | Select the default phone or the earlier panel |
| `/ipeel call` or `/ipeel map` | Open a [tactical route](Battlegrounds.md) in a supported field. In town **Call** offers **Call a taxi** and **Team calls**. **Map** can start a [driver search](Street-Map.md) outside instances. |
| `/ipeel messages` | Open the phone inbox. In compact mode this opens the template editor. |
| `/ipeel match` or `/ipeel contacts` | Browse the corresponding phone app |
| `/ipeel partner` | Choose a portrait and [reply to a fictional partner](Messages.md) |
| `/ipeel apps` | Open the eight-tile folder for [BonkBay](BonkBay.md), [ClamCents](ClamCents.md), [Daily Crit](Daily-Crit.md), [Guard Radio](Guard-Radio.md) and [four other apps](Media.md#apps) in phone mode |
| `/ipeel radio` | Open the private [Guard Radio police scanner](Guard-Radio.md) in phone mode |
| `/ipeel bonkbay` or `/ipeel craft` | Find a crafter or manage your [BonkBay stall](BonkBay.md) |
| `/ipeel clamcents` or `/ipeel bank` | Check your [ClamCents wallet](ClamCents.md) |
| `/ipeel dailycrit` or `/ipeel news` | Read [The Daily Crit](Daily-Crit.md) in phone mode. Compact mode keeps its earlier `news` command. |
| `/ipeel taxi` or `/taxi` | Choose [Need a ride? or Offer a ride](Taxi-and-DoughDash.md). The older `/ipeel soulber` and `/soulber` aliases remain available where free. |
| `/ipeel taxi drive` or `/ipeel taxi track` | Check your station or follow a booking. Use `/ipeel taxi network` to check the connection. |
| `/ipeel doughdash`, `/ipeel doughdash settings` or `/ipeel doughdash kitchen` | [Order provisions or open a mage kitchen](Taxi-and-DoughDash.md#doughdash) |
| `/ipeel media` or `/ipeel kektok` | Open Apps or go straight to [KekTok](Media.md). The old `/ipeel wartalk` command still works |
| `/ipeel music` | Open [SpotiFight](SpotiFight.md). The alias `/ipeel spotifight` works too. Use **Automatic music** in Library to turn it on or off. |
| `/ipeel clock` | Open the [timer, stopwatch and alarms](Arcade-and-Layout.md#local-tools) |
| `/ipeel camera` or `/ipeel photos` | Open [Camera or Photos](Media.md#camera). Opening Camera takes no shot. |
| `/ipeel equestfax` or `/ipeel factions` | Open the [Faction Credit Report](EQuestFax.md) or reach Battlegrounds for PvP forecasts |
| `/ipeel stats` | Open [PvP Stats](Queue.md) |
| `/ipeel fieldcheck` | Arm, stop or read one optional local match check in phone mode |
| `/ipeel coverage` | Inspect personal K.O. counters privately |
| `/ipeel settings` or `/ipeel config` | Open the phone Settings app or the advanced configuration panel |
| `/ipeel unlock` or `/ipeel lock` | Move the interface or restore tactical input |
| `/ipeel reset` or `/ipeel icon` | Reset panel placement, sizes, opacity and lock, or toggle launcher visibility. To reset the phone too, switch to `/ipeel phone` outside combat first. |
| `/ipeel test AB` | Compact practice only. WSG, DS and AV select other fields. |
| `/ipeel stats demo` | Compact report rehearsal only |

For keyboard review, bind **Next phone control**, **Previous phone control**, **Activate selected control** and **Back or dock**. The highlight expires after eight seconds. **PvP Stats or next report tab** opens the summary from the dock or moves through all five tablet tabs. In phone mode, **Open Map** and the older `/ipeel index` command go straight to Map. Outside instances this can start a [real search for drivers](Street-Map.md). Keyboard navigation stops during combat or text entry.

## Who hears a call?

Each Call shortcut has a native icon and a short caption. Hover to read the full message and its destination. In town, **Next phone control** and **Previous phone control** preview the line at the bottom. Activating the selection can send immediately. In a battleground, the tooltip reads the commands already prepared on the key. Their aliases can differ by client language.

| Live action | Intended route |
| --- | --- |
| Call, left click on a site | A native battleground macro, such as `/bg Incoming Farm` |
| Call → Team calls, outside a battleground | Left-click one of 24 shortcuts for the indicated group. Instance chat takes priority over raid, then party. A solo player can inspect the phrases. Right-click sends nothing. |
| Call → Team, in a supported battleground | The twelve support icons use the field keys. Left sends to battleground chat, right requests a raid warning on the native deck. WoW checks permission. |
| Call, right click on a site | The same call via `/rw`. WoW checks raid warning permissions. |
| Call → Map | Click a pin for the same immediate warning or carrier report. |
| Call → # beside a site | Pick a count to send the configured message. The number is the final click. |
| Call → Help, Clear, Attack or Defend | Choose one site. Left requests battleground chat, right requests a raid warning. |
| Battleground Map app, outside Call | Use the illustrated chart to explore or pick a location first. Its tactical menu uses the original group routing. |
| Left side **+** or **-** on the phone | [WoW Music only](SpotiFight.md#shared-volume), including while docked. No chat or team alert. |
| Heal or Dispel in compact mode | Local Say. Speech bubbles depend on recipient settings. |
| Check ClamCents or read Daily Crit | Local. Coin history can identify characters on this account. Keep it private. |
| Join the BonkBay market | Members of the temporary `iPeelBonkBay` channel can see your character name and discovery requests. [Leave market](BonkBay.md#choose-who-hears-you) stops local activity. |
| Ask a group or open a stall in BonkBay | By default, eligible party or raid members with compatible phones can exchange offers. Orders and replies go to the selected peer. [What leaves the phone](BonkBay.md) |
| Login, UI reload, Taxi, outdoor Map or DoughDash | By default, the [early search](Taxi-and-DoughDash.md#the-first-search) can ask for real offers on add-on channels. Set **Check rides and mages at login** in `/ipeel taxi network` for future sessions. `/ipeel taxi legacy` controls shared offers separately. Read [what you share](Taxi-and-DoughDash.md#what-you-share) before searching, ordering or listing a service. |
| Read EQuestFax, dismiss an alert, change a template or trigger a K.O. effect | Private interface |

**During combat, open Call from the phone dock.** The native keys are prepared on battleground entry. The layout lock does not gate a call. Joining during combat can delay setup until combat ends. In Warsong, report an enemy carrier position or open Protect for team orders. Back, Home and the side power key take the keys off screen. Reopening Call starts on locations again.

**Call → Farm** sends immediately. To include an estimate, tap **#** beside Farm instead and choose a [group](../media/apps/blacksmith-count.png). **1** has its own key. The next one sends **2-3**. The separate Map app keeps its own **INC #** order. Native macro keys have no iPeel cooldown. WoW controls chat permissions and throttling. A blocked request is never replayed.

The native keys send chat only. The phone’s team alerts use the optional `Pingfist1` logged add-on relay. Both players need an eligible group, phase, interface state and compatible settings. The relay can include custom wording. Check ordinary chat and the recipient's alert separately. Practice, Heal and Dispel stay outside this relay.

## Match and Contacts

**Looking for a fictional date?** [Open your Sweetheart thread](Messages.md). Match and Contacts reach real people.

Open Contacts even while Match is hidden. Each readable roster can load separately. Discovery and live actions still need enough information to verify the intended character and destination. See the capability label in Field check if something is missing.

**Discovery begins hidden each login.** Edit **My profile** and save your short PvP note for this session. The limit is 84 characters or 137 UTF-8 bytes, whichever comes first. Accented letters can use more than one byte. **Turn on Match** shares your character name, class, level, race and appearance when readable, field preference, group status and note through logged add-on messages with your guild and current group, including battleground allies. Others listening to the prefix can read these profiles. Avoid private information. Profiles refresh every 40 seconds while enabled and can remain visible remotely for 95 seconds. Docking can leave discovery on. Tap **Sharing · Manage** or **My profile**, then **Hide my profile** to stop.

- Browse the same realm and faction, even in a full party. Select **Priests** to narrow the deck. Swipe left to pass, right to like, or use the buttons. Review skipped cards after reaching the end.
- Swipe the picture or tap its sides to browse three local illustrations. Tap the bio to read more, or swipe it left to pass and right to like. Tap a thumbnail in the expanded album to return to that picture. An older or long profile can show three class scenes. [See an offline profile](../media/heart/album.png). The illustrated sponsor tickets are local jokes. They have no links or purchase buttons.
- Your like goes directly to the other add-on. Only mutual interest opens a Match conversation. The four phrases and the **Send** button request real WoW whispers. Sending a message never invites a player.
- Choose **Save name** to keep a mutual contact on this character. Up to 40 entries store only the character name, region and realm ID. Re-establish mutual interest after login. **Forget match** asks for a second tap and removes the saved entry. **Hide my profile** clears session matches and likes. Saved names remain available in Contacts.
- **Battle.net**, **WoW**, **Guild** and **Match** have separate lists. The Battle.net view uses available Forever characters. **Share profile** offers your card directly to a known contact. An incoming offer leaves it to the other player to Like or Share. Older versions can reply automatically. Stars, drafts and open conversations reset on reload. Scroll up in an active conversation to read older messages. New arrivals keep your place while that line is still available.
- Direct cards expire after 95 seconds. A fresh offer after expiry requires new mutual interest. When the chat shows less than 45 seconds left, tap **Share profile** to request a refresh. The other player must answer with **Share profile**. A fresh roster check still applies.
- Check the group count and held seats before you invite. The count reflects your party, and a hold represents a request awaiting a response. Two likes alone do not fill a seat.
- **Invite** checks the current source, presence, realm, group authority and free seats. In combat, instance groups, raids or uncertain states, check the native party UI. iPeel holds a place locally for up to 35 seconds after a request. **Release hold** frees the local place only. It cannot revoke a Blizzard invitation or remove a member.

## Language and call wording

In phone mode, open **Settings → More settings → Language** or type `/ipeel language`. Pick a locale for this character or use **Automatic** to follow the client. Save any drafts, then run `/reload` yourself. Reopen Language and compare **Current language** with **Chat templates** before your next live call.

| Interface choice | Default tactical wording |
| --- | --- |
| English (US), French, Spanish (Spain), Russian, German, Simplified Chinese or Korean | The corresponding language |
| Spanish (Mexico) | Spanish (Spain) |
| English (UK), Italian, Portuguese (Brazil) or Traditional Chinese | English (US) |

[English picker](../media/one/language-en.png) · [French picker](../media/one/language.png) · [SpotiFight in French](../media/apps/fr-music.png) · Offline examples

These are 12 regional choices with seven sets of tactical templates. Some labels, fictional dialogue and jokes can remain in English. A missing client font can also force English. Names, personal text and music metadata keep their original wording. Custom calls stay with their character and template language. Choices sharing a template language use the same saved wording.

## Customize tactical text

Open **Settings → Call wording** for the shared call templates. Review the [local history policy](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA2.md#who-actually-sent-that) before including private details. Keep each required token exactly once. For example, an incoming warning can use `{site} - {count} incoming!`. The carrier position uses `{position}`. Expanded text must fit in 255 UTF-8 bytes. Commands, markup, hidden controls and unknown fields are rejected. Save the text and begin a fresh call. The editor itself never sends.

[Practice](First-Call.md) · [Field actions](Battlegrounds.md) · [Layout](Arcade-and-Layout.md)
