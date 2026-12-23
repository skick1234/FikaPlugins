---
title: Metrics, placeholders and alerts
description: Interpret player statistics, display numbers in game and send performance alerts and reports to Discord.
sidebar: { order: 4 }
---

## Check a gameplay metric

On Paper, Leaf or Folia, break a few blocks, wait for the next write and open **Metrics**. Select that server and today's period. Find `blocks_broken` to check your activity. Other built-in counts include player kills, deaths and mob kills.

A **counter** adds increases over the selected period. A **gauge** records a value at a point in time. For example, a Vault balance can decrease or increase. Its change does not measure a player's income.

- For active playtime, exclude AFK time. The default AFK threshold is 300 seconds. Use **Sessions** to check an individual visit.
- To sample balances, install Vault and a compatible economy provider, enable `gameplay.vault-balances` in `config.yml`, then reload. Use this only if the provider reads balances from memory. Sampling runs every five minutes for online players. Keep balances private.
- Velocity records network sessions, client protocol, client brand and ping. To investigate slow ticks, select a game server in **Performance**. A missing tick reading on a proxy is expected.

## Display a number in game

Install PlaceholderAPI 2.x on the game server, restart and run this in game with permission to use PlaceholderAPI.

```text
/papi parse me %fikaanalytics_online%
```

Try these tokens in a scoreboard or menu after the first refresh.

| Token | Result |
| --- | --- |
| `%fikaanalytics_session_seconds%` | Current session length in seconds |
| `%fikaanalytics_playtime_week%` | Active playtime this week |
| `%fikaanalytics_rank_mob_kills_week%` | Weekly mob kill rank |
| `%fikaanalytics_top_playtime_month_1_name%` | First player on the monthly playtime board |

The default refresh interval is 30 seconds. `...` means the snapshot is loading or stale. `-` means the entry is missing or the player has hidden their profile. If the raw token remains visible, check the spelling, installed expansion and allowed boards in `metrics.yml`. PlaceholderAPI does not run on Velocity.

### Import a custom number

First verify that the source expansion returns a number. For example, with a compatible Jobs expansion, test `/papi parse me %jobsr_user_total_level%`. In `metrics.yml`, edit the existing `sources` block and replace `metrics: {}` with the nested mapping below.

```yaml
sources:
  enabled: true
  metrics:
    jobs_level:
      placeholder: "%jobsr_user_total_level%"
      type: gauge
      leaderboard: true
```

Run `/fikaanalytics reload`. Keep a player online through a sampling cycle, 60 seconds by default, then wait for the next write. Look for `jobs_level` in **Metrics**. Marking a source eligible for a leaderboard does not publish it. For a cumulative source, use `type: counter`. The first reading sets a baseline after a join, restart or reload.

## Send alerts to Discord

1. Create a webhook in a private Discord channel. Store its URL in `alerts.discord-webhook-url` in `config.yml`. Keep this URL out of screenshots and support requests.
2. Set `alerts.enabled: true`. Keep `alerts.reports: [daily, weekly]` for both reports or use `[]` for alerts only. Set `alerts.report-hour` in the alert time zone. An empty `alerts.timezone` uses the server's configured time zone. Messages are in English unless you set `alerts.language: vi`.
3. Run `/fikaanalytics reload` and check the `Alerts` line in `/fikaanalytics status`. The first start initializes the schedule without sending old reports.

By default, TPS below 18 for 30 seconds opens an alert. A continuous minute of recovery closes it. Quiet hours such as `"23-7"` hold messages until 07:00. On a shared database, one node sends for the workspace. Use the same settings on all eligible senders. If Discord rejects a revoked webhook, replace the URL and reload.
