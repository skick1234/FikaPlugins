---
title: Run a shop
description: Add items, restock, change prices, customize the NPC and collect unsold stock.
sidebar: { order: 2 }
---

This guide is for shop owners. Share it with your players.

## Open your shop

Hold a **Shop Permit** and right-click the top of a block. The permit is used up and the management menu opens. If permits are not required, stand where the NPC should be and use `/merchant create`.

You need permission to build there. The default limit is two shops.

## Sell an item

1. Open the management menu. Shift + right-click your NPC, or use `/merchant list`.
2. Click a stack in your own inventory.
3. Within 30 seconds, type the price in chat. `10` sells the whole stack for 10. `10 4` sells bundles of four items for 10 each. Type `cancel` to stop.

That stack moves into the shop. The bundle size can be 1 to 64. If the server offers several currencies, add one at the end, for example `10 4 playerpoints`.

A shop sells full bundles only. Seven items in bundles of four count as one bundle, and three items wait in stock. A shop holds up to 27 different offers.

## Restock and change prices

Click an offer in the management menu.

- **Add 1 stack** or **Add everything** moves matching items from your inventory. Name, enchantments and other data must be the same.
- **Withdraw 1 stack** returns items to you.
- **Change price or bundle size** applies to the next purchase. A buyer who still sees the old price must confirm the new one.

FikaMerchant tells you when an offer runs low or sells out. `/merchant stock` lists what needs restocking. When you join, you see what your shops earned while you were away. The money is already in your balance.

## Change the look

The management menu also has these buttons.

- **Rename shop**, with up to 64 characters.
- **Change NPC skin**, **Pose** and **Look at customers**. These appear when the server uses FancyNpcs or Citizens. Villagers cannot change their look.
- **Shop is open** to pause and resume sales.
- **Sales history** for the latest 27 sales.
- **View as customer** to see what buyers see.

Without FancyNpcs or Citizens, the NPC is a villager.

## Move or close a shop

A shop cannot be moved. Remove it and place a new one with another permit. The old permit is not returned.

1. In the management menu, Shift + left-click **Remove shop**.
2. Use `/merchant reclaim` and click each entry to collect the unsold stock.

Deleted offers also return their stock to `/merchant reclaim`. Items stay there until you collect them. If your inventory fills up, the rest waits.

## Buy from a shop

Right-click the NPC. Left-click an offer to buy one bundle, or Shift + left-click to buy up to eight. You need enough money and inventory space for the whole purchase. You cannot buy from your own shop.
