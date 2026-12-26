---
title: Backups and upgrades
description: Back up and restore the database, and upgrade FikaAnalytics without losing history.
sidebar: { order: 8 }
---

## Back up

With H2, the plugin writes a backup every 24 hours and keeps the latest three in `backups/` inside its folder. The schedule continues across restarts. An overdue backup starts five minutes after the server does. Run `/fikaanalytics backup` to make one now and wait for `Backup written to`. To change the schedule, set `storage.h2.hot-backup-interval-hours` to a value from 1 to 168 and restart.

Copy backups to another machine. Do not copy the live `data/analytics.mv.db` file while the server runs.

With PostgreSQL or MySQL, use the tools of your database:

```sh
pg_dump --format=custom fika_analytics > fika_analytics.dump
mysqldump --single-transaction --routines fika_analytics > fika_analytics.sql
```

Also keep a private copy of `config.yml`, `metrics.yml` and the `.key` files. They contain secrets.

## Restore an H2 backup

1. Stop the server.
2. Move `data/analytics.mv.db` out of the plugin folder. Keep it until the restore works.
3. Unzip the backup into `data/`. It contains one file, `analytics.mv.db`.
4. Start the server and check **Overview**.

Try this once on a test server before you need it.

## Upgrade

1. Read the [release notes](../../releases/).
2. Back up the database.
3. Stop the server. On a network, stop every server that shares the database.
4. Remove the old JAR and put the new one in `plugins/`. Keep the plugin folder. Update FikaAdmin and FikaIntegrations at the same time if the notes say so.
5. Start the dashboard server first. The plugin updates its tables by itself.
6. Run `/fikaanalytics status` and reload the dashboard in your browser.

Your `config.yml` stays as it is. New settings use their defaults until you add them.

To go back, restore the database backup together with the old JAR. An older version refuses a database that a newer one has changed. It leaves that database untouched.

If you use the [SQL views](../api/#read-the-database), run the script again after each upgrade.

## Change from H2 to a shared database

FikaAnalytics does not copy history between databases. If you switch, the new database starts empty and the H2 file stays where it is.
