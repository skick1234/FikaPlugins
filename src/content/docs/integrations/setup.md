---
title: Set up FikaIntegrations
description: Rank players, lands and nations with data from Lands and ExcellentJobs on your public leaderboards.
sidebar: { order: 1 }
---

FikaIntegrations is a free addon that sends data from Lands and ExcellentJobs to FikaAnalytics. You can publish that data as [leaderboards](../../leaderboards/setup/). The source is open under the MIT license.

## Install

1. Set up [FikaAnalytics](../../analytics/setup/) on Paper, Leaf or Folia 1.20.6 or later.
2. Download the FikaIntegrations JAR from [GitHub releases](https://github.com/skick1234/FikaPlugins/releases).
3. Stop the server. Put the JAR in `plugins/` on every game server that runs Lands or ExcellentJobs. It does not run on Velocity.
4. Start the server and run `/fikaintegrations status`. Each supported plugin should say `ready` after the first collection.

You can run just one of the two plugins. The addon is built for Lands 9.4 and ExcellentJobs 2.0.2. ExcellentJobs 2.0.2 itself needs nightcore 2.16. It does not start with nightcore 2.17.

## What you can rank

| Plugin | Ranking | Value |
| --- | --- | --- |
| Lands | Players | Claimed chunks across all lands they own |
| Lands | Lands | Chunks, and members including the owner |
| Lands | Nations | Chunks, and members including the owner |
| ExcellentJobs | Players | Level in one job. Each job has its own ranking |

Admin lands do not count. Offline players are included. ExcellentJobs values come from its saved data, so a level can lag a little behind the game.

The addon reads only players who work in a job now. A player who leaves the job gets a score of 0 at the next collection. The same happens to a player who no longer owns land.

The addon keeps the list of earlier players in memory only. If a player leaves a job or loses their last land shortly before a restart or while the addon is off, their previous score can stay on the board. It is cleared if the player joins the job or owns land again, is collected once, and then leaves while the addon runs.

Bukkit playtime does not need this addon. FikaAnalytics imports it by itself.

## Publish a board

1. [Enable leaderboard management](../../leaderboards/setup/#publish-playtime) on the dashboard server. Sign in, select the game server and open **Integrations**.
2. Find Lands or ExcellentJobs, choose a metric and select **Add board**.
3. Check the name and the URL slug, turn on **Publish this board** and save.

Nothing is public until you publish a board. Lands and nations get their own profile pages, which show the owner's name. A player who [hides their profile](../../leaderboards/privacy/) also hides the places they own.

## Pause one plugin

Turn off **Collect data** next to the plugin under **Integrations**. This pauses it on the selected server only. Existing boards stay visible with their last values, so unpublish them if you want them gone.

## Settings

`plugins/FikaIntegrations/config.yml` has one setting:

```yaml
refresh-minutes: 10
```

Use a whole number from 1 to 1440. Then run the reload command. It also collects new data at once. If the value is wrong, the old one stays active and the message says why.

| Command | Permission |
| --- | --- |
| `/fikaintegrations status` | `fikaintegrations.command.status` |
| `/fikaintegrations reload` | `fikaintegrations.command.reload` |

Operators have both.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| `No supported plugin is running` | Install Lands or ExcellentJobs on this server and check that it starts. |
| `waiting` | The first collection has not finished. Wait a minute. A server without lands or jobs has nothing to send. |
| `paused` | Turn on **Collect data** under **Integrations**. Right after a start, the addon also waits for FikaAnalytics to open its database. |
| A player who left a job still has a score | The change happened around a restart. See [what you can rank](#what-you-can-rank). |
| `error` | Read the warning in the server log. The addon tries again every minute. An update of Lands or ExcellentJobs may have changed its API. |
| **Integrations** lists only Bukkit | You selected another server, or FikaIntegrations is not installed there. |
| `FikaAnalytics is not running` | Fix FikaAnalytics first. Collection starts again by itself. |

Do you use another plugin? Its developer, or you, can [send data with the same API](../../developers/addons/).
