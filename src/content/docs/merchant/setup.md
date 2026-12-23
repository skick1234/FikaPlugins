---
title: Set up FikaMerchant
description: Install FikaMerchant, open a player shop, stock a bundle and verify a purchase with two players.
sidebar: { order: 1 }
---

FikaMerchant lets players sell items from NPC shops, even while the owner is offline. In-game menus and messages are in English. For Vietnamese, [change the language](../commands/#change-the-language).

## Install the plugin

1. Use Java 21 and Paper, Leaf or Folia for Minecraft 1.20.6 or later.
2. Stop the server. Put the FikaMerchant JAR in `plugins/`. The default currency needs Vault or VaultUnlocked **and** a compatible economy provider. On Folia, choose dependencies that support Folia. For PlayerPoints or CoinsEngine, see [currencies](../integrations/).
3. Start the server. FikaMerchant creates `plugins/FikaMerchant/config.yml` and stores shops in a local H2 database. Without an NPC plugin it uses villagers.
4. As an operator, run `/merchant info`. Check that H2 and the chosen currency both show `OK`. An unavailable currency pauses sales for that currency. Owners can still manage shops and recover items.

## Make a test sale

Use two online players. Give the buyer at least 10 units of the configured currency and space for four items. The seller should have a stack of 16 identical items.

1. Run `/merchant give Alex 1`, replacing `Alex` with the seller's exact username. Leave room for the permit in their inventory. Excess permits drop on the ground.
2. Have the seller hold the shop permit in their main hand and right-click the top of a block where they can build. The shop opens its management menu.
3. Click the stack of 16 in the seller's inventory. Enter `10 4` in chat within 30 seconds. This lists four lots of four items at 10 per lot. Type `cancel` or `huy` to cancel a prompt.
4. The buyer right-clicks the NPC and left-clicks the offer once. The buyer should receive four items. The seller can run `/merchant stock` to verify the sale and see three lots left in the low-stock list. Owners cannot buy their own items by default.

## Manage stock

Shift-right-click the NPC or use `/merchant list` to manage a shop. Select an offer to deposit matching items, withdraw stock or change the price. Check the item name and enchantments if a deposit fails.

A buyer can Shift-left-click to buy up to eight lots by default. If the seller changes the price, currency or lot size while a buyer is browsing, the buyer must review the offer again.

To pause sales, close the shop in its management menu. To remove an offer or shop, Shift-left-click its removal button. The owner collects leftover stock with `/merchant reclaim`.

See [commands and limits](../commands/) for permissions, stock warnings and recovery steps.
