---
title: Boards, seasons and places
description: Choose what each board ranks, schedule seasons and rank cities or lands from other plugins.
sidebar: { order: 2 }
---

Select a server in the dashboard and open **Leaderboards**. New sites come with four hidden boards: playtime, PvP kills, mob kills and blocks broken.

![The Boards tab with four published boards.](../../../assets/leaderboards-settings.png)

## Add or edit a board

Under **Boards**, select **Add board**, or **Edit** on an existing one.

| You want to rank | Calculation |
| --- | --- |
| Activity over a period, such as blocks broken this month | Total for the period |
| The best single day | Highest daily total |
| The current state, such as a level or balance | Last value in the period |
| A personal record, such as the best kill streak | Highest value in the period |

**Metric** lists what the server recorded, including numbers from [other plugins](../../integrations/setup/) and [PlaceholderAPI](../../analytics/metrics/#import-numbers-from-other-plugins). A metric appears after its first value. Publish only what visitors may see. A balance board, for example, makes balances public.

Then choose the periods, turn on **Publish this board** and save. Drag boards by their handle to set their order. Visitors land on the first one.

If you change **URL slug**, old links to that board stop working.

## How ranking works

- Playtime excludes AFK time. All-time playtime also includes what Bukkit recorded before you installed the plugin.
- Players with equal scores share a rank, so ranks can read 1, 2, 2, 4.
- Days, weeks and months follow the time zone of the database. Weeks start on Monday. The time zone in the sidebar only changes how times are shown.
- Boards refresh every minute or every five minutes. Use every minute for your main board.

## Seasons

Under **Seasons**, add a name, a start date and an end date. The end date is included. Seasons cannot overlap. Then turn on the season period in each board that should have one.

Between two seasons, boards show the last completed season. You cannot change a season's ID later.

## Places

Plugins can send rankings of places, such as lands, nations or cities. Choose their metric in **Add board**. These boards show the latest values, so they have no calculation, period or refresh setting. Each place has its own profile page and share card.

## Style

Under **Appearance**, choose the name, light or dark theme, accent color and logo. A logo can be a PNG, JPEG or WebP. It changes as soon as you upload it. Other changes need **Save settings**.

**Show player skins and avatars** is optional. With SkinsRestorer, players on offline-mode servers get their skins too. Without a skin, the page shows a default character.

**Custom domain** does not set up DNS or HTTPS. See [open it to visitors](../setup/#open-it-to-visitors).

## Fix a board

| Symptom | Check |
| --- | --- |
| The board is missing | The site and the board must both be on, and the board needs the selected period. |
| The board is empty | Pick a period with activity, select **Refresh data** and wait a minute. |
| The metric is not in the list | The other plugin has not sent a value yet, or its collection is off under **Integrations**. |
| A place or player is missing | The player, or the owner of the place, may have hidden their profile. |
| A warning says the data is old | Results are over 15 minutes old. Check the storage lines in `/fikaanalytics status`. |
