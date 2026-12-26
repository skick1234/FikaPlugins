---
title: Merchant commands and permissions
description: Every FikaMerchant command and permission, plus shop limits, language and sales history settings.
sidebar: { order: 3 }
---

Use `/merchant`, `/fikamerchant` or `/thuongnhan` interchangeably. Running the command without arguments opens the shop list.

## Player commands

| Command | What it does |
| --- | --- |
| `/merchant list` | Manage your shops. The console sees the server's total shop count. |
| `/merchant stock` | Check orders and revenue by currency. Shows up to eight offers that need restocking. |
| `/merchant reclaim` | Collect items from deleted offers or removed shops. This still works if you lose shop access. |
| `/merchant help` | List the commands you can use. |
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
  **Everyone.** Open shops, buy items, place shops and manage your own.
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

With LuckPerms, `/lp group vip meta set fikamerchant-limit 6` gives VIPs up to six shops. FikaMerchant takes the highest applicable value from the default, numbered permissions and metadata, up to `merchants.max-permission-limit` (16 by default, 100 at most). A lower number cannot reduce the default.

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
- `default-limit` accepts 0 to 100. Lowering a limit does not remove existing shops. It only stops new ones.
- Each shop supports 1 to 27 offers. Shift-click purchases allow 1 to 64 lots.
- A lot is one complete bundle. Seven items sold in lots of four count as one available lot. The last three items stay in storage.
- Online owners get a warning when stock drops into the low-stock range or sells out. Set `low-stock-lots: 0` for sold-out alerts only.

Run `/merchant reload`. If the file has an error, all running settings stay active. Changes to `npc.backend` and `storage.h2-file` wait for the next restart, and the message names them.

## Change the language

Set `language: vi` in `plugins/FikaMerchant/config.yml` and run `/merchant reload` to show menus, messages and NPC labels in Vietnamese. The default is `en`. Permits and shop names that already exist keep their text.

When an owner changes their Minecraft name, their shops update the next time they join. A shop name they typed themselves stays.

If you update from a version without this setting, FikaMerchant switches to English. Add `language: vi` before updating to keep Vietnamese.

## Limit sales history

FikaMerchant deletes individual sales after 90 days. It first checks one minute after startup, then every 24 hours. Shop order counts and revenue totals stay.

```yaml
storage:
  trade-log-days: 90
```

Choose 0 to 3650 days. Set `0` **before updating** to keep every sale. Deleted sales cannot be recovered without a backup.

Copy the plugin folder before you shorten the period. See [backups](../data/#back-up-shops).
