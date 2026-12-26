---
title: Troubleshoot FikaAdmin
description: Fix a locked license, missing pages, refused commands and database errors.
sidebar: { order: 9 }
---

Start with `/fikaanalytics status` on the dashboard server and the `FikaAdmin` lines in the log of the affected server.

## FikaAdmin is locked or missing

- **Status shows `locked until restart`.** Look up the reason in [status messages](../license/#status-messages), fix it and restart.
- **The log says the marketplace could not add a license.** Download the JAR again. If that does not help, contact the seller or enter your key in `license.key`.
- **The log says FikaAnalytics is older than FikaAdmin.** Update FikaAnalytics.
- **The group is not in the sidebar.** Check that both plugins are enabled, then reload the page.

## A page or button is missing

- **CoreProtect.** If the log says `CoreProtect tools stay hidden`, update CoreProtect, set `api-enabled: true` in `plugins/CoreProtect/config.yml` and restart. If it says `CoreProtect search and rollback stay off`, FikaAdmin cannot read that database. [Choose a supported one](../coreprotect/#choose-the-data-source).
- **LuckPerms.** It must run on the selected server. If the log says `LuckPerms tools stay hidden`, update to a 5.x version and restart.
- **"Feature disabled".** The message names the permission. Set a dashboard password and add the permission to [write permissions](../permissions/).
- **"Agent disconnected".** The game server is offline or not [connected to the network](../../analytics/network/).

## A command is refused

`command_not_allowed` means the first word is not in `console.allowed-commands` on that game server. Add it there and run `/fikaadmin reload` on the same server.

## Changes are blocked

- **"Cannot write to the audit log".** The FikaAnalytics database is down, or its user may not create or write tables. Nothing was sent. Fix the database and try again.
- **"Unresolved operation on this target".** An earlier change has no result yet. [Settle it](../audit/#resolve-an-uncertain-result) first.
- **"Preview expired" or "Data changed after the preview".** Create a new preview.

## A source database does not work

- **"Punishment database not connected".** Enable the `punishments` section in `sources.yml` on the dashboard server and restart. Other servers cannot show this history.
- **"Unsupported database schema".** The user lacks `SELECT` on a table, the table prefix is wrong or the plugin version is not supported.
- **"Cannot read the source database".** Check host, port, password and TLS. `tls: disable` works only on the same machine.
- **"Source database took over 5 seconds".** Shorten the time range or add a player or radius.

Still stuck? Open an issue from the link in the sidebar. Include your server software, plugin versions and the log lines. Remove keys, passwords and player data.
