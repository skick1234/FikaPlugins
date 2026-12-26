---
title: Connect a server network
description: Share one database across game servers and Velocity, and show every server in one dashboard.
sidebar: { order: 2 }
---

With `mode: remote`, every server runs the plugin and writes directly to one shared database. One of them hosts the dashboard for all.

## Prepare the database

Use PostgreSQL 17 or MySQL 8.4. MariaDB does not work, and many hosting panels offer MariaDB under the name MySQL. Run `SELECT VERSION();` to check. H2 cannot be shared.

Create an empty database and a user that may create tables in it. On PostgreSQL:

```sql
CREATE ROLE fika LOGIN PASSWORD 'database-password';
CREATE DATABASE fika_analytics OWNER fika;
```

On MySQL, replace `10.0.0.%` with the addresses of your game servers:

```sql
CREATE DATABASE fika_analytics CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'fika'@'10.0.0.%' IDENTIFIED BY 'database-password';
GRANT ALL PRIVILEGES ON fika_analytics.* TO 'fika'@'10.0.0.%';
```

Each server opens up to four connections. The plugin creates its tables itself. It does not move existing H2 data into the new database.

## Configure every server

Install the JAR separately on each server. Never copy the plugin folder of a running server, because it holds that server's ID and private keys.

Change these keys in each `config.yml`:

```yaml
mode: remote
workspace-id: "default"
server-id: ""
server-name: "Survival"
timezone: "Europe/Paris"
storage:
  dialect: postgresql
  external:
    host: "db.example.net"
    port: 5432
    database: "fika_analytics"
    username: "fika"
    password: "database-password"
    tls: verify
embedded-web:
  enabled: false
```

| Key | Rule |
| --- | --- |
| `storage.dialect` | `postgresql` or `mysql`. MySQL normally uses port 3306. |
| `workspace-id` | The same on every server. One database holds one workspace. |
| `timezone` | The same on every server. It stays fixed once the database holds player activity. To change it before that, stop every server first. |
| `server-id` | Leave it empty and each server picks its own ID in `server-id.txt`. If you set one, it must be unique. |
| `storage.external.tls` | `auto` encrypts connections to other machines. `verify` also checks the certificate. `disable` works only for a database on the same machine. |
| `embedded-web.enabled` | `true` on the dashboard server only. |

Pick a stable Paper, Leaf or Folia server for the dashboard. FikaAdmin does not run on Velocity. [Set a password](../setup/) there before you let anyone reach it.

Start the dashboard server first, then the others. They connect to it through the database within about 10 seconds. You enter no pairing code.

## Check the network

Run `/fikaserver status` on each game server and `/fikaproxy status` on Velocity. Every server should show the same workspace, its own ID and a healthy `Network` line. Then switch servers through the proxy as a player.

Velocity records one session for the whole visit. Each game server records its own part. Both are correct, so do not add proxy playtime to game server playtime.

If the database goes down, each server keeps up to 64 unwritten batches in memory and retries. It never falls back to H2.

## Lock the dashboard key

By default, each server trusts the first dashboard key it finds in the database. To rule out a forged key, copy the key from the `Network panel` line of `/fikaanalytics status` on the dashboard server. Paste it into `network.host-key` on every other server before its first start.

## Move the dashboard to another server

1. Set `embedded-web.enabled: false` on the old server and stop it.
2. Copy `network-host.key` and the `network-nodes/` folder from the old plugin folder to the new one. With FikaAdmin, also move `license-identity.key`.
3. Leave the new server's own `network-node.key` in place.
4. Set `embedded-web.enabled: true` on the new server and restart it.

Keep a private backup of `network-host.key`. Without it, the other servers refuse commands from a new dashboard, although they keep recording statistics.
