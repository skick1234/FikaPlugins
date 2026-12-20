---
title: Connect a server network
description: Share one database across game servers, add Velocity and reach the private dashboard through a proxy or Pterodactyl.
sidebar: { order: 2 }
---

Use `mode: remote` when multiple servers write to one database. Each server runs the plugin and connects directly to SQL. Choose one stable game server for the dashboard. A Paper backend can also host FikaAdmin.

## Prepare the database

Use PostgreSQL 17 or MySQL 8.4. Check the actual engine with `SELECT VERSION();`, especially on managed hosts. MariaDB and H2 are not supported in Remote mode.

Create a dedicated database and a user that can create and modify tables in it. Allow connections only from your servers. Budget up to four connections per node. Back up existing data before changing storage. Selecting a new database does not migrate your H2 history.

## Configure every node

Install the JAR separately on every node. Never copy a running server's plugin folder to add another server. It contains an identity and private keys.

Edit these fields in the existing `config.yml` on each node. The example uses a placeholder database hostname. Supply `storage.external.username` and `storage.external.password` privately on each server before starting it.

```yaml
mode: remote
workspace-id: default
server-id: ""
timezone: UTC
storage:
  dialect: postgresql
  external:
    host: db.example.net
    port: 5432
    database: fika_analytics
    tls: verify
embedded-web:
  enabled: false
```

- For MySQL, set `storage.dialect: mysql` and use the database port, normally `3306`.
- Keep the same workspace ID, database and time zone on every node. Leaving `server-id` empty lets each node generate its own persistent ID.
- Use `tls: verify` with a hostname and certificate trusted by Java. The default `auto` requires encryption outside loopback. Use `disable` only on loopback.
- Set `embedded-web.enabled: true` on the dashboard host only. [Protect the dashboard](../setup/) before allowing anyone to reach it.

Start the dashboard host first. For a pinned setup, copy its public key from `Network panel` in `/fikaanalytics status` to `network.host-key` on the other nodes before their first start. Otherwise each node trusts the first panel key it reads. Keep a private backup of the host's `network-host.key` and `network-nodes/` directory.

## Verify routing and storage

Run `/fikaserver status` on each backend and `/fikaproxy status` on Velocity. Check for distinct server IDs, matching workspaces and a healthy `Network` line. Join one backend and switch to another through Velocity. The proxy records a continuous network session. The game servers record their own visits and tick statistics. Do not add proxy and backend playtime together.

If the SQL driver is missing, the plugin downloads a checksum-verified driver from Maven Central to its `libraries/` directory. Check outbound HTTPS, file permissions and the storage error in `status`. During an outage the plugin retries and buffers up to 64 batches in memory. It does not switch to H2.

## Connect through HTTPS or Pterodactyl

For a reverse proxy, set `embedded-web.public-url` to the exact HTTPS origin, for example `https://stats.example.net`. Serve the panel at the domain root and preserve the original `Host` header. A path such as `/stats` will not work. Keep the upstream port behind the proxy.

Inside a Pterodactyl container, `127.0.0.1` reaches only that container. To reach the panel from outside, reserve a separate allocation, set a password, set `embedded-web.port` to the allocated port and use `embedded-web.bind-host: "0.0.0.0"`. Restrict network access to the proxy or trusted hosts before restarting. Keep the public leaderboard on its own port, normally `8805`.
