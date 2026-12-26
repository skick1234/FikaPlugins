---
title: Moderate players
description: Warn, kick, freeze or teleport players, edit inventories, change LuckPerms nodes and read punishments.
sidebar: { order: 4 }
---

Choose the server at the top of the dashboard before you act. Every FikaAdmin page and player tab uses that server. If a button is missing, check [staff permissions](../permissions/).

## Act on a player

1. Open **FikaAdmin** → **Online players** and select a player. Use **Find a player** for someone who is offline. The same tools are on the player's page under **Players**.
2. On **Moderation**, choose **Warn**, **Kick**, **Freeze** or **Teleport**.
3. Enter a reason of up to 256 characters and confirm.

The player must be online on the selected server.

- **Warn** sends the player a red chat message that starts with `Staff warning:`. It is not stored in LiteBans or LibertyBans.
- **Kick** disconnects the player and shows them the reason. Another plugin can cancel it.
- **Freeze** stops the player from moving, teleporting, breaking, placing, interacting and dropping items. Chat and commands still work. It lasts across reconnects and restarts until you select **Unfreeze**.
- **Teleport** needs a loaded world and X, Y and Z.

FikaAdmin does not ban or mute. Use your punishment plugin for that.

## Edit an inventory

The player must be online.

1. Under **Items**, choose **Inventory** or **Ender chest** and select a slot.
2. Change the item or quantity and select **Add to draft**, or select **Clear slot**. Changing the item removes its NBT data, such as its name and enchantments. Changing only the quantity keeps it.
3. Enter a reason and select **Preview changes**. Compare both columns, then select **Apply**.

If the player moved one of those items in the meantime, nothing changes. Refresh and prepare the edit again. Armor and offhand are read-only.

## Change LuckPerms nodes

Open **LuckPerms** and choose a group or player, or use the **Permissions** tab on a player. Add or remove nodes, with a server, world and expiry if needed. Enter a reason, preview the difference and apply it. FikaAdmin refuses the change if someone edited the same holder after your preview. You cannot promote or demote along tracks.

## Show punishment history

FikaAdmin can read bans, mutes, warnings and kicks from LiteBans or LibertyBans. It shows them below the player's items and never reads IP columns. This works only for the dashboard server, and only if the punishment plugin stores its data in MySQL or MariaDB.

1. Create a database user that can only `SELECT` from the punishment tables.
2. Edit the existing `punishments` section in `plugins/FikaAdmin/sources.yml`.

```yaml
punishments:
  enabled: true
  plugin: litebans
  host: 127.0.0.1
  port: 3306
  database: litebans
  username: fika_admin_read
  password: "your-password"
  tls: disable
  table-prefix: litebans_
```

3. Run `/fikaadmin reload` to check the file, then restart.

For LibertyBans, set `plugin: libertybans` and `table-prefix: libertybans_`. `tls: disable` works only for a database on the same machine. For any other host, use `verify-full`, or `verify-ca` to skip the host name check. If the database uses your own CA, put a PKCS12 file in the same folder and set `trust-store`.

## Previews expire

A preview lasts 10 minutes and is lost when the dashboard server restarts. If the data changed after the preview, FikaAdmin asks for a new one instead of applying the old one.

If a request ends without an answer, [settle it in the audit log](../audit/#resolve-an-uncertain-result) before you try again.
