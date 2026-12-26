---
title: Read the reports
description: What each dashboard page answers, how it counts players and what its numbers cannot tell you.
sidebar: { order: 4 }
---

Pick a server at the top of the dashboard. **All servers** works on Overview only. Pick a period from 24 hours to 90 days, or custom dates. Turn on **Compare** to see the previous period beside it.

| Page | Question it answers |
| --- | --- |
| Overview | How busy is the server now, and what changed? |
| Performance | When did the server lag, and who was online? |
| Growth | Do new players come back, and why might they not? |
| Players | Who are they, where did they come from, how much do they play? |
| Sessions | What happened in one visit? |
| Campaigns | Which ads and partners brought players who stay or pay? |
| Economy | Where does money enter and leave the server? |
| Changes | Did a plugin update make things better or worse? |
| Metrics | How did one number, such as mob kills, develop? See [metrics](../metrics/). |

## Performance

A tick should take less than 50 ms. The page shows tick time, TPS, memory, garbage collection pauses, entities and chunks on one time axis. **Worst lag spikes** links each spike to the sessions that ran at that moment. The 95th percentile (p95) means that 95 of 100 ticks were faster. Velocity has no ticks, so select a game server.

![Performance with sample data: tick time, TPS, players and memory on one time axis.](../../../assets/performance.png)

## Growth

**Retention** groups players by the day or week they first joined and shows how many returned.

- D1 and D7 mean the player started a new session exactly one or seven days after the first visit. A session that runs past midnight is not a return.
- A percentage counts only players whose day has already ended. "Not yet due" means nobody has reached it.
- **New player onboarding** compares returns by first-day playtime. Addons can add steps such as finishing a tutorial.
- **Retention by source** compares the server addresses players typed to join.
- **Weekly player changes** splits players into new, continuing, returning and absent.

![The Retention tab with sample data.](../../../assets/growth.png)

**Exits** looks at new players who did not return within seven days. It lists what happened in the last 10 minutes of their last first-day session: deaths, kicks, TPS below 18, freezes over 500 ms, ping of 200 ms or more, or a visit under 5 minutes. The same signs for players who did return stand beside it. A sign that is much more common among those who left deserves a look. It does not prove the cause. Players enter this report seven full days after they join.

**Connections** compares new players who fought, traded or joined a group with someone on day one against those who did not. PvP kills count without setup. FikaMerchant reports trades when its `analytics.enabled` setting is on, and other plugins can report more. Players who stay longer also meet more people, so read it as a link, not a cause.

### Exclude bots and test accounts

Open **Growth**, then **Data quality**. Search by name or UUID, or enter the time when a raid joined. Review the matches and exclude them. They disappear from the private player reports of that server, and **Undo** brings them back. Peak online, tick times and public leaderboards do not change. The same panel lists gaps in the data, which a planned shutdown also causes.

## Players and sessions

Filter players by name, country, join address, minutes or sessions, and save the filters you use often. A profile shows recent names, sessions, PvP fights and statistics. FikaAdmin adds its own tabs there.

## Campaigns

Give each ad, video or partner its own hostname, such as `yt.example.net`, and point it at your server in DNS. Then add a campaign with that hostname. A player belongs to the first hostname they used, forever. If two campaigns share a hostname, both count the same player.

To add revenue, turn on Tebex in **Settings**, or in `config.yml`:

```yaml
tebex:
  enabled: true
  secret-key: "your-game-server-secret-key"
```

The dashboard server asks Tebex for payments every 10 minutes. Refunds and chargebacks leave the revenue. Return on spend is revenue divided by the cost you entered. It stays empty if any purchase uses a different currency, because the plugin does not convert money.

## Economy

This page needs a plugin that reports payments. FikaMerchant does it when you set `analytics.enabled: true` in its own `config.yml`. Other plugins can use the [developer API](../../developers/data/#economy). You see money created, money removed, transfers between players and item prices.

**Vault balances** is a separate source. Turn on `gameplay.vault-balances` to see the total held, the median and the share of the richest players. It reads only players who are online, so old balances can be out of date.

## Changes

At each start, FikaAnalytics compares the installed plugins, the Minecraft version and the server build with the previous start and records the differences. You can add notes for events or new maps. Select **Compare** to see tick time, players, session length and returns for 1, 3, 7 or 14 days before and after. The page warns you when other changes fall into the same window. Weekends and holidays move the numbers too.
