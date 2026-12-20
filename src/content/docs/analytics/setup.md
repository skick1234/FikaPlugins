---
title: Set up FikaAnalytics
description: Install the plugin, protect the staff dashboard and confirm that your first session appears.
sidebar: { order: 1 }
---

For one server, start with the bundled H2 database. FikaAnalytics runs the dashboard inside the game server. You do not need a separate web service. If you already run several servers, plan your [shared database](../network/) before collecting data.

## Install the plugin

1. Check that the server uses Java 21 or later and runs Paper, Leaf or Folia 1.20.6 or later. Velocity 3.5.1 or later can also record network sessions.
2. Stop the server, put one FikaAnalytics JAR in `plugins/` and start it again.
3. On Paper, Leaf or Folia, open `plugins/FikaAnalytics/config.yml`. On Velocity, use `plugins/fikaanalytics/config.yml`. Keep `mode: local` and `storage.dialect: h2` for this walkthrough.
4. Set `embedded-web.password` to a long, unique password. Keep `embedded-web.write-permissions: []` for read-only access. Run `/fikaanalytics reload` or use `/fikaproxy reload` on Velocity.

:::caution[Protect the staff dashboard]
The default password is empty. Anyone who can reach the dashboard can read player data and use any enabled write permissions. Keep port `8804` private. Never forward it directly to the internet.
:::

## Open the dashboard

On the server machine, open `http://127.0.0.1:8804`. If the server is on a different machine with SSH access, run this command on your computer. Replace the last argument with your SSH destination.

```sh
ssh -N -L 8804:127.0.0.1:8804 user@game.example.net
```

Leave the terminal open. Visit the same loopback address on your computer, enter the password and select **Unlock**. Close the tunnel with Ctrl+C. For a container or HTTPS domain, use the [network guide](../network/).

## Verify your first session

1. Join the server, move around, then disconnect.
2. Let at least one write cycle finish. The default interval is 20 seconds.
3. Run `/fikaanalytics status`. Under `Batches`, check that `written` increases and `dropped` stays at zero. Check `Web panel` for the listening address.
4. In **Overview**, select the server and a period that includes the test. Open **Sessions** and find the join and leave times. **Performance** shows tick data on game servers.

If the panel opens but your session is missing, check the server filter and the time range. Allow up to 30 seconds for the default query cache to refresh. A growing `pending` count points to a storage problem. Check the `Sink` and storage lines before restarting.

![The Overview page shows the hourly peak and a server status panel with sample data.](../../../assets/overview.png)

## Set the server name and time zone

Use `server-name` to make the server easy to recognize. Keep `server-id` empty to reuse the ID saved in `server-id.txt`. Choose a `timezone` such as `Asia/Ho_Chi_Minh` before your first full day. Changing it later leaves existing daily summaries on their original boundaries.

See [commands and backups](../commands/) for changes that require a restart, or [metrics and alerts](../metrics/) to set up Discord reports.
