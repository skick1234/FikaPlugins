---
title: Protect land and items
description: Control where shops can stand, what happens when a claim ends and which items players cannot sell.
sidebar: { order: 4 }
---

NPCs cannot be hurt, and only the owner or an admin can manage a shop. The settings below decide where players can place one. Edit `plugins/FikaMerchant/config.yml` and run `/merchant reload`.

| Setting | Default behavior |
| --- | --- |
| `protection.check-claims` | Lands, Towny and GriefPrevention must each allow the player to build there. |
| `protection.worldguard` | WorldGuard must allow building and placing blocks there. |
| `protection.check-block-build` | Any plugin that cancels block placement also blocks the shop. |
| `protection.reclaim-unclaimed` | A shop is removed when its land becomes unclaimed. |

All four default to `true` and work independently. If a protection plugin is installed but not working, players cannot place shops. They keep their permit.

Protection applies only to placement. Anyone with `fikamerchant.use` can buy from a shop they can reach. Players with `fikamerchant.admin` skip the first three checks, so test with a regular player.

## When a claim ends

If Lands, Towny or GriefPrevention removes a claim and nobody owns the land afterward, FikaMerchant removes the shops on it. The stock goes to `/merchant reclaim`. If the land passes to another owner, the shops stay. An admin can remove them.

If another plugin manages rented stalls, set `reclaim-unclaimed: false` and let that plugin [remove the shop](../developers/).

## Block items

```yaml
items:
  blacklist-materials: [BEDROCK, SPAWNER]
  blacklist-pdc-keys: ["example:bound"]
```

- `blacklist-materials` takes Bukkit material names.
- `blacklist-pdc-keys` takes the data keys that plugins store on items. `example:bound` matches one plugin. `bound` matches that key from any plugin.

Both lists also check items inside shulker boxes, bundles and other containers. They stop listing, restocking and buying. Owners can still withdraw items that you block later. Shop permits can never be sold.

FikaMerchant does not know which items your other plugins bind to a player. Add their keys here.
