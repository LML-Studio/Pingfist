# Taxi and DoughDash

Your raid is at the entrance. You're in Ironforge. The good news is that the mage has water. The bad news is that the mage is standing next to you.

**By default, the phone can ask real players' add-ons for offers after login or `/reload`.** Opening Taxi, the outdoor Map or DoughDash can also start a search. Check [the first search](#the-first-search) and [what you share](#what-you-share). For a private rehearsal use [the storyboard](Storyboard.md).

**In town, open Call → Call a taxi.** Or open **Apps → Taxi** on Home. Pick the yellow cab for a summon and the red **D** for **DoughDash**. The [Apps folder](../media/city/apps.png) opens over your wallpaper.

The [street map](Street-Map.md) lets you start with a place. In town outside combat, tap **Map** on the opening screen of Taxi or just below **Find drivers** in **Need a ride?**. The [WoW world map](Street-Map.md#cabs-on-the-wow-world-map) can show the same offers as yellow cabs. A driver can have an offer on the board without enough location data for a pin. All pictures here use fictional listings rendered offline.

## The first search

The phone checks for drivers about **five seconds** after you enter the world and looks for mages about **two seconds later**. It does this once per login or UI reload, including when the phone is docked. Crossing a zone boundary doesn't repeat it. To skip future checks, open `/ipeel taxi network` or **Taxi → More → Network**. Under **Reach**, turn off **Check rides and mages at login**. You can still search from either app.

The check needs an active phone in the open world with add-on messaging available. Combat, an instance, a battleground invitation, a locked screen or a service already in use can prevent it. An interrupted check can leave either list empty. Open the app when you're free to search again.

The early check asks on service channels. It sends no listing, booking, order or ordinary chat line. It skips iPeel's group, guild, directory and remembered-driver searches. If WUber is running, iPeel can check its connection and ask for kitchens. WUber manages its own login activity. Opening Taxi or DoughDash shows current replies and reuses a recent request where possible. Each service can refresh when its timer permits.

## Need a ride?

1. Choose **Need a ride?** to see [destinations and fares](../media/city/fares.png). If the search finishes with no offers, choose **Find drivers**. A watched stop or a flight estimate can appear without an available driver. [Search states and cancellation](Street-Map.md#what-the-clock-means)
2. Tap a destination. One offer opens its quote directly. With several, compare availability, queue and fare, then choose a driver. Check the destination, seller and any PvP warning. **From** shows the lowest open fare. If only busy drivers can take your booking, it shows their lowest fare. Check your own quote before you commit.
3. Tap **Request summon** with the quoted price and read [the confirmation](../media/dispatch/confirm-ride.png). **Cancel** backs out. **Confirm** sends the request. Watch [your ticket](../media/dispatch/accepted.png) for a reply. Check the names on the group invitation and summon prompt before you accept either.
4. On arrival, check **Review fare**. Confirm the **Payment contact**, any earlier trades and the outstanding amount. Target the right character, open the trade and enter the amount yourself. Verify the recipient and gold in WoW. **Finish ride** closes a ticket. It never pays anyone.

**Already grouped?** Choose a driver in your group. Solo riders may see an option to try up to three eligible drivers, cheapest first, one at a time. Review the maximum fare before you confirm. A changed offer needs another look.

**Already booked?** The rider tile leads back to your trip or search. Try `/ipeel taxi track` after an interruption. A recent accepted trip can return after login. Check with your driver before you request or pay again.

### Compatible drivers

Shared offers are on by default in both apps. You can turn off **Shared offers (Taxi + food)** in **Taxi → More → Network** or under **DoughDash → Options**. The shortcuts `/ipeel taxi legacy` and `/ipeel doughdash settings` open these preferences directly without starting a new search. Either earlier opt-out still applies. This switch controls iPeel's use of the compatible network. The login check for iPeel offers has its own switch. Neither setting disables another add-on.

One warlock can show up on two networks. You still see one fare under **Need a ride?**. Look for the seller's name, destination and queue. A helper can cast the summon. Verify the caster in WoW before you accept. A busy driver can have a queue, while a full or paused service cannot take your request.

- **Taxi on its own.** With compatibility enabled, Taxi listens for WUber offers on the selected channel and can receive a private add-on reply. Your phone never needs to post a travel request in public chat. A search cannot see every driver on every channel. A cached fare can outlive a driver's price guarantee. Check the reply before travelling.
- **Both add-ons running.** Leave WUber's window closed. Taxi can check the connection and request a wider contact search. If WUber is still starting, keep Taxi open while the search is active. A long round can contact up to 40 people, about one per second, with up to five more seconds for replies. You can use a current offer while the rest arrive. Reopening repeatedly won't restart the wider round within two minutes.
- **Find drivers** asks for a shorter check. Taxi spaces its own searches by 15 seconds and its WUber contact searches by at least 20 seconds. An extended round still underway can delay another check. **Limited search** means at least one route was unavailable or unconfirmed. Check **More → Network** for channel status. Taxi reads direct offers and updates from WUber. Both maps can show them without asking WUber for another contact search.
- **Compatible booking.** You can follow the ticket here, cancel before arrival or end the trip afterwards. When WUber handles a booking, its own settings and messaging rules apply. Check the current ticket before trying again.
- **No reply?** For an individual booking handled by Taxi, the same request can go out once more after eight seconds. The request times out at 40 seconds. Before trying again, check for a late invitation. Cancelling ends local tracking. A ritual already in progress can still produce a prompt. Decline it in WoW if you no longer want to go.

[Compare two simulated listings](../media/dispatch2/mixed-offers.png) and [open the Stormwind quote](../media/dispatch2/mixed-quote.png). One driver announced the same trip through several paths. Look for a single **1g 80s** fare and **one ahead**. The phone shows the trip without a separate network badge. The rider has yet to press Request.

Compatibility targets WUber 2.9.28. The offline tests use simulated traffic. A real driver and rider still need to verify delivery in Forever.

[![Earlier Taxi layout with Need a ride? and Offer a ride. The current phone also offers Map in town.](../media/dispatch/taxi.png)](../media/dispatch/taxi.png)

## Offer a ride

1. Stand **where riders should arrive**, outside an instance and out of combat. Choose **Offer a ride**. Check [Your location](../media/dispatch/price.png). If the phone is still locating you, wait for the zone to load. The warlock needs Ritual of Summoning, a Soul Shard and two helpers for the ritual. Check **Crew** if someone else is casting.
2. Enter your price. A bare `50` means **50 gold**. For 50 silver type `50s`. Try `2g 50s` or use the **- 50s** and **+ 50s** buttons. The minimum public fare is 50 silver. Check **Preferences** for discounts and automatic acceptance.
3. Tap **Go live**. Check the location, quoted fare and any special terms. **Confirm** starts the shift and tries to publish the offer. **Live** means your client sent a listing. If it stays pending, check **Network**. Ask a rider to confirm they can see it.
4. Open the queue and check the rider, target and assigned caster before using the ritual. **Pause** stops new requests temporarily. **Stop new rides** ends the shift after the last ticket. If the queue is already empty, choose **End shift**.

**[Waiting for crew?](../media/dispatch/crew-required.png)** By default the driver needs two nearby helpers before publishing. Look for **Require two nearby crew members** below the fare or in Preferences. The ritual itself still takes helpers.

If the price, map or location changes during confirmation, check the new terms before trying again. Moving away can pause a station. Return to it, or move the station once the queue is empty. Review a recovered shift before you resume it.

## More than a meter

Choose **Need a ride?** or **Offer a ride** first. The bottom of the phone then offers **Rides**, **Drive** and [More](../media/dispatch/menu.png). **Drive** can show a queue count. Scroll through destinations and quotes. Some tools still use **Next** and **Previous**. The phone arrow retraces your steps.

- **Rides** lists offers. Open [Search & sort](../media/dispatch/search.png) for **Sort & filter**, **Saved** or **Flight planner** to compare options. A driver might have excellent reviews. A gryphon has excellent availability.
- **Drive** has **Preferences** and **Driver tools** for crew, leads and earnings. The optional **Taxi - Cast the visible summoning ritual** binding acts on the visible ritual control. Check the ticket and target first.
- **More** leads to **Network**, alerts and preferences. Use `/ipeel taxi network` to check the connection directly.

## DoughDash

Open **Apps → DoughDash** or `/ipeel doughdash`. The buyer screen shows current kitchen replies, including any received after login. In the open world it checks again when eligible. Once a minute has passed since the last search, tap **Find mages** to retry. Scroll to compare [open kitchens](../media/dispatch/doughdash.png), zone, travel terms and service fee. Select a mage before choosing items.

**Leave WUber closed.** With WUber 2.9.28 loaded, keep its food card enabled and leave at least one of its food offer or mage indicator options on. DoughDash can listen for up to 20 seconds, even at full health and mana. This works during the first search and on the buyer screen. You can browse current kitchens while you wait. A channel refusal, combat, a raid, playing a mage or an order in progress can prevent a shared search.

The phone temporarily adds the buyer's request to WUber's background listening check. WUber still controls the connection, requests and replies. Its window stays as you left it. The phone removes its listener when the check ends. Leaving the buyer screen cancels its pending check, including a login check you picked up by opening it. Other versions may show fewer kitchens. A successful request means the add-on accepted it for sending. Only a kitchen's reply puts it on the list.

**One list for both networks.** Nearby kitchens appear first. An iPeel menu takes priority when a mage appears twice. A listing expires after 150 seconds without a fresh report. If a mage reports only an area and a fee, check travel with them. A ready rank means at least one stack was available at the last report.

**Your cart belongs to one mage.** Switching kitchens asks before clearing a filled cart. Confirm the mage, ranks, quantities, fee and [sharing](#what-you-share). For a WUber kitchen, the phone passes that selection and maximum fee to WUber. You can track and cancel the ticket from the phone. If its identity cannot be verified, check the original order before retrying. Stopping local tracking does not cancel an order.

**Order from the selected kitchen**

1. Choose a kitchen. In [the menu](../media/dispatch/order.png), tap **Choose rank** for a usable rank. You can order one rank of water and one rank of food. Use **+** and **-** for up to six stacks total, 20 items each.
2. Tap **View cart**. One fee covers the whole order. In [this example](../media/dispatch/cart.png), 20 waters and 20 loaves cost **50 silver total**. Check the delivery zone, fee and sharing choice before confirming. Older clients may require a whisper to agree on travel and price.
3. Watch for acceptance and arrange a meeting point. Check the actual items, ranks, quantities, gold and character in the trade window. Check your bags and wallet if the receipt is unclear. A manual receipt can leave the payment **Unverified**.

**Still sending?** On a phone-managed order, the client can briefly throttle requests. If the offer, route, stock or permission changes, the phone checks again before retrying. Closing a pending order prevents its delayed submission. Turning off location sharing drops pending position updates. Messages already delivered cannot be recalled. WUber manages its own queue for orders it owns.

**Playing a mage?** Open [Kitchen](../media/dispatch/kitchen.png) or `/ipeel doughdash kitchen`. Set the fee in **silver**. Leave travel off for local orders or choose **Travel anywhere at no extra cost**. Check stock, tap **Open kitchen** and confirm. Free offers appear only to iPeel clients. You handle one delivery at a time. After two missed orders the kitchen closes. **Advertise once in Say** sends a visible local chat line.

## What you share

- **Discovery.** Leaving a visible search stops iPeel's pending checks for that screen. The [login check](#the-first-search) runs separately. The connection can stay open. With both add-ons running, WUber can contact its own directory and check players privately. Its work can continue after you close the phone. Existing tickets and driver shifts have their own controls. **Network** controls group and guild searches. Group searches start on, guild searches off. **Find drivers** can contact remembered drivers privately. By default iPeel remembers public drivers for up to 14 days and lets other drivers share your listing. **Share observed fares on request** controls flight price sharing separately.
- **Taxi.** An offer can include your zone, available coordinates, fare, waiting count, service text and assigned caster. Keep personal details out of the listing. **Hide names in ride listings** changes your display only. Review crew permissions before sharing ticket details.
- **DoughDash.** A kitchen publishes its area and fee. An order includes items, delivery area, character level and resting status. **Share position after acceptance** starts off for orders managed by iPeel. For orders handled by WUber Eats, even when ordered from DoughDash, WUber shares available coordinates after acceptance. Its own settings can allow automatic group entry and departure. Delivery status can still change with sharing off. WoW can still show group members on the map. The delivery switch has no effect on Taxi listings.
- **History.** The last 300 activity entries can include names and amounts. **Clear trip history** leaves food orders and the shift ledger intact. Keep saves, receipts and chat private.

Disable the standalone **Soulber** add-on before using the two embedded services. The older `/ipeel soulber` command still opens Taxi. WUber is optional. If a shortcut belongs to another add-on, use [the command card](Controls.md#command-card) or the [Apps folder](Media.md#apps).

[Installation](Installation.md) · [Troubleshooting](Troubleshooting.md) · [Field checks](Validation.md#apps-preview) · [Home](Home.md)
