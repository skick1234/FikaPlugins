---
title: Metrics and placeholders
description: Read gameplay statistics, record balances and countries, show numbers in game and import values from other plugins.
sidebar: { order: 5 }
---

**Metrics** lists every number a server records. Search for one, filter by player, and export the result as CSV or JSON.

A **counter** adds up over the period, such as blocks broken. A **gauge** is a value at a moment, such as a balance or ping. A **label** groups players, such as client brand or country.

## What is recorded

Paper, Leaf and Folia record PvP and mob kills, deaths and their causes, blocks and ores, crafting, fishing, trades, experience, distance, advancements, and time by world, biome and game mode. They also record ping, kicks, refused logins and the use of eight common commands without arguments.

Velocity records sessions, ping, client brand and protocol version. Every platform records Java CPU use, free disk space and uptime.

Some limits help you read the numbers:

- Active playtime excludes AFK time. A player is AFK after 300 seconds without activity. Change `collector.afk-after-seconds` to a value from 60 to 3600.
- Blocks broken and placed exclude Creative mode. Ores that a player placed and mined again still count.
- Damage dealt covers melee only, because Minecraft does not count bows there.
- Detailed breakdowns keep a fixed number of names. The rest appear as `other`.

## Vault balances

Install Vault and an economy plugin, then turn on **Collect Vault balances** under **Settings**, or set `gameplay.vault-balances: true` and reload. The plugin reads online players' balances every five minutes.

Use it only if your economy plugin keeps balances in memory. Vault calls run on the game thread, so a plugin that reads a database there can stall a tick. After one read of 50 ms or more, FikaAnalytics stops and says so in `/fikaanalytics status`.

A change in balance is not income. Transfers, taxes and resets change it too.

## Player countries

Turn on **Player countries** under **Settings**, or set `gameplay.geoip-enabled: true` and reload. The server looks up each address in a local database and stores only a two-letter country code. The address is not stored, logged or sent anywhere.

The plugin downloads the DB-IP Country Lite database each month. To avoid the download, put your own `country.mmdb` of up to 32 MiB in the plugin folder first. Behind a proxy, turn this on at the proxy, or on a backend that receives real player addresses. VPN users show the VPN's country. [IP Geolocation by DB-IP](https://db-ip.com).

## Show numbers in game

Install PlaceholderAPI 2.x on the game server and restart. Test in game:

```text
/papi parse me %fikaanalytics_online%
```

| Placeholder | Result |
| --- | --- |
| `%fikaanalytics_online%` | Players online on this server |
| `%fikaanalytics_afk%` | Whether the player is AFK |
| `%fikaanalytics_session%` | Length of the current session, such as `1h 2m` |
| `%fikaanalytics_playtime%` | All-time active playtime |
| `%fikaanalytics_playtime_week%` | Active playtime this week |
| `%fikaanalytics_stat_mob_kills_month%` | The player's mob kills this month |
| `%fikaanalytics_rank_mob_kills_week%` | The player's rank by mob kills this week |
| `%fikaanalytics_top_playtime_month_1_name%` | Name of the first player this month |

- Periods are `day`, `week`, `month`, `season` and `all`. Without one you get `all`.
- The last part of a `top` placeholder is `name`, `value`, `raw` or `rank`.
- Add `_seconds` to session or playtime, or `_raw` to a `stat`, for a plain number.
- The built-in boards are `playtime`, `pvp_kills`, `deaths`, `mob_kills` and `blocks_broken`.

Values refresh every 30 seconds. `...` means that data is still loading. `-` means there is no value, or the player hid their profile. If the placeholder text itself stays visible, check its spelling and the `boards` and `windows` lists in `metrics.yml`. Placeholders do not work on Velocity.

## Import numbers from other plugins

You can record any placeholder that returns a number. First check it with `/papi parse me`. Then edit `sources` in `metrics.yml`:

```yaml
sources:
  enabled: true
  metrics:
    jobs_level:
      placeholder: "%jobsr_user_total_level%"
      type: gauge
      leaderboard: true
    vanilla_kills:
      placeholder: "%statistic_player_kills%"
      type: counter
```

Run `/fikaanalytics reload`, stay online for a minute, then look for `jobs_level` in **Metrics**. You can add up to 32 metrics.

- A `counter` records increases only. The first reading after a join, restart or reload sets the starting point.
- `leaderboard: true` offers the metric to leaderboards. It publishes nothing by itself.
- A placeholder that takes longer than 5 ms three times in a row is turned off until the next reload. `/fikaanalytics status` names it.

For Lands and ExcellentJobs, use [FikaIntegrations](../../integrations/setup/) instead. It also covers offline players. Plugin developers can send numbers through the [Java API](../../developers/data/).
