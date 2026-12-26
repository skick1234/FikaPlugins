---
title: Troubleshoot FikaMerchant
description: Fix failed placements and purchases, missing items, NPC problems and paused storage.
sidebar: { order: 8 }
---

Run `/merchant info` first. It shows the NPC backend, each currency and the storage status.

## A player cannot place a shop

- The message names a limit. [Raise it](../commands/#grant-permissions) or let the player remove a shop.
- The message mentions the land or WorldGuard. Check [protection](../protection/). If a protection plugin failed to start, all placements stop until it works and the server restarts.
- `/merchant create` asks for a permit. Use `/merchant give`, or set `require-permit: false`.

## A purchase fails

- **The wallet is unavailable.** The currency plugin is missing or disabled. Vault also needs an economy plugin. Offers in this currency pause until it works.
- **The price just changed.** The buyer opens the shop again and checks the new price.
- **Not enough space.** The buyer needs room for the whole purchase.
- **"The purchase failed. If your balance changed, tell an admin."** The economy plugin refused or failed. Compare the balance with **Sales history** before you refund.

A price with decimals is refused if the currency stores only whole numbers.

## Items seem to be missing

- After a shop or offer was removed, use `/merchant reclaim`. It shows the 54 oldest entries. Collect them to see more.
- If a claim ended, its shops were removed and the stock is in the same place.
- Fewer items than a full bundle stay in stock but cannot be bought. The owner can withdraw them.

## The NPC looks wrong

- **It is a villager.** FancyNpcs or Citizens is missing or could not start. Check the log. Citizens is not used on Folia. The menu has no skin and pose buttons then.
- **It keeps disappearing.** Another plugin removes it. FikaMerchant brings a villager back after one second, then waits longer each time. The log names the shop. Exclude villagers with the data key `fikamerchant:merchant_id` from the cleanup.
- **It has a default skin.** The skin was not ready when the shop was placed. Choose **Change NPC skin** → **Your skin** again. On offline-mode servers, install SkinsRestorer.
- **A skin lookup finds nothing.** The name must belong to a Minecraft account, and the server must reach Mojang.

## Reload is rejected

The old settings stay active and the log names the problem. Fix the file and run `/merchant reload` again.

## FikaMerchant does not start

If the log says the database schema needs a newer FikaMerchant, you installed an older JAR over newer data. Install the newer version again or restore the matching backup.

## Every shop is paused

`/merchant info` shows `H2: cannot save` and the number of waiting changes. FikaMerchant could not write to its database, most often because the disk is full. No new sale can start. Finished sales wait in memory.

1. **Keep the server running.** Stopping it now loses the waiting changes.
2. Read the first `Could not save` error in the server log and fix its cause, for example free disk space.
3. Wait up to 30 seconds. FikaMerchant saves the waiting changes and opens the shops again. Admins and owners get a message.

If the server stopped before that, search the log for `Not saved before shutdown`. Each line names the shop, item, quantity, buyer and price. Correct the stock or the balance by hand.

`H2: busy` is different. It means many changes are waiting and clears within moments.

## Items exist twice or are missing after a crash

FikaMerchant saves a restock at once. Minecraft saves inventories when a player leaves and at its autosave, every five minutes by default. If the server crashes or is killed in between, the two can disagree:

- Items that were just added to a shop can also be back in the owner's inventory.
- Items that were just bought or withdrawn can be missing.

FikaMerchant does not correct this by itself. After the restart:

1. Ask who restocked, bought or withdrew items in the last minutes before the crash.
2. Compare their inventory with the shop's stock, **Sales history** and their balance.
3. Remove the duplicates or replace the lost items by hand.

If too much is wrong, restore shops, inventories and balances from [the same backup](../data/#back-up-shops). Never restore only one of them. A normal `stop` saves everything, so use it instead of killing the process.

Still stuck? Open an issue from the link in the sidebar. Include your server software, plugin versions and the log lines. Remove player data.
