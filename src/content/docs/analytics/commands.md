---
title: Commands, reload and backups
description: Assign command permissions, check collection health, reload settings and back up your database.
sidebar: { order: 3 }
---

Use `/fikaserver` to target the current Paper, Leaf or Folia server and `/fikaproxy` to target Velocity. Both accept the subcommands below. In a network, a player's `/fikaanalytics status` normally reaches the backend. The proxy can handle player privacy requests when its leaderboard storage is ready.

## Commands and permissions

- `/fikaanalytics status`\
  Inspect collection, storage, the dashboard and network connections. Requires `fikaanalytics.command.status`.
- `/fikaanalytics reload`\
  Validate edited files and apply live settings. Requires `fikaanalytics.command.reload`.
- `/fikaanalytics backup`\
  Create a hot backup of the local H2 database. Requires `fikaanalytics.command.backup`.
- `/fikaanalytics privacy`\
  Check your own public profile visibility in game. Requires `fikaanalytics.command.privacy`.

On Paper, Leaf and Folia, the first three permissions default to operators. Give staff `fikaanalytics.admin` for all three or grant individual permissions. These permissions do not grant dashboard access. Configure proxy permissions separately.

Players can use `/fikaanalytics privacy hide` to hide their public profile. To show it again, run `/fikaanalytics privacy show` and then `/fikaanalytics privacy show confirm` within 30 seconds. Use the same alias for both steps. Hiding a profile does not delete staff analytics.

## Apply a configuration change

Edit the existing keys in `config.yml`. For example, set the display name, mark players AFK after 10 minutes and write every 15 seconds.

```yaml
server-name: Survival
collector:
  afk-after-seconds: 600
storage:
  flush-interval-seconds: 15
```

Run `/fikaanalytics reload`, then `/fikaanalytics status`. Check for `AFK after 600 s` and `flush every 15 s`. Allowed values are 60 to 3600 seconds for AFK and 15 to 30 seconds for writes.

| Apply with reload | Restart the server |
| --- | --- |
| Display name, AFK delay, write interval, Vault balances, alerts, PlaceholderAPI settings | Mode, workspace, server ID, time zone, database connection, backup interval |
| Dashboard password, write permissions, API tokens and public URLs | Web enablement, bind addresses, ports, query limits, network key and license key |

If reload reports `Reload rejected`, correct the indicated setting or YAML line. The running configuration stays in place. Check the separate result for `metrics.yml` on game servers. A message containing `Still running the old value until restart` lists deferred changes. If you change a listener address or port, its access settings can also stay pending until restart.

Changing the dashboard password ends existing sessions. Test the new password in a fresh browser window before you close your server console.

## Back up safely

With local H2, run `/fikaanalytics backup` before upgrading. Wait for `Backup written to` and check the file in the plugin's `backups/` folder. Automatic backups run every 24 hours by default. Set `storage.h2.hot-backup-interval-hours` to a value from 1 to 168 and restart to adjust the schedule.

For PostgreSQL use `pg_dump`. For MySQL use `mysqldump`. Back up the shared database once per workspace. Store configuration files and network identity keys separately in a protected location. Test restoration on an isolated server before you need it in production.
