---
title: Release notes
description: See what each version of the Fika plugins contains and what to do when you upgrade.
sidebar: { order: 1 }
---

All plugins share one version number. Before you update, read [backups and upgrades](../analytics/maintenance/#upgrade).

## 1.0.0 (upcoming)

The free plugins and both Java APIs will be available on [GitHub releases](https://github.com/skick1234/FikaPlugins/releases) when we publish 1.0.0.

If you tested an earlier build with Lands or ExcellentJobs boards, install FikaIntegrations to keep them up to date. FikaAnalytics no longer reads those plugins itself.

### FikaAnalytics

- A private dashboard inside the game server, with no separate web service. It is read-only until you set a password.
- Reports for players, sessions, performance, retention, exits, campaigns, economy and plugin changes.
- One server with a bundled H2 database, or a network on PostgreSQL 17 or MySQL 8.4.
- Discord alerts, PlaceholderAPI in both directions, SQL views and API tokens.
- Runs on Paper, Leaf and Folia 1.20.6 or later, and on Velocity 3.5.1 or later.

### FikaLeaderboards

- Public rankings and player profiles on their own port, inside the FikaAnalytics JAR.
- Seasons, share cards, season recaps and rankings of places.
- Players can hide themselves with one command.

### FikaIntegrations

- Rankings from Lands and ExcellentJobs.
- Open source under the MIT license, as an example for your own addon.

### FikaAdmin

- Online players, moderation, a live console, CoreProtect, LuckPerms and an audit log in the dashboard.
- Paid. Needs FikaAnalytics.

### FikaMerchant

- NPC shops run by players, which sell while the owner is offline.
- Optional sales report in the FikaAnalytics dashboard.

### Developer SDK

- `fika-analytics-api-1.0.0.jar` for addons and dashboard pages. Start with [your first addon](../developers/addons/).
- `fika-merchant-api-1.0.0.jar` for plugins that read shops or react to sales. See the [Merchant Java API](../merchant/developers/).
- Both APIs will include source JARs.

### Known limits

- MariaDB does not work as the FikaAnalytics database.
- History does not move from H2 to PostgreSQL or MySQL.
- FikaAdmin, FikaIntegrations and FikaMerchant do not run on Velocity.
- The time zone stays fixed once the database holds player activity. [Set it before players join](../analytics/setup/#install-the-plugin).
