---
title: Merchant commands and permissions
description: Give shop permits, set limits, control stock alerts and recover unsold items with FikaMerchant.
sidebar: { order: 2 }
---

Use `/merchant`, `/fikamerchant` or `/thuongnhan` interchangeably. Running the command without arguments opens the shop list.

## Player commands

| Command | What it does |
| --- | --- |
| `/merchant list` | Manage your shops. The console sees the server's total shop count. |
| `/merchant stock` | Check orders and revenue by currency. Shows up to eight offers that need restocking. |
| `/merchant reclaim` | Collect items from deleted offers or removed shops. This still works if you lose shop access. |
| `/merchant create [name]` | Place a shop where you stand. Requires a permit exemption when permits are mandatory. |

The aliases for `list` are `ls` and `danhsach`. Use `kho` for `stock`, `nhan` or `nhanlai` for `reclaim`, and `tao` for `create`.

## Admin commands

All three require `fikamerchant.admin`.

| Command | What it does |
| --- | --- |
| `/merchant give <player> [amount]` | Give an online player permits. Defaults to one, with a range of 1 to 64. |
| `/merchant info` or `/merchant status` | Show the version, NPC backend, shop and skin preset counts, currencies and H2 status. |
| `/merchant reload` | Validate and apply the edited configuration. Check the server log if it fails. |

## Grant permissions

- `fikamerchant.use`\
  **Everyone.** Place shops, manage your own offers and buy items.
- `fikamerchant.skin.custom`\
  **Everyone.** Look up a skin by username when the server allows it.
- `fikamerchant.bypass.permit`\
  **Operators.** Use `create` without a permit. Shop limits still apply.
- `fikamerchant.maxmerchants.<n>`\
  **Grant explicitly.** Raise the shop limit to a number such as `fikamerchant.maxmerchants.6`.
- `fikamerchant.maxmerchants.unlimited`\
  **Operators.** Remove the shop limit.
- `fikamerchant.admin`\
  **Operators.** Run admin commands, manage other shops and bypass placement protection checks. Includes unlimited shops and permit exemption.

With LuckPerms, `/lp group vip meta set fikamerchant-limit 6` gives VIPs up to six shops. FikaMerchant takes the highest applicable value from the default, numbered permissions and metadata, subject to the configured cap. A lower number cannot reduce the default.

## Configure shop rules

Edit the existing `merchants` section in `plugins/FikaMerchant/config.yml`. This example uses a custom shop name.

```yaml
merchants:
  default-limit: 2
  max-permission-limit: 16
  max-offers: 27
  require-permit: true
  allow-self-buy: false
  shift-buy-lots: 8
  low-stock-lots: 3
  default-display-name: "{owner}'s shop"
```

- Set `require-permit` to `false` to let regular players use `/merchant create`. New shops use the owner's name in place of `{owner}`.
- Each shop supports 1 to 27 offers. Shift-click purchases allow 1 to 64 lots.
- A lot is one complete bundle. Seven items sold in lots of four count as one available lot. The last three items stay in storage.
- Online owners get a warning when stock drops into the low-stock range or sells out. Set `low-stock-lots: 0` for sold-out alerts only.

Run `/merchant reload`. A validation error or a change to `npc.backend` or `storage.h2-file` rejects the **entire reload**. Revert the restart-only changes before retrying, or restart the server. Back up the plugin folder with the server stopped before moving the H2 database.

## Change the language

Set `language: vi` in `plugins/FikaMerchant/config.yml` and run `/merchant reload` to show menus, messages and NPC labels in Vietnamese. The default is `en`. Permits and shop names that already exist keep their text.

If you update from a version without this setting, FikaMerchant switches to English. Add `language: vi` before updating to keep Vietnamese.

## Limit sales history

FikaMerchant deletes individual sales after 90 days. It first checks one minute after startup, then every 24 hours. Shop order counts and revenue totals stay.

```yaml
storage:
  trade-log-days: 90
```

Choose 0 to 3650 days. Set `0` **before updating** to keep every sale. Deleted sales cannot be recovered without a backup.

## Resolve common issues

- **Placement fails.** Check the player's limit, permit and [land protection](../integrations/). Test with a regular player because admins bypass protection checks.
- **A purchase fails.** Reopen the shop, check the buyer's balance and inventory space, then run `/merchant info` to check the currency.
- **Returned items seem to be missing.** Make room in the inventory and open `/merchant reclaim`. It shows the oldest 54 entries first. Collect them to reveal later entries.
- **H2 shows paused writes.** A busy queue can clear on its own. If the log reports a failed write, fix the storage issue and restart. After a crash, compare the wallet balance and trade history before issuing refunds.
