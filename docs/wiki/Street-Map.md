# One map, two very different emergencies

**Town** · The tank is in Ironforge. The rest of you are in Stranglethorn. Open **Map** and check the cabs.

**Battleground** · The tank is back. So are seven of his friends, on the wrong team. [Open the field guide](Battlegrounds.md).

## Before you open Map

**The phone can ask real players' add-ons for offers as you enter the world.** By default, it checks for rides about five seconds after login or `/reload` and for mages about two seconds later. [Manage the startup check and sharing](Taxi-and-DoughDash.md#the-first-search). Opening **Map** outdoors or **Taxi** can also start a search. For a private tour use the [browser demo](Storyboard.md#between-queues). The examples on this page come from offline Lua screens with fictional listings.

In a supported field, the phone's **Map** button opens the battleground atlas. **Call → Map** is a different control. Those pins can send a tactical line immediately. [Who hears it](Controls.md#who-hears-a-call)

## Find your bearings

1. In phone mode, choose **Map** or type `/ipeel map`. Outside combat in town, you can also tap **Map** on Taxi's opening screen or just below **Find drivers** in **Need a ride?**. Start on **Azeroth**. Choose **Kalimdor** to see the west and Teldrassil, or **Eastern Kingdoms** for the east.
2. Drag to pan. Roll the wheel or use **+** and **-** to zoom. Tap the percentage for the full map. **My location** recenters when your position is readable. If location is unavailable, the atlas still works.
3. Hover over a yellow cab to check the destination, driver and price. A number on the cab means several offers share that patch of screen. Tap to compare. A single cab opens a quote. Either way, check the current terms before making a request.

[![Two cab markers for three offers on the night atlas.](../media/city/world.png)](../media/city/world.png)

[Day view](../media/city/world-light.png) · [Western coast](../media/city/world-west.png) · [Eastern roads](../media/city/world-east.png) · [My location](../media/city/world-local.png)

The day atlas uses light grey city blocks, white side streets, yellow main roads and pale blue water. Green patches mark parks. Dusk keeps the same streets on a dark background. Road colors are part of the illustration. They do not measure traffic or tell you which paths are safe.

In the [browser tour](Storyboard.md#between-queues), switch **Location** to **Town** and wait seven seconds to try both login checks. Open **Taxi → Map**, select a cab and review its fare. **Compare routes** lets you trace a straight line between the two sample locations. You can also right-click a cab to rehearse the WoW world map shortcut. The tour uses fictional locations and fares. It never contacts a driver or mage.

## Cabs on the WoW world map

Open the regular WoW world map in phone mode. Its yellow cabs use the current iPeel and compatible WUber offers. Opening this map or selecting a cab starts no additional search. If you want fresh results, use **Find drivers** in Taxi.

- **Hover** to compare the advertised stop, fare and queue. Drivers across town from one another can have separate pins even when they advertise the same destination. Nearby pins group together as you zoom out.
- **Left-click** a single offer to bring its quote to the front of the phone. A numbered cab opens a short list for that spot. Choose the offer you want. If a driver moves, changes the fare or withdraws, review the latest offer. You still need **Request summon** and **Confirm** to send a request.
- **Right-click** a cab for route options. The world map stays open. To hide iPeel's markers, go to **Taxi → More → Preferences** and turn off **Show drivers on the world map**. Other add-ons control their own markers.

The phone atlas uses its own illustrated map. WoW uses the current zone or continent and the map coordinates the client can supply. A crowded area may appear as a single marker on one map and several on the other. Zoom in or choose **All offers** on the phone to compare. Use the phone after combat if the world map cannot show an interactive layer.

## Where did my cab go?

| Label | Meaning |
| --- | --- |
| **Reported spot** | Usable location details arrived with the offer. The marker points to the advertised stop. Confirm the spot with the driver. |
| **Approximate area** | The atlas recognizes the destination and can place the general area. Ask where to meet. |
| **No map point** | There is a listing, but the phone cannot place it reliably. Look in **All offers**. |

Choose [All offers](../media/city/world-offers.png) to compare current fares even when a marker is outside your view. In the example, [one marker groups two drivers](../media/city/world-group.png). Coal lists Stormwind City at 2g and Cinder at 2g 50s. Ash lists a different destination, Stranglethorn Vale, at 2g 50s. Use **Review quote** and verify the driver, queue, location and price. If anything changes, look again. Back from a map quote returns to the atlas. A quote alone makes no booking.

[Request a summon](Taxi-and-DoughDash.md#need-a-ride) · [Offer a ride](Taxi-and-DoughDash.md#offer-a-ride)

## What the clock means

The phone's Map checks for replies for **up to 15 seconds**. When a login check is already in progress, you may see only the remaining time. Taxi can keep counting replies during a longer WUber round for up to 45 seconds from the start of that round. **Limited search** indicates incomplete coverage. The count reflects current offers. A remembered contact, a saved stop and a flight estimate do not count. If the display says **Search complete** with zero offers, no current offer is visible to you. That says nothing about drivers who could not reply.

- **Retry in** means the last search started recently. Wait for that time to pass. Changing maps or reopening the phone rapidly doesn't buy a second search.
- **Search stopped**, **Search off** or **Search unavailable** calls for a different check. Leave combat, verify the service and look at **More → Network**. Use **Find drivers** to start a fresh search. A booking or shift can occupy the service. The street atlas can still appear inside a dungeon without launching a map search there.
- To try again, use **Taxi → Need a ride? → Find drivers**. This explicit search can also contact remembered drivers. The phone atlas uses a narrower search. With WUber loaded, Taxi can also ask WUber to search its own channel and contacts. Both maps can display those results without starting that extra search.
- Leaving a visible search, docking or entering combat stops that search in iPeel. The separate login check can run with the phone docked. WUber controls its own messages once asked. Closing a search does not cancel a booking, end a shift or leave every channel. Check the ticket before trying again.

Full bars in town are part of the artwork. They cannot confirm a network connection, a successful booking or a tactical channel. A summoned rider still checks the invitation, arrival and [payment in WoW](Taxi-and-DoughDash.md#need-a-ride).

[Home](Home.md) · [Troubleshooting](Troubleshooting.md) · [Field checks](Validation.md)
