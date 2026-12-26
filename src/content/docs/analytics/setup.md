---
title: Set up FikaAnalytics
description: Install the plugin, protect the staff dashboard and confirm that your first session appears.
sidebar: { order: 1 }
---

FikaAnalytics runs the dashboard inside the game server and stores data in a bundled H2 database file. You need no web server and no database server. If you run several servers, read [connect a server network](../network/) first.

## Before you start

- Paper, Leaf or Folia 1.20.6 or later, or Velocity 3.5.1 or later.
- Java 21 or later. Your server version can require a newer Java.
- The FikaAnalytics JAR from [GitHub releases](https://github.com/skick1234/FikaPlugins/releases).

## Install the plugin

1. Stop the server, put one FikaAnalytics JAR in `plugins/` and start it. The plugin creates its files.
2. Stop the server again. Open `plugins/FikaAnalytics/config.yml`. On Velocity, open `plugins/fikaanalytics/config.yml`.
3. Set your time zone, a name for the server and a long, unique dashboard password.

   ```yaml
   server-name: "Survival"
   timezone: "Europe/Paris"
   embedded-web:
     password: "a-long-unique-password"
   ```

   Edit the existing keys. Do not paste a second `embedded-web` section.
4. Start the server.

:::caution[Set the time zone before players join]
The time zone decides when a day starts. You can change `timezone` and restart until the first player activity is saved. After that, the database keeps its time zone and the server log warns you if `config.yml` differs. Only a new, empty database can then use another time zone, and your statistics stay in the old one.
:::

:::danger[Protect the staff dashboard]
The password is empty by default. The dashboard is then read-only, but anyone who can reach it can read all player data, including the FikaAdmin console and inventories. The default address `127.0.0.1` accepts connections only from the same machine. Keep it that way until you set a password.
:::

Changes in the browser need a password. This covers settings, leaderboards and every FikaAdmin action. Once you set one, `embedded-web.write-permissions` decides what people who unlock the dashboard can change. The default `["*"]` allows everything. List single keys, such as `[leaderboards.manage]`, to allow less, or use `[]` to keep the dashboard read-only.

## Open the dashboard

On the server machine, open `http://127.0.0.1:8804`. If the server runs elsewhere and you have SSH access, run this on your computer and open the same address.

```sh
ssh -N -L 8804:127.0.0.1:8804 user@game.example.net
```

Keep the terminal open while you use the dashboard. For a domain name or a hosting panel such as Pterodactyl, see [reach the dashboard](../access/).

## Check your first session

1. Join the server, move around, then leave.
2. Wait for one write. The default interval is 20 seconds.
3. Run `/fikaanalytics status`, or `/fikaproxy status` on Velocity. In the `Batches` line, `written` should grow and `dropped` should stay at 0. The `Web panel` line shows the address.
4. In the dashboard, open **Sessions** and find your visit. **Performance** shows tick times on game servers.

New data can take another 30 seconds to appear because the dashboard caches reports.

![The Overview page with sample data.](../../../assets/overview.png)

## What the plugin imports

On its first start, each game server imports the playtime that Bukkit already recorded for every player. This raises all-time playtime only. Daily, weekly and monthly numbers start with your first recorded session. Open **Integrations** and look for **Bukkit** to check the result.

Next, read [what each report shows](../reports/) or [set up Discord alerts](../alerts/). If something is missing, see [troubleshooting](../troubleshooting/).
