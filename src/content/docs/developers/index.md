---
title: Developer API
description: Choose a Java API for a Minecraft plugin, call Fika from a backend or read public rankings and private reports.
sidebar: { order: 0, label: Choose an API }
---

## Build a Minecraft plugin

Use Java 21 and add the API JAR to your project's `compileOnly` dependencies. The plugin installed on the server provides the classes at runtime. See the [release files](../releases/#developer-sdk) for both APIs.

| What you want to build | Start here |
| --- | --- |
| Count completed quests or publish a new ranking | [Build your first FikaAnalytics addon](addons/) |
| Rank towns, report earnings or track a tutorial | [Send data](data/) |
| Put a chart, table or settings form in the dashboard | [Dashboard pages in Java](dashboard-pages/) |
| Add an interactive page with your own JavaScript and CSS | [Custom pages](custom-pages/) |
| Show live data from another server | [Capabilities and RPC](rpc/) |
| Read player shops, prevent a trade or react to a sale | [FikaMerchant Java API](../merchant/developers/) |

FikaMerchant works on its own. You need FikaAnalytics only if your plugin also sends it data or adds a dashboard page.

## Connect a website, bot or backend

| Task | Interface | Access |
| --- | --- | --- |
| Show a published board, profile or share image | [Leaderboards HTTP API](leaderboards-api/) | Public site, no token |
| Query server performance or private playtime reports | [SQL views](../analytics/api/#read-the-database) | Read-only database account |
| Call a route from an installed addon | [API tokens](../analytics/api/#create-an-api-token) | Dashboard port, permissions per token |
| Moderate a player or inspect the audit log | [FikaAdmin HTTP API](admin-api/) | FikaAdmin and an API token |
| Manage rankings, seasons and site settings | [Leaderboard management](leaderboards-management/) | API token with leaderboard permissions |
| Read shop revenue and recent trades | [FikaMerchant sales API](merchant-sales/) | Sales reports and an API token |

For public profiles, use the Leaderboards API. It respects player privacy settings. The SQL views include players who have hidden their profiles.

Keep tokens and database credentials on your backend. An addon token cannot read the dashboard's private reports under `/api/v1/`.
