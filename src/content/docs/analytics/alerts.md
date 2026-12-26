---
title: Discord alerts and reports
description: Get a Discord message when the server lags or stops reporting, plus daily and weekly summaries.
sidebar: { order: 6 }
---

## Set up the webhook

1. In Discord, create a webhook in a private channel and copy its URL.
2. In the dashboard, open **Settings**, then **Discord alerts**. Paste the URL and turn on **Send alerts and reports**. You can also edit `config.yml` and run `/fikaanalytics reload`:

   ```yaml
   alerts:
     enabled: true
     discord-webhook-url: "https://discord.com/api/webhooks/..."
   ```

3. Run `/fikaanalytics status` and check the `Alerts` line.

Anyone with the webhook URL can post in the channel, so keep it out of screenshots and support requests. Only Discord webhooks work.

## What triggers a message

| Message | Default rule | Key |
| --- | --- | --- |
| Slow ticks | p95 above 50 ms, or one tick above 1 second, for 30 seconds | `mspt` |
| Low TPS | Below 18 for 30 seconds | `tps-below` |
| Server stopped reporting | No data for 180 seconds | `stale-after-seconds` |
| New online record | Above the old record and at least 10 players | `online-record-min-players` |
| Daily and weekly report | 09:00. Weeks run Monday to Sunday | `reports`, `report-hour` |

An alert closes after 60 healthy seconds. The same alert waits 10 minutes before it can open again.

To turn a rule off, set `mspt: false`, or set the other keys to `off`. Use `reports: []` for alerts without reports. Set `quiet-hours: "23-7"` to hold messages until 07:00. Times use the server's time zone unless you set `alerts.timezone`. Messages are in English unless you set `language: vi`.

The first start sends no old reports. A server with H2 cannot report its own crash, because the alert runs inside that server.

## On a network

With a shared database, one server sends for all of them, and another takes over if it stops. Use the same alert settings on every server. A report lists up to 20 servers.

Messages contain server IDs and totals, never player names. If Discord rejects the webhook, sending pauses until you save a new URL.
