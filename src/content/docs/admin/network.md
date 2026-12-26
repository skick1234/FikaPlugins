---
title: Use FikaAdmin on a network
description: Manage several game servers from one dashboard with one license.
sidebar: { order: 8 }
---

First [connect your servers](../../analytics/network/) so they appear in one FikaAnalytics dashboard. Then add FikaAdmin.

1. Install the FikaAdmin JAR on the dashboard server and on every Paper, Leaf or Folia server you want to manage. Use the same version everywhere. Velocity does not need it.
2. Set the license only on the [dashboard server](../license/). The other servers need no key and report `idle, this server does not serve the panel`.
3. Set `console.allowed-commands` on each game server. Every server has its own list.
4. Restart, open the dashboard and choose a server at the top.

## What runs where

| Setting or data | Server |
| --- | --- |
| Password, write permissions and license | Dashboard server |
| `sources.yml` for punishments and CoreProtect on MySQL | Dashboard server, for its own data only |
| Allowed commands and Discord webhook | Each game server |
| Frozen players and win-back campaigns | Each game server |
| Audit log | Shared database |

Dashboard permissions apply to all servers. You cannot give staff access to one server only.

A frozen player is frozen only on the server where you froze them. A campaign rewards players only when they join its server.

If you move the dashboard to another server, move its FikaAnalytics folder as described in [license and activation](../license/#move-to-another-server).
