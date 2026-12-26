---
title: Leaderboards HTTP API
description: Read public boards, player profiles, places and images from FikaLeaderboards as JSON and PNG.
sidebar: { order: 8 }
---

Use this API to show rankings on your website, in a Discord bot or in another tool. It is read-only and needs no token. It returns only what visitors can already see on the public site.

First [open the public port and publish a board](../../leaderboards/setup/).

## Base URL

Every route starts with `/api/addons/fika-leaderboards/public` on the public site.

| Where your code runs | Address |
| --- | --- |
| On the server machine | `http://127.0.0.1:8805` |
| Anywhere else | Your `leaderboards.public-web.public-url`, such as `https://top.example.net` |

Set `API` to your site's base URL before running the examples.

```sh
API="https://top.example.net/api/addons/fika-leaderboards/public"
```

Port 8805 accepts only `GET` and `HEAD`. Use the private dashboard port for [leaderboard management](../leaderboards-management/).

The server sends no CORS headers, so JavaScript on another domain cannot read the responses. Call the API from your backend.

## Find the published boards

```sh
curl -fsS "$API/site"
```

```json
{
  "siteName": "Example Survival",
  "logoUrl": null,
  "theme": "dark",
  "accentColor": "#21c4b6",
  "skins": true,
  "joinAddress": "cards.example.net",
  "timezone": "Asia/Ho_Chi_Minh",
  "servers": [{ "serverId": "survival", "label": "Survival" }],
  "boards": [
    {
      "slug": "playtime",
      "title": "Playtime",
      "metricKey": "playtime_seconds",
      "format": "duration",
      "windows": ["daily", "weekly", "monthly", "all_time"],
      "scopes": ["network", "survival"]
    }
  ],
  "season": null
}
```

- `boards` follows the order on the site. Use only the `windows` and `scopes` that a board lists.
- `format` is `duration` for seconds or `number` for a plain value.
- `timezone` sets when a day, week or month starts. If the owner chose another time zone for display, the response adds `displayTimezone` and `nextDayAtMs`.
- `season` is the current season, or the last completed one. It has `slug`, `title`, `startsOn` and `endsOn`.
- `logoUrl` is a path on the same host, or `null`.

## Read a board

This request asks for the second page of this week's playtime, with two rows per page.

```sh
curl -fsS "$API/playtime?window=weekly&page=2&pageSize=2"
```

```json
{
  "slug": "playtime",
  "title": "Playtime",
  "metricKey": "playtime_seconds",
  "format": "duration",
  "window": "weekly",
  "scope": "network",
  "period": "current",
  "range": { "startsOn": "2026-06-15", "endsOn": "2026-06-21" },
  "previousRange": { "startsOn": "2026-06-08", "endsOn": "2026-06-14" },
  "season": null,
  "status": "ready",
  "generatedAtMs": 1781596800000,
  "query": null,
  "page": 2,
  "pageSize": 2,
  "total": 5,
  "rows": [
    {
      "rank": 3,
      "previousRank": 5,
      "playerUuid": "5f0c8d2e-6a3b-4c1d-9e7f-0a1b2c3d4e5f",
      "playerName": "Alex",
      "value": 45240
    },
    {
      "rank": 4,
      "previousRank": null,
      "playerUuid": "1b2c3d4e-5f6a-4b7c-8d9e-0f1a2b3c4d5e",
      "playerName": "Bao",
      "value": 39600
    }
  ]
}
```

| Query | Values | Default |
| --- | --- | --- |
| `window` | `daily`, `weekly`, `monthly`, `season`, `all_time` | `all_time` |
| `scope` | `network` or a server ID from the board's `scopes` | `network` |
| `period` | `current` or `previous` | `current` |
| `page` | 1 to 10,000 | 1 |
| `pageSize` | 1 to 100 | 25 |
| `q` | Start of a name, in any letter case | None |

