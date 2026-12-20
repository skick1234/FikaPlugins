---
title: Moderation and recovery
description: Inspect player data, preview changes, connect optional data sources and resolve uncertain operations safely.
sidebar: { order: 3 }
---

Select the target server before making a change. Check [staff permissions](../permissions/) if a control is unavailable. FikaAdmin keeps previews for 10 minutes. If the panel restarts or reports `plan_stale`, refresh the source and review a new preview.

## Manage a player

Open the player's profile and select **Moderation**. Check the UUID, server and current location. To warn, kick, freeze, unfreeze or teleport a player, choose the action and enter a reason. Verify the destination world is loaded before teleporting.

For an inventory change, choose the inventory or Ender Chest. Edit only the affected slots and compare their contents before and after in the preview. If the player moved an item, refresh the inventory before preparing another edit.

## Investigate block damage

The **CoreProtect** page requires CoreProtect with its API enabled at version 9 or later on the target server.

1. Search for block breaks or placements. Limit the search to a short time range and a player name or a radius.
2. To undo damage, preview a rollback. To reapply changes, preview a restore. Both operate from the start time up to execution. Use a world with X, Z and a radius of 1 to 200 blocks for a local repair. Clear the Y filter.
3. Inspect the matched actions and materials. Narrow the scope if the plan exceeds 20,000 rows. Confirm the exact row count only after reviewing it.
4. Check the affected area in game and review **Audit log**.

![A sample CoreProtect search with a time range and action filters.](../../../assets/coreprotect.png)

## Review permissions and history

- **LuckPerms** requires LuckPerms on the target server. Choose a user or group, inspect the server and world contexts, and check the expiry before applying a permission change.
- For CoreProtect SQLite, leave the `coreprotect` database section disabled. The game server handles lookups.
- For local MySQL or MariaDB reads, edit `plugins/FikaAdmin/sources.yml` on the dashboard host. Enable the relevant section, set the database and table prefix, use a dedicated account with only the necessary `SELECT` grants and keep `tls: verify-full`. Run `/fikaadmin reload` to validate, then restart the host to apply changes.
- The `punishments` section reads LiteBans or LibertyBans history on the dashboard host. Choose `litebans` or `libertybans` and match the prefix to that plugin. A missing source means history is unavailable.

## Resolve an uncertain result

If a request times out, the action may have succeeded. Do not repeat it.

1. Open **Audit log**, find the operation and review the target and changes. A pending operation must be at least three minutes old before reconciliation.
2. With `admin.audit.reconcile`, choose **Ask the agent**, add a note and select **Confirm outcome**.
3. If the result remains unknown, check the game or target logs. Only after verification, select **Applied** or **Not applied**, document the evidence and confirm. Reconciliation records the outcome without repeating the original action.

If you see `audit_unavailable`, check database connectivity and write access to the audit tables. FikaAdmin blocks new changes when it cannot record the request.
