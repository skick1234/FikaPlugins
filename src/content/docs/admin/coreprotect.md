---
title: CoreProtect
description: Search block, container, chat and command logs, then preview a rollback before running it.
sidebar: { order: 5 }
---

The **CoreProtect** page appears for servers that run CoreProtect with its API enabled, version 9 or later. FikaAdmin is tested with CoreProtect 23.2 and 25.0.

![A sample CoreProtect search with a time range and action filters.](../../../assets/coreprotect.png)

## Search the log

1. Start from an online player with **Activity** or **Around here**, or fill in the filters.
2. Choose a time range and the actions, such as **Block break**, **Container withdrawal** or **Command**.
3. Narrow a block or container search with a player, a radius, a material or an entity. Without one, FikaAdmin refuses the search because it would scan the whole log.
4. Read the entries under **Records**. **Breakdown** shows charts for up to 31 days.

A radius needs a world, X and Z.

## Roll back or restore

A rollback undoes block breaks and placements. A restore applies them again. Containers, kills and chat cannot be reversed here.

1. Search for the damage with a player or a radius of 1 to 200 blocks. Clear **Y** and the end time. CoreProtect always works from the start time until now and ignores height.
2. Open **Roll back** and choose rollback or restore. Enter a reason and create the preview.
3. Check the players, area, actions and materials. One run accepts up to 20,000 rows. If you have more, reduce the time or the area.
4. Type the exact row count to confirm.
5. Check the area in game.

If **Materials** contains a container such as a chest, barrel or furnace, FikaAdmin refuses a preview that includes **Block placement**. CoreProtect would also reverse items moved in and out of containers, and the preview cannot show them. Remove the containers from **Materials** or clear **Block placement**.

New log entries in the same area make the preview outdated. Create a new one. If CoreProtect is busy with another operation, nothing changes and you can try again later.

## Choose the data source

| CoreProtect storage | What to do |
| --- | --- |
| DuckDB or SQLite, on any server | Nothing. The game server reads the file. Keep `coreprotect.enabled: false`. |
| MySQL or MariaDB, on the dashboard server | Fill in the `coreprotect` section of `plugins/FikaAdmin/sources.yml`. |
| MySQL or MariaDB, on another server | Not supported. Search and rollback stay unavailable for that server. |
| ClickHouse | Not supported. The page explains how to change the database. |

CoreProtect 25 uses DuckDB on new installations. `database-type` in `plugins/CoreProtect/config.yml` shows which one you have. After you change it, restart the server.

For MySQL or MariaDB, create a user that can only `SELECT`, use CoreProtect's own `table-prefix` (`co_` by default) and restart. The connection and TLS settings work as in [punishment history](../operations/#show-punishment-history).
