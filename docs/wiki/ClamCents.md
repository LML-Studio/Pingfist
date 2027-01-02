# ClamCents

You did three quests, spoke to one vendor twice and somehow came home richer. The clam would like to see your receipts.

Open **Apps → ClamCents** or type `/ipeel clamcents` in phone mode. **Wallet** shows the selected character's money in gold, silver and copper. **Activity** explains changes. **Crew** shows the last balances seen on your other characters. The clam can count coins. It can't spend them.

[![ClamCents Wallet showing a balance of 200 gold, 44 silver and 54 copper and a positive session net](../media/city/bank.png)](../media/city/bank.png)

## Where did the money go?

These [dark](../media/city/bank.png) and [light](../media/city/bank-light.png) examples use the same fictional character and session, rendered offline.

1. In **Wallet**, pick **Session**. Read the balance at the top. The first reading was **192g 3s 54c**. Opening the phone didn't earn Mira 192 gold.
2. Tap **Money in**. Three quests brought in **9g 94s 50c**. Choose **All** to see the [five changes together](../media/city/bank-activity.png).
3. Open [Sources](../media/city/bank-sources.png). Tap the negative **At vendor** row to see two expenses totaling **1g 53s 50c**. The bars compare each amount with the largest line in the list.
4. Tap **Wallet**. Subtract those expenses from the incoming money and you get **+8g 41s**. Add that to the opening balance and the wallet reads **200g 44s 54c**. The vendor has requested a rematch.

**Money out** jumps straight to expenses. In Activity, **All** clears the source or direction filter. The back arrow from a source brings you back to the breakdown. Tap **?** for help and the character's first recorded date.

See the three dots beside the clam on your current wallet? Tap the clam for a joke. Four taps exhaust its entire comedy budget. The fifth brings back your regular caption.

## What the chart remembers

Read the chart from left to right. The bars show wallet balances, scaled between the lowest and highest readings shown. A short bar can still be worth 192 gold. Tap the chart for **Balances**, with the newest readings first. Use **Next** and **Previous** to turn pages. Dates and times use UTC.

| Range | What the numbers mean |
| --- | --- |
| **Session** | Since the current login or UI reload. The chart shows up to 12 recent balance readings. The totals cover the session, including changes that have scrolled off the chart. |
| **7 days** or **30 days** | Each day contributes its latest observed balance. A gap or **No reading** means the phone lacks a sample for that day. A measured zero is a real reading. |
| **90 days** | In **Balances**, tap **90 days** for the last 90 calendar days, seven dates per page. Tap it again or use Back to return to the earlier range. |
| **Activity** | Up to 160 recent changes per character. Daily summaries can outlast the individual entries, so a busy month can have more money in Sources than the visible receipts add up to. |

The first readable balance after login or reload starts a new session. Money that changed while the add-on was absent can move the balance without creating income or expenses. Moving gold between your own characters can create both. **Net** describes observed money moving in and out, including transfers.

## Was that an auction sale?

A sale notification alone adds nothing. Collect your proceeds normally in WoW. Give the ledger a moment to match the wallet change against the mailbox update and the seller invoice. A matching collection can appear as **Auction mail**. If the invoice is incomplete, the same deposit may appear as **Mail in**. A sent payment can include postage.

- **Trade** needs evidence of a completed trade and a matching change. Verify the items and money in WoW before paying again.
- **Mob loot** needs a readable creature or vehicle source. **Loot** can cover a less specific money pickup. A matching quest payout can appear as **Quest**.
- **At vendor** means a merchant window was open. It cannot tell you which boots you bought.
- **Other** catches unexplained changes. Several events can arrive together and leave only one net amount to record. Check your actual wallet and mail before drawing conclusions.

## Whose gold is this?

Open [Crew](../media/city/bank-crew.png) to compare characters. In this example the four last-seen wallets add up to **310g 3s 58c**. The dates differ. This total excludes uncollected mail, bank storage and characters the add-on hasn't observed.

Tap another character for that wallet's **7 days** or **30 days**. Its chart also opens **Balances**. Go back to Crew and pick **This character** to return to your session. If the current balance is unavailable, look for **Waiting for your balance** or a **Last seen** timestamp. Check again once the game can supply a reading.

ClamCents records changes while the app is closed too. Account data in `iPeelBankDB` includes character identifiers, names, realms, dated balances, categories and amounts. It keeps up to 90 observed days per wallet. It sends no reports to other players. Keep these saves private and cover names and balances in any screenshots you share.

### After switching characters

**An empty pocket and a missing wallet tell different stories.** This separate illustration uses three characters. Flint's confirmed **0c** counts toward **2/3**. Ember has **No data**. Mira's wallet holds **192g 3s 54c**.

[![Crew shows two usable balances, including a real zero. Ember is missing.](../media/dispatch2/crew-partial.png)](../media/dispatch2/crew-partial.png)

1. On one account, open **Apps → ClamCents → Crew**. Note the current character's balance privately.
2. Log out normally and sign in on a different character with iPeel enabled. Wait in the world for the balance to settle. If it reads zero, allow another reading. A purchase or transfer is unnecessary.
3. Switch back. Check the name, amount and last observation for both. In the [completed example](../media/dispatch2/crew-confirmed.png), Ember's **67g 50s 98c** brings the total to **259g 54s 52c**. Flint still has **0c**. Returning to Mira did not turn Ember's wallet into income.
4. Repeat after a UI reload. If a balance is still missing, check the character, account, enabled add-on and timestamp before drawing conclusions. Keep saves, names and exact amounts out of public reports.

**Crew** uses the most recent balance observed in the world for each character ID in the same WoW account save. Matching names and other account saves stay separate. Leaving the world, logging out or reloading finishes pending records without sampling a closing balance. A zero needs a second in-world reading. If you leave before it can be confirmed, the previous balance stays on file until the next reading.

An older build could save zero and an **Other** debit when leaving the game. A real last purchase can look the same. **No data** and **Partial total** mean a wallet still needs confirmation. The fraction counts the wallets included in the total. Log in once on each affected character with iPeel enabled, let the wallet settle, then check Crew again. No transfer or purchase is needed.

The first confirmed reading starts a session without booking a credit. Existing activity stays in place. **(?)** marks an uncertain older debit and any recorded spending or net totals that include it. The chart leaves a gap for an unconfirmed closing balance. A new observation cannot prove which older purchases were real.

[Controls](Controls.md) · [Installation](Installation.md) · [Field checks](Validation.md) · [Home](Home.md)
