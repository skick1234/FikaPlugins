---
title: Install FikaAdmin
description: Add FikaAdmin to a FikaAnalytics dashboard, check the license and limit what staff can change.
sidebar: { order: 1 }
---

FikaAdmin is a paid add-on. It adds player moderation, CoreProtect, LuckPerms, a live console, win-back campaigns and an audit log to the FikaAnalytics dashboard.

## Requirements

- [FikaAnalytics](../../analytics/setup/) on Paper, Leaf or Folia 1.20.6 or later, with Java 21 or later. FikaAdmin does not run on Velocity.
- Outbound HTTPS to `license.skick.xyz` from the server that hosts the dashboard.
- Optional: CoreProtect, LuckPerms, and LiteBans or LibertyBans.

## Install the add-on

1. Protect the dashboard first. Set `embedded-web.password` in `plugins/FikaAnalytics/config.yml`. Keep the default address `127.0.0.1:8804` and reach it through a [tunnel or HTTPS proxy](../../analytics/access/).
2. Decide what staff may change. Once a password is set, `embedded-web.write-permissions` applies. It defaults to `["*"]`, which includes every FikaAdmin action. Set it to `[]` for a read-only start.
3. Stop the server and put the FikaAdmin JAR in `plugins/` next to FikaAnalytics. On a network, [install both on every server you want to manage](../network/).
4. If you received a separate license key, put it in `license.key` in `plugins/FikaAnalytics/config.yml`. If your JAR came from a marketplace that adds the key, leave `license.key` empty. See [license and activation](../license/).
5. Start the server.

With an empty password, FikaAdmin is read-only in the browser, whatever you listed. Anyone who can reach the dashboard can still read player data and the console.

## Check the installation

1. Run `/fikaanalytics status` on the dashboard server. The `License:` line should start with `active for this run`.
2. Look for `FikaAdmin bridge ready` in the server log. It lists the tools that connected.
3. Open the dashboard. The **FikaAdmin** group in the sidebar contains **Online players**, **Win-back**, **Live console** and **Audit log**. **CoreProtect** and **LuckPerms** appear when the selected server has those plugins.
4. Open **Online players** and select a player. You should see their location and inventory.

![Online players with a sample player's status, moderation buttons and inventory.](../../../assets/online-players.png)

Next, [choose the actions your staff needs](../permissions/). To connect your own backend, see the [FikaAdmin HTTP API](../../developers/admin-api/).

## Configuration files

FikaAdmin creates two files in `plugins/FikaAdmin/`.

| File | Contents | Applies |
| --- | --- | --- |
| `config.yml` | Allowed console commands and the win-back Discord webhook | `/fikaadmin reload` |
| `sources.yml` | Read-only databases for CoreProtect and punishment history | After a restart |

`/fikaadmin reload` needs `fikaadmin.command.reload`, which operators have by default. It checks both files first. If one is invalid, the running settings stay active and the message names the line or key.

## Update

Back up `plugins/FikaAdmin/`, `plugins/FikaAnalytics/` and any external database. Stop the server, replace both JARs with matching versions and start it again. On a network, update every server.
