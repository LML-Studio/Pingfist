# Taxi and DoughDash

Your raid is at the entrance. You're in Ironforge. The good news is that the mage has water. The bad news is that the mage is standing next to you.

**Before you open Taxi or the outdoor Map**, both can start a short search for real drivers. Opening DoughDash can join channels too. Check [what you share](Taxi-and-DoughDash.md#what-you-share) first. For a private rehearsal use [the storyboard](Storyboard.md).

**In town, open Call → Call a taxi.** Or open **Apps → Taxi** on Home. Pick the yellow cab for a summon and the red **D** for **DoughDash**. The [Apps folder](../media/city/apps.png) opens over your wallpaper.

The [street map](Street-Map.md) lets you start with a place. A driver can have an offer on the board without enough location data for a pin. All pictures here use fictional listings rendered offline.

## Need a ride?

1. Choose **Need a ride?** to see [destinations and fares](../media/city/fares.png). If the search finishes with no offers, choose **Find drivers**. A watched stop or a flight estimate can appear without an available driver. [Search states and cancellation](Street-Map.md#what-the-clock-means)
2. Tap a destination. One offer opens its quote directly. With several, compare availability, queue and fare, then choose a driver. Check the destination, seller and any PvP warning. **From** shows the lowest open fare. If only busy drivers can take your booking, it shows their lowest fare. Check your own quote before you commit.
3. Tap **Request summon** with the quoted price and read [the confirmation](../media/dispatch/confirm-ride.png). **Cancel** backs out. **Confirm** sends the request. Watch [your ticket](../media/dispatch/accepted.png) for a reply. Check the names on the group invitation and summon prompt before you accept either.
4. On arrival, check **Review fare**. Confirm the **Payment contact**, any earlier trades and the outstanding amount. Target the right character, open the trade and enter the amount yourself. Verify the recipient and gold in WoW. **Finish ride** closes a ticket. It never pays anyone.

**Already grouped?** Choose a driver in your group. Solo riders may see an option to try up to three eligible drivers, cheapest first, one at a time. Review the maximum fare before you confirm. A changed offer needs another look.

**Already booked?** The rider tile leads back to your trip or search. Try `/ipeel taxi track` after an interruption. A recent accepted trip can return after login. Check with your driver before you request or pay again.

### Compatible drivers

One warlock can show up on two networks. You still see one fare under **Need a ride?**. Look for the seller's name, destination and queue. A helper can cast the summon. Verify the caster in WoW before you accept. A busy driver can have a queue, while a full or paused service cannot take your request.

- **Taxi on its own.** With compatibility enabled, Taxi listens for Wuber offers on the selected channel and can receive a private add-on reply. Your phone never needs to post a travel request in public chat. A search cannot see every driver on every channel. A cached fare can outlive a driver's price guarantee. Check the reply before travelling.
- **Both add-ons running.** Taxi reads the direct listings Wuber shares locally. It leaves that network and its bookings to Wuber. You can follow the ticket here, cancel before arrival or end the trip afterwards. **Open trip controls** opens the other add-on. Its own settings and messaging rules apply.
- **No reply?** For an individual booking handled by Taxi, the same request can go out once more after eight seconds. The request times out at 40 seconds. Before trying again, check for a late invitation. Cancelling ends local tracking. A ritual already in progress can still produce a prompt. Decline it in WoW if you no longer want to go.

[Compare two simulated listings](../media/dispatch2/mixed-offers.png) and [open the Stormwind quote](../media/dispatch2/mixed-quote.png). One driver announced the same trip through several paths. Look for a single **1g 80s** fare and **one ahead**. The phone shows the trip without a separate network badge. The rider has yet to press Request.

Compatibility targets Wuber 2.9.28. The offline tests use simulated traffic. A real driver and rider still need to verify delivery in Forever.

[![Taxi gives you two choices, Need a ride? and Offer a ride.](../media/dispatch/taxi.png)](../media/dispatch/taxi.png)

## Offer a ride

1. Stand **where riders should arrive**, outside an instance and out of combat. Choose **Offer a ride**. Check [Your location](../media/dispatch/price.png). If the phone is still locating you, wait for the zone to load. The warlock needs Ritual of Summoning, a Soul Shard and two helpers for the ritual. Check **Crew** if someone else is casting.
2. Enter your price. A bare `50` means **50 gold**. For 50 silver type `50s`. Try `2g 50s` or use the **- 50s** and **+ 50s** buttons. The minimum public fare is 50 silver. Check **Preferences** for discounts and automatic acceptance.
3. Tap **Go live**. Check the location, quoted fare and any special terms. **Confirm** starts the shift and tries to publish the offer. **Live** means your client sent a listing. If it stays pending, check **Network**. Ask a rider to confirm they can see it.
4. Open the queue and check the rider, target and assigned caster before using the ritual. **Pause** stops new requests temporarily. **Stop new rides** ends the shift after the last ticket. If the queue is already empty, choose **End shift**.

**[Waiting for crew?](../media/dispatch/crew-required.png)** By default the driver needs two nearby helpers before publishing. Look for **Require two nearby crew members** below the fare or in Preferences. The ritual itself still takes helpers.

If the price, map or location changes during confirmation, check the new terms before trying again. Moving away can pause a station. Return to it, or move the station once the queue is empty. Review a recovered shift before you resume it.

## More than a meter

Choose either tile first. The bottom of the phone then offers **Rides**, **Drive** and [More](../media/dispatch/menu.png). **Drive** can show a queue count. Use **Next** and **Previous** on longer screens. The phone arrow retraces your steps.

- **Rides** lists offers. Open [Search & sort](../media/dispatch/search.png) for **Sort & filter**, **Saved** or **Flight planner** to compare options. A driver might have excellent reviews. A gryphon has excellent availability.
- **Drive** has **Preferences** and **Driver tools** for crew, leads and earnings. The optional **Taxi - Cast the visible summoning ritual** binding acts on the visible ritual control. Check the ticket and target first.
- **More** leads to **Network**, alerts and preferences. Use `/ipeel taxi network` to check the connection directly.

## DoughDash

Open **Apps → DoughDash** or `/ipeel doughdash`. Tap **Find mages**. Compare [open kitchens](../media/dispatch/doughdash.png), zone, travel terms and service fee. If nobody is listed, you can plan quantities and pick a mage later.

1. Choose a kitchen. In [the menu](../media/dispatch/order.png), tap **Choose rank** for a usable rank. You can order one rank of water and one rank of food. Use **+** and **-** for up to six stacks total, 20 items each.
2. Tap **View cart**. One fee covers the whole order. In [this example](../media/dispatch/cart.png), 20 waters and 20 loaves cost **50 silver total**. Check the delivery zone, fee and sharing choice before confirming. Older clients may require a whisper to agree on travel and price.
3. Watch for acceptance and arrange a meeting point. Check the actual items, ranks, quantities, gold and character in the trade window. Check your bags and wallet if the receipt is unclear. A manual receipt can leave the payment **Unverified**.

**Playing a mage?** Open [My kitchen](../media/dispatch/kitchen.png) or `/ipeel doughdash kitchen`. Set the fee in **silver**. Leave travel off for local orders or choose **Travel anywhere at no extra cost**. Check stock, tap **Open kitchen** and confirm. Free offers appear only to iPeel clients. You handle one delivery at a time. After two missed orders the kitchen closes. **Advertise once in Say** sends a visible local chat line.

## What you share

- **Discovery.** Leaving a search ends its active probes. Closing the screen can leave the connection open. Existing tickets and driver shifts have their own controls. **Network** controls group and guild searches. Group searches start on, guild searches off. Searches can contact remembered drivers privately. By default iPeel remembers public drivers for up to 14 days and lets other drivers share your listing. **Share observed fares on request** controls flight price sharing separately.
- **Taxi.** An offer can include your zone, available coordinates, fare, waiting count, service text and assigned caster. Keep personal details out of the listing. **Hide names in ride listings** changes your display only. Review crew permissions before sharing ticket details.
- **DoughDash.** A kitchen publishes its area and fee. An order includes items, delivery area, character level and resting status. **Share position after acceptance** starts off and controls coordinate updates. Delivery status can still change with sharing off. WoW can still show group members on the map. The delivery switch has no effect on Taxi listings.
- **History.** The last 300 activity entries can include names and amounts. **Clear trip history** leaves food orders and the shift ledger intact. Keep saves, receipts and chat private.

Disable the standalone **Soulber** add-on before using the two embedded services. The older `/ipeel soulber` command still opens Taxi. Wuber is optional. If a shortcut belongs to another add-on, use [the command card](Controls.md#command-card) or the [Apps folder](Media.md#apps).

[Installation](Installation.md) · [Troubleshooting](Troubleshooting.md) · [Field checks](Validation.md#apps-preview) · [Home](Home.md)
