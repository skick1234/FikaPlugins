---
title: Merchant integrations
description: Connect currencies, NPCs, claims, maps, placeholders and private sales reports to FikaMerchant.
sidebar: { order: 3 }
---

Install compatible versions of the integrations you need with the server stopped. Edit the existing sections of `plugins/FikaMerchant/config.yml`. Run `/merchant reload` after editing, except when changing the NPC backend or database path. Those changes require a restart.

## Choose currencies

The default `[vault]` uses the economy provider registered with Vault or VaultUnlocked. To use PlayerPoints alone, set `currencies: [playerpoints]`. For multiple currencies, this example assumes all three providers are ready and CoinsEngine has a currency named `gems`.

```yaml
economy:
  currencies: [vault, playerpoints, "coinsengine:gems"]
  currency-symbol: "Coins"
  whole-numbers: true
```

Specify 1 to 16 unique currency IDs. Run `/merchant info` to check each one. The first entry applies to new offers unless the seller selects another. Editing a price without specifying the currency keeps the existing currency.

| Seller enters in chat | One purchase costs |
| --- | --- |
| `12.50 4 vault` | 12.50 in the Vault economy for four items, if the provider accepts decimals. |
| `150 4 playerpoints` | 150 points for four items. PlayerPoints requires whole numbers. |
| `5 1 coinsengine:gems` | Five gems for one item. Replace `gems` with the configured currency ID. |

Prices allow up to two decimal places. Both `12,50` and `12.50` mean twelve and a half. `1,000` means one thousand. A lot holds 1 to 64 items. If a provider goes offline, owners can withdraw stock or reprice offers in another currency. Historical revenue stays in the original currency.

## Select an NPC and skin

With `npc.backend: auto`, FikaMerchant prefers FancyNpcs, then Citizens on Paper or Leaf, then a villager. To pin the choice, set `npc.backend` to `fancynpcs`, `citizens` or `villager` and restart. If a selected integration cannot start, check the log and `/merchant info` for a villager fallback.

FancyNpcs and Citizens support player skins, poses and turning toward visitors. Villagers keep their Minecraft appearance. For a missing owner skin, sign in and reselect it in the shop menu. SkinsRestorer can supply a signed skin when the player profile lacks one.

- Username lookup needs `skins.allow-username-lookup: true` and `fikamerchant.skin.custom`. The default cooldown is 15 seconds.
- Under `skins.presets`, give each preset a unique key and a Mojang-signed `value` and `signature`. Optional fields are `display-name`, `permission` and `variant` (`classic` or `slim`).

## Protect shops and items

| Setting | Default behavior |
| --- | --- |
| `protection.check-claims` | Lands, Towny and GriefPrevention must each allow placement when installed. |
| `protection.worldguard` | Check build and block placement permissions at the NPC's location. |
| `protection.check-block-build` | Ask plugins that handle block placement events whether the player can build there. |
| `protection.reclaim-unclaimed` | When land becomes unclaimed, remove affected shops and return stock through `/merchant reclaim`. |

All four default to `true`. Servers that handle shop removal in a rental plugin can turn off `reclaim-unclaimed` independently. Admins bypass the placement checks.

To block sales, add material names to `items.blacklist-materials` and persistent item data keys to `items.blacklist-pdc-keys`. Use a full key such as `example:bound` to target one plugin. A bare key such as `bound` matches any namespace. Both lists also apply to items inside shulker boxes, bundles and other containers. Owners can withdraw blocked items.

## Publish map markers

Set `maps.bluemap` or `maps.dynmap` to `true` only if you want to expose shop names and exact coordinates. Both default to `false`. A marker needs a loaded world, an open shop and at least one full lot in stock.

## Display player statistics

Install PlaceholderAPI and use these placeholders in a compatible scoreboard or menu.

| Placeholders | Values |
| --- | --- |
| `%fikamerchant_count%`, `%fikamerchant_open%`, `%fikamerchant_limit%` | Total shops, open shops and allowed shops. Offline players show the default limit. |
| `%fikamerchant_offers%`, `%fikamerchant_low_stock%`, `%fikamerchant_sold_out%` | Counts of offers, low-stock offers and sold-out offers. |
| `%fikamerchant_trades%`, `%fikamerchant_reclaim%` | Orders and entries waiting for collection. |
| `%fikamerchant_revenue%`, `%fikamerchant_revenue_raw%` | Formatted revenue by currency and the numeric Vault amount, respectively. |

## Enable private sales reports

Reports show buyer names and order prices. Secure the [FikaAnalytics dashboard](../../analytics/setup/) before enabling reports. Keep dashboard access and the read permission `merchant.sales.view` limited to trusted staff.

1. Install FikaMerchant and FikaAnalytics on both the dashboard host and each shop server. No extra reporting JAR is needed.
2. On each of those servers, set `analytics.enabled` to `true` in FikaMerchant and run `/merchant reload`.
3. Refresh the dashboard and open **FikaMerchant** → **Merchant sales**. Select a server and a period of 24 hours, 7 days or 30 days.

Check revenue by currency, the top ten item names by quantity and the latest 20 orders. Reports cover only the sales FikaMerchant [still keeps](../commands/#limit-sales-history). If a server is missing, check its report setting and [network connection](../../analytics/network/).

![A sample sales report showing separate totals for two currencies.](../../../assets/sales.png)

