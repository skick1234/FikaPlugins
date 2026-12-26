---
title: Sales reports and backups
description: See shop revenue in the FikaAnalytics dashboard and keep a safe copy of every shop.
sidebar: { order: 6 }
---

## Turn on sales reports

Reports appear in the [FikaAnalytics](../../analytics/setup/) dashboard and are off by default. They show buyer names and prices to everyone who can open the dashboard, so set a password first. Your backend can read them through the [sales API](../../developers/merchant-sales/).

1. Install FikaAnalytics and FikaMerchant on the dashboard server and on each server with shops. No extra JAR is needed.
2. On each of them, set `analytics.enabled` to `true` in `plugins/FikaMerchant/config.yml` and run `/merchant reload`.
3. Reload the dashboard page and open **FikaMerchant** → **Merchant sales**.
4. Choose a server at the top and a period of 24 hours, 7 days or 30 days.

![A sample sales report with revenue, best sellers and recent sales.](../../../assets/sales.png)

The page shows revenue for each currency, orders, units sold, the ten best sellers and the latest 20 sales. It covers only the sales that FikaMerchant [still keeps](../commands/#limit-sales-history).

The same setting sends new sales to the **Economy** page and to the social statistics of FikaAnalytics. A sale counts as money moved between players, not as new money.

If a server is missing, check `analytics.enabled` on that server and its [network connection](../../analytics/network/).

## Back up shops

FikaMerchant stores shops, stock and history in one H2 file on each server, `plugins/FikaMerchant/data/merchants.mv.db`. It does not make backups. Items in shops exist only in this file.

1. Stop the server with `stop` and wait until it exits. This saves shops and player inventories.
2. Copy the whole `plugins/FikaMerchant/` folder, the world folders with the player inventories, and the data of your economy plugin.
3. Start the server.

A copy made while the server runs can be damaged or mix two moments. To restore, stop the server and put back all three parts from the same backup. If you restore only one, items or money can exist twice or disappear.

After a crash or a forced kill, [compare shops and inventories](../troubleshooting/#items-exist-twice-or-are-missing-after-a-crash) before you make a new backup.

Servers do not share shops. Each one has its own file. To move shops to another server, copy the folder and keep the same world names.

## Telemetry

FikaMerchant sends an anonymous heartbeat about once a day with its version, platform, Minecraft and Java versions and a range for the player count. It contains no player, shop or sale data. Set `telemetry.enabled: false` and run `/merchant reload` to turn it off.
