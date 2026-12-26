---
title: API tokens and SQL views
description: Read analytics from your own backend with SQL and call addon routes with a token.
slug: analytics/api
sidebar: { order: 7 }
---

| You want to | Use |
| --- | --- |
| Read private analytics for a staff report | SQL views in PostgreSQL or MySQL |
| Call an addon route, such as the [FikaAdmin HTTP API](../../developers/admin-api/) | An API token |

Keep both on your backend. For public rankings and profiles, use the [Leaderboards HTTP API](../../developers/leaderboards-api/). It needs no credentials.

## Read the database

The `fa_v1_*` views give you stable, read-only columns. They need PostgreSQL 17 or MySQL 8.4. An H2 file is locked while the server runs.

1. Start FikaAnalytics once so that its tables exist.
2. Download the [PostgreSQL](../../sql/v1.postgresql.sql) or [MySQL](../../sql/v1.mysql.sql) script. It only creates views.
3. Run it with the account that owns the plugin's tables. On MySQL, do not delete that account later, because the views use its rights.

   ```sh
   psql "$ADMIN_URL" -v ON_ERROR_STOP=1 -f v1.postgresql.sql
   mysql -u fika -p fika_analytics < v1.mysql.sql
   ```

4. Give a separate account access only to the views it needs. For example, in PostgreSQL, create a login, set its password at the `psql` prompt and grant access to server totals.

   ```sql
   CREATE ROLE fika_reader LOGIN;
   \password fika_reader
   GRANT SELECT ON fa_v1_servers, fa_v1_server_hourly, fa_v1_server_daily TO fika_reader;
   ```

Run the script again after each plugin upgrade.

| View | One row per | Player data |
| --- | --- | --- |
| `fa_v1_servers` | Server | No |
| `fa_v1_server_5m`, `_hourly`, `_daily` | Server and time | No |
| `fa_v1_metric_keys` | Metric | No |
| `fa_v1_metric_server_buckets` | Server, metric and time | No |
| `fa_v1_server_players` | Player on a server | Yes |
| `fa_v1_sessions` | Session | Yes |
| `fa_v1_player_hourly`, `_daily` | Player and time | Yes |
| `fa_v1_player_counter_buckets` | Player, metric and time | Yes |

Views with player data include players who hid their public profile. Use them for staff only.

This query returns hourly TPS and players. Bind the values as parameters and always limit the time range.

```sql
SELECT bucket_start_ms, online_avg, online_max, tps_avg, mspt_avg
FROM fa_v1_server_hourly
WHERE workspace_id = ? AND server_id = ? AND bucket_start_ms >= ? AND bucket_start_ms < ?
ORDER BY bucket_start_ms
```

Timestamps ending in `_ms` use Unix milliseconds. Hourly buckets start on the UTC hour. Daily views use `stat_date` in the plugin's time zone. Tick measurements such as `tps_avg` are `NULL` on proxies.

For a private playtime report, grant access to `fa_v1_player_daily` as well. This query counts only game servers. Adding proxy time would count the same visit twice.

```sql
SELECT p.player_uuid, SUM(p.active_ms) AS active_ms
FROM fa_v1_player_daily p
JOIN fa_v1_servers s
  ON s.workspace_id = p.workspace_id AND s.server_id = p.server_id
WHERE p.workspace_id = ? AND s.server_role = 'backend'
  AND p.stat_date >= ? AND p.stat_date < ?
GROUP BY p.player_uuid
ORDER BY active_ms DESC, p.player_uuid
LIMIT 100
```

Name your columns instead of using `SELECT *`. Later versions can add columns. Existing `v1` columns keep their names and meaning.

## Create an API token

Generate a separate token for each backend. Keep the result in the backend's `FIKA_API_TOKEN` environment variable. The token starts with `fst_` and ends with 43 base64url characters.

```sh
printf 'fst_%s\n' "$(openssl rand 32 | basenc --base64url | tr -d '=')"
```

Add it under **Settings**, then **API tokens**, or replace `fst_...` in this example in the dashboard server's `config.yml`.

```yaml
embedded-web:
  api-tokens:
    - name: my-backend
      token: "fst_..."
      permissions: [admin.players.view]
      servers: ["srv-k3x9qa"]
```

After editing the file, run `/fikaanalytics reload`. The example lets one backend read players on one server. Test it with FikaAdmin installed and your own server ID and player UUID.

```sh
curl -sS http://127.0.0.1:8804/api/addons/fika-admin/players/srv-k3x9qa/00000000-0000-4000-8000-000000000001 \
  -H "Authorization: Bearer $FIKA_API_TOKEN"
```

- Choose a unique `name` of 1 to 64 lowercase letters, digits, underscores or hyphens. Start with a letter or digit. The audit log records `service:<name>`.
- List 1 to 64 permissions by name. A wildcard is invalid. Permissions work only while the addon that declares them is running.
- Set `servers` to a list of 1 to 64 [server IDs](../network/#configure-every-server). Omit the key to allow all servers. An empty list fails validation.
- A token can write even when the browser dashboard is read-only. It uses its own permissions, independent of the dashboard password and `embedded-web.write-permissions`.
- Tokens work only under `/api/addons/`. Use `localhost`, an IP address or the host configured in `embedded-web.public-url`. Send `Content-Type: application/json` on POST, PUT, PATCH and DELETE. The server refuses requests with an `Origin` header.
- To revoke a token, remove it and reload. The old token then returns 401.

## Handle errors

| Status | Meaning |
| --- | --- |
| 401 | The token is missing, wrong or removed |
| 403 | The token lacks the permission or the server, or the request came from a browser |
| 415 | A write did not send JSON |
| 429 | Too many wrong tokens from this address in 15 minutes. Behind a proxy, all clients share one address. Valid tokens keep working |
| 504 | For FikaAdmin, check whether the response has `status: "unknown"` before you [retry a change](../../developers/admin-api/#retry-safely) |
