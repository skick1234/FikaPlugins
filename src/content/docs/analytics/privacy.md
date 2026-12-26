---
title: Data, privacy and telemetry
description: See what FikaAnalytics stores, how long it keeps it, which services it contacts and how to turn telemetry off.
sidebar: { order: 9 }
---

## What is stored

Everything goes into your H2 file or your database. The plugin stores player names and UUIDs, session times, the server address players typed to join, the last world, gameplay statistics, PvP fights, deaths and kicks. Vault balances, countries and Tebex purchases are off until you turn them on.

It does not store player IP addresses, chat, command arguments or kick messages. From Tebex it stores the transaction, player, time, amount and status. It does not store the email or the payment method.

You run the database, so you are responsible for telling players what you record.

## How long it is kept

| Data | Kept for |
| --- | --- |
| 10-second server samples | 7 days |
| 5-minute server summaries | 14 days |
| Sessions, PvP fights, deaths, kicks | 90 days |
| 1-minute tick data, hourly statistics, hourly economy totals | 90 days |
| Hourly server and playtime totals | 401 days |
| Daily totals, purchases, campaigns, recorded changes | Until you delete the database |

These periods are fixed.

## What players control

`/fikaanalytics privacy hide` removes a player from public leaderboards and placeholders. Staff still see their data in the private dashboard. See [leaderboard privacy](../../leaderboards/privacy/).

## Services the server contacts

| Address | When |
| --- | --- |
| `t.skick.xyz` | Telemetry is on |
| `repo.maven.apache.org` | Once, if MySQL or PostgreSQL needs a driver that the server does not include |
| `download.db-ip.com` | Player countries are on and you supplied no `country.mmdb` |
| `discord.com` | Alerts are on |
| `plugin.tebex.io` | Tebex is on |
| `license.skick.xyz` | A paid addon has a license key |

Local mode with H2 works without internet access.

## Telemetry

Telemetry is on by default. It helps me find errors and see which features servers use. It sends:

- Once a day: plugin, Minecraft and Java version, platform, mode, database type, a player count range such as `11-50`, and which official addons run.
- Which features were used, as fixed codes such as `dashboard-read` or `board-published`.
- For an error: a hash made from class and method names, without the message.

It sends no player names, UUIDs, IP addresses, chat, commands, balances or server addresses. A random ID in `telemetry-installation-id` tells installations apart. The dashboard and the public pages send nothing.

To turn it off, set this in `config.yml` and run `/fikaanalytics reload`:

```yaml
telemetry:
  enabled: false
```

This also covers FikaLeaderboards, FikaAdmin and FikaIntegrations. If you host many servers, the environment variable `FIKA_TELEMETRY_ENABLED=false` does the same without editing files. FikaMerchant has its own `telemetry.enabled` setting. Change it in the FikaMerchant `config.yml` and run `/merchant reload`.