- `total` counts all matching rows. Request the next page while `page * pageSize` is less than `total`. A page past the end has an empty `rows` list.
- With `q`, each row keeps its rank on the full board. Player names allow up to 32 letters, digits, spaces, dots, hyphens and underscores.
- Equal values share a rank, so do not use `rank` as a unique key.
- `previousRank` is the rank in the period before. It is `null` if the player had none.
- `status: "pending"` means the server has not built this ranking yet. `rows` is then empty and `generatedAtMs` is `null`. Try again after a minute.
- `generatedAtMs` is in UTC milliseconds. Dates such as `startsOn` use the site's `timezone`, and `endsOn` is included. For `all_time`, `startsOn` is `null`.

## Look up a player

Use a name or a UUID, with or without hyphens. Names ignore letter case and can change, so store the UUID.

```sh
curl -fsS "$API/players/Alex" | jq '{playerUuid, playerName, scope, ranks}'
```

```json
{
  "playerUuid": "5f0c8d2e-6a3b-4c1d-9e7f-0a1b2c3d4e5f",
  "playerName": "Alex",
  "scope": "network",
  "ranks": [
    {
      "slug": "playtime",
      "title": "Playtime",
      "metricKey": "playtime_seconds",
      "format": "duration",
      "window": "weekly",
      "rank": 3,
      "previousRank": 5,
      "value": 45240,
      "total": 5
    }
  ]
}
```

`ranks` has one entry for each public board and current period in which the player has a rank. Here, `total` is the number of ranked players. Add `?scope=survival` for one server.

Remove the `jq` filter to see the player's activity and season history.

| Field | Content |
| --- | --- |
| `activity.totalPlaytimeSeconds`, `activeDays` | Totals without AFK time |
| `activity.firstActiveOn`, `lastActiveOn` | Dates, or `null` |
| `activity.currentStreakDays`, `longestStreakDays`, `longestStreakEndedOn` | Daily streaks |
| `activity.heatmap` | `playtimeSeconds` has one number per day from `startsOn` to `endsOn`, about one year |
| `activity.recentDays` | The last 14 days, each with `date` and `playtimeSeconds` |
| `season` | The season's dates, `ended`, `playtimeSeconds` and `activeDays`, or `null` |

Profiles need at least one public player board on the site and some recorded playtime.

## Look up a place

A board ranks places if its `metricKey` starts with `place:`. Its rows have `placeId` and `placeName` instead of the player fields, and `previousRank` is always `null`. These boards support only `window=all_time` and `period=current`.

Build the profile address from the metric key and `placeId`. The key has the type first, but the address has the addon first.

```text
metricKey   place:city:my-cities:residents
address     /entities/my-cities/city/<placeId>
```

```sh
curl -fsS "$API/entities/my-cities/city/0a1b2c3d-4e5f-4a6b-8c7d-8e9f0a1b2c3d"
```

```json
{
  "id": "0a1b2c3d-4e5f-4a6b-8c7d-8e9f0a1b2c3d",
  "name": "Riverside",
  "scope": "network",
  "ownerName": "Alex",
  "ranks": [
    {
      "slug": "cities",
      "title": "Largest cities",
      "metricKey": "place:city:my-cities:residents",
      "format": "number",
      "window": "all_time",
      "rank": 2,
      "previousRank": null,
      "value": 25,
      "total": 12
    }
  ],
  "design": {
    "label": "City",
    "labelVi": "Thành phố",
    "ownerLabel": "Mayor",
    "ownerLabelVi": "Thị trưởng",
    "icon": true,
    "cards": [{ "title": "City", "titleVi": "Thành phố", "layout": "spotlight", "background": false }]
  }
}
```

