# Controls and chat

> **Forever alpha.12** · The phone’s last required choice posts one simulated line in Messages. Its Settings editor, counts and shortcuts differ from this in-game guide. [Phone guide](Storyboard.md)

**Check the mode before the message.** PRACTICE / NO CHAT keeps the result inside Pingfist. Closing the board or entering a supported battleground ends the rehearsal. Recheck the mode before every test. In a match, **RETURN TO LIVE MAP** in settings also ends practice. A live click can reach real chat. During preparation right-click the plan to edit or left-click to send it, and confirm the match has started before making ordinary calls. A readable preparation phase takes priority over an expired timer. [Timing checks](https://github.com/LML-Studio/Pingfist/issues/12)

## Three ways in

- **Minimap fist** · Left-click toggles the panel. Right-click opens settings. Drag the free launcher around the rim. A collector can own its placement.
- **Native menus** · Esc → AddOns controls activation. Esc → Options → AddOns → Pingfist offers Open, settings, position recovery and launcher visibility.
- **Keyboard** · Assign **Toggle Pingfist** under Key Bindings. No key is assigned by default. If another add-on owns the command, try `/pingfistui`. If both are occupied, use Options or the binding.

## Team alerts

![Horn and simulated attack call](../media/alpha/Ally.png)

A brief banner names the teammate and repeats the requested call. It fades after 3.5 to 6 seconds. The newest alert takes its place. **Less motion** keeps the text still. Warhorn shares a five-second cooldown with local rally sounds. A silent banner is still readable.

- Right-click the minimap fist or use **Esc → Options → AddOns → Pingfist** to open Settings. **Team alerts** controls both sending and receiving. **Alert test** stays local even when sharing is off.
- Both players need compatible versions, an expanded locked HUD, the same battleground group, an eligible phase and access to logged add-on messages. Delivery of ordinary game chat and receipt of the banner are independent.
- An eligible call can share the actual line, including custom wording. Heal, Dispel, practice, hover and rejected calls never broadcast an alert. There is no automatic reply or resend.

## Command card

| Command | Action |
| --- | --- |
| `/pingfist` | Toggle the board |
| `/pingfist alert` | Preview a team banner locally on the open, locked HUD |
| `/pingfist messages` | Edit a call with a sample preview |
| `/pingfist index` | Select a site without a message. Click the title for the same view. |
| `/pingfist coverage` | Show private match counters for personal K.O. diagnosis |
| `/pingfist opening` | Read or edit a plan for this map and faction |
| `/pingfist pickups` | Enter a local note, or review sieges in Alterac |
| `/pingfist mix` | [Preview effects, mute a sound or change a group level](Arcade-and-Layout.md) |
| `/pingfist config` | Open preferences, stats and practice maps |
| `/pingfist stats` | [Open the character's report](Queue.md) outside a match or invitation |
| `/pingfist stats demo` | Try four queues and log example matches privately |
| `/pingfist guide` · `/pingfist news` | Review onboarding or three update highlights |
| `/pingfist test AB` | Private practice. Substitute WSG, DS or AV. |
| `/pingfist range` | Print the current local measurement method privately |
| `/pingfist ko` | Test the personal effect with the panel locked |
| `/pingfist unlock` · `/pingfist lock` | Enter or leave layout editing |
| `/pingfist reset` | Restore panel positions, sizes and lock |
| `/pingfist icon` | Toggle the minimap preference |

## Optional keyboard controls

Assign keys under Pingfist in the game bindings. Use **Map index**, **Next objective** and **Previous objective** for private navigation. **Preview next action** cycles the available actions, including both carrier reports on Warsong. **Use previewed action** triggers only the current, unchanged preview within eight seconds. A changed site, modified intent or changed Shift state requires a fresh preview. **Cancel preview** clears pending input. **Next report tab** cycles the five main report views.

These extra bindings are inactive during combat lockdown and text entry. They do not capture normal navigation keys or replay a request later. Check the mode before pressing a confirmation key. In an active match this can request real chat.

## Write a call

![Editor with a private Farm preview](../media/alpha/Messages.png)

In **Settings > Customize messages** choose **Objectives > Incoming + help**. A short example is `{site}: send {support} for {count} incoming!`. The sample uses Farm. At a real objective the current location replaces the sample. The 25 editable lines include six objective calls, six Warsong calls, three Darkspear calls, eight map and faction openings and two local support requests.

1. Keep each required token exactly once. Click a token to insert it. `{position}` is used for a carrier location, including the side. Do not translate the token names.
2. Check the private preview. The byte counter reserves room for longer locations and counts. The expanded message must fit in 255 UTF-8 bytes. Use plain text. Commands, chat markup, hidden controls and unrecognized fields are rejected.
3. **Save** or Enter applies the line. **Revert** restores the saved text. **Reset** loads the default for this line. Save to keep it. Drafts last only until reload. A saved edit cancels pending counts and carrier confirmations.
4. Return to **Practice** to check your real selection. The editor changes wording only. It never sends or changes the destination. If a message changes while a button is held, release and click again deliberately.

## Choose the language

![The five editor sections in the seven supported languages, simulated fonts](../media/alpha/Locales.png)

Open [Language](../media/alpha/Languages.png) in Settings and select a language. Use `/reload` outside combat. **Automatic** follows a supported client. English is the source and fallback. Other choices are French, Spanish (also used for Mexico), Russian, German, Simplified Chinese and Korean. These are [WoW locale choices](https://warcraft.wiki.gg/wiki/API%3AGetLocale), selected for this test. They are not a player ranking.

Your choice affects the UI and outgoing defaults together. Saved templates stay separate per language and character. The client still determines native fonts and system messages. When a required font is unavailable for a manual selection, Settings shows **English active** next to the saved choice. In that case the editor saves to the English slot. Use the matching client for that script. Test [native fonts and translated events](https://github.com/LML-Studio/Pingfist/issues/43) before relying on localized observations. Recognition of Warsong system text is limited to known English and French patterns.

## Who hears what?

| Gesture in a match | Intended route |
| --- | --- |
| Objective and carrier requests | Instance chat for an eligible instance group |
| Help or opening | A leader warning only with verified instance leadership, an instance raid and no home group. Otherwise use the eligible instance channel. |
| Portrait Heal and Dispel | Local Say. For example, “Could I get a heal, please?” Speech bubbles depend on recipient settings. |
| K.O., welcome, opening the map or joining a queue | Private interface only |

The upper-right multiplier counts your [personal K.O.s](Arcade-and-Layout.md). A blocked call shows a brief countdown over the meter.

The rolling budget permits **two attempts in five seconds** across maps and actions. An attempted send costs a charge even if the client rejects it. A blocked request is never replayed automatically. Practice has an independent budget. An opening, quick estimate or carrier call can commit immediately.

[Practice](First-Call.md) · [Map actions](Battlegrounds.md) · [Panel editing](Arcade-and-Layout.md) · [Browser keyboard shortcuts](Storyboard.md)
