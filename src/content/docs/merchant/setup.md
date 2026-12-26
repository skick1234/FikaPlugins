---
title: Set up FikaMerchant
description: Install FikaMerchant, open a player shop, stock a bundle and verify a purchase with two players.
sidebar: { order: 1 }
---

FikaMerchant lets players sell items from NPC shops, even while the owner is offline. In-game menus and messages are in English. For Vietnamese, [change the language](../commands/#change-the-language).

## Install the plugin

1. Use Java 21 and Paper, Leaf or Folia for Minecraft 1.20.6 or later.
2. Download the FikaMerchant JAR from [GitHub releases](https://github.com/skick1234/FikaPlugins/releases). Stop the server and put the JAR in `plugins/`. The default currency needs Vault or VaultUnlocked **and** a compatible economy provider. On Folia, choose dependencies that support Folia. For PlayerPoints or CoinsEngine, see [currencies](../integrations/#choose-currencies).
3. Start the server. FikaMerchant creates `plugins/FikaMerchant/config.yml` and stores shops in a local H2 database. Without an NPC plugin it uses villagers.
4. As an operator, run `/merchant info`. Check that H2 and the chosen currency both show `OK`. An unavailable currency pauses sales for that currency. Owners can still manage shops and recover items.

## Make a test sale

Use two online players. Give the buyer at least 10 units of the configured currency and space for four items. The seller should have a stack of 16 identical items.

1. Run `/merchant give Alex 1`, replacing `Alex` with the seller's exact username. Leave room for the permit in their inventory. Excess permits drop on the ground.
2. Have the seller hold the shop permit in their main hand and right-click the top of a block where they can build. The shop opens its management menu.
3. Click the stack of 16 in the seller's inventory. Enter `10 4` in chat within 30 seconds. This lists four lots of four items at 10 per lot. Type `cancel` or `huy` to cancel a prompt.
4. The buyer right-clicks the NPC and left-clicks the offer once. The buyer should receive four items. The seller can run `/merchant stock` to verify the sale and see three lots left in the low-stock list. Owners cannot buy their own items by default.

Next, show owners how to [run a shop](../shops/), then check [land protection](../protection/) and [shop limits](../commands/#grant-permissions).

## Update

1. Stop the server and [back up shops, inventories and balances](../data/#back-up-shops) together.
2. Replace the JAR and start the server. FikaMerchant upgrades its database by itself.
3. Run `/merchant info` and open one shop.

To go back to an older version, stop the server and restore the whole backup together with the old JAR. New settings are not added to your existing `config.yml`. FikaMerchant uses their defaults until you add them.