`ownerName` can be `null`. `design` contains the labels and card styles that the plugin supplied. To find a place by name, use `q` on its board. To publish places from your plugin, see [send data](../data/#places).

## Load images

| Path after the base URL | Image |
| --- | --- |
| `/og/players/<name or UUID>` | Player card, 1200 × 630 PNG |
| `/og/boards/<slug>?window=weekly&scope=network` | Top five of a board, 1200 × 630 PNG |
| `/skins/<UUID with hyphens>` | Skin texture as PNG, not a rendered head |
| `/assets/<addon>/<type>/icon` | Place icon, if `design.icon` is `true` |
| `/assets/<addon>/<type>/card-0` | Background of the first card, if its `background` is `true`. The last is `card-3`. |

```sh
curl -fsS -o playtime.png "$API/og/boards/playtime?window=weekly"
```

Skins work only while `skins` is `true` in `/site`. A player without a known skin returns 404, so prepare a default image. Resolve `logoUrl` against the public site's origin.

### Share card templates

The site also exposes the [share card](../../leaderboards/share-cards/) layouts as JSON. Each template has an `id`, a `background` and a list of `stats`. Use the template ID to fetch a custom JPEG background.

| Path | Response |
| --- | --- |
| `/cards/templates` | Player card templates with public boards only |
| `/cards/backgrounds/{id}` | Custom player card background |
| `/cards/entities/{addon}/{kind}` | Place design and templates for one published type |
| `/cards/entities/{addon}/{kind}/backgrounds/{id}` | Custom place card background |

## Choose a site on a network

Each game server has its own site, even if one public port serves them all. Include `serverId` on both data and image requests to select a site.

```sh
curl -fsS "$API/site?serverId=skyblock"
curl -fsS "$API/playtime?serverId=skyblock&window=weekly"
```

`serverId` chooses the site. `scope` chooses the servers counted within it. Because a site covers one server, `scope=network` does not add up the whole network.

Without `serverId`, the server picks the site whose **Custom domain** matches the `Host` header, or else the default site. If `public-url` is set, other hostnames get error 421, so use `serverId` to reach the other sites. The API has no list of sites. Get the server IDs from the owner.

## Handle errors

Errors are JSON with an `error` code. Some also have `message`, `issues` or `retryAfterMs`. Check the status and `error`, not the text of `message`.

```json
{
  "error": "invalid_query",
  "issues": [{ "path": ["window"], "message": "unknown value" }]
}
```

| Status | Meaning |
| --- | --- |
| 400 | `invalid_query` is a wrong value. `invalid_request` is a repeated parameter or bad URL encoding. |
| 404 | The site is off, or the board, period, scope, player, place or image is not public. The response does not say which. |
| 405 | The method is not `GET` or `HEAD`. |
| 413 | The request has a body. Send none. |
| 414 | The path or the query is longer than 2,048 characters. |
| 421 | The `Host` header does not match `public-url`. |
| 429 | Too many requests. Wait for the seconds in `Retry-After`. |
| 503 | The server is busy or storage is not ready. Wait for `Retry-After`. |

Each client address can send 20 requests per second, with bursts of up to 40. Page views count too. Behind a reverse proxy, [all visitors share one limit](../../leaderboards/setup/#open-it-to-visitors).

## Cache without showing hidden players

Players can [hide their profile](../../leaderboards/privacy/) at any time. They then disappear from boards, search, profiles, skins and cards. Places they own disappear too. A hidden player returns the same 404 as an unknown one.

For responses with `Cache-Control: public, no-cache`, send the previous `ETag` in `If-None-Match` before reusing a saved copy.

```sh
curl -sS -D - -o board.json "$API/playtime?window=weekly"
curl -sS -o /dev/null -w '%{http_code}\n' \
  -H 'If-None-Match: "<ETag from the first response>"' \
  "$API/playtime?window=weekly"
```

Status 304 means your copy is still current. If a profile returns 404, delete your copy of its data and images. For stored boards, replace the whole page so that hidden players do not stay in it.

Boards refresh every minute or every five minutes, so more frequent requests rarely return new values.
