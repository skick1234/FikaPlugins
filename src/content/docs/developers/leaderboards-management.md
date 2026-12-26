---
title: Leaderboards management API
description: Manage FikaLeaderboards sites, boards, seasons, exclusions and share cards from your own backend.
sidebar: { order: 10 }
---

Use this API to change what `Leaderboards` and `Integrations` control in the dashboard. For public reads, use the [public API](../leaderboards-api/) without a token.

## Connect

[Create an API token](../../analytics/api/#create-an-api-token) with the permissions your backend needs.

| Requests | Permissions |
| --- | --- |
| `GET`, except the display time zone | `leaderboards.view` and `leaderboards.manage` |
| `GET /display-timezone` | `leaderboards.view` |
| `PUT`, `POST` and `DELETE` | `leaderboards.manage` |

Use the dashboard address, port 8804 by default. The public port 8805 does not serve these routes. All paths on this page start with `/api/addons/fika-leaderboards/admin`.

Use `GET /config` to list a server's boards, including drafts.

```sh
BOARDS=http://127.0.0.1:8804/api/addons/fika-leaderboards/admin
curl -fsS "$BOARDS/config?serverId=survival" \
  -H "Authorization: Bearer $FIKA_API_TOKEN" \
  | jq '.boards[] | {slug, title, published, windows}'
```

The first `/config` request for a new site creates four unpublished boards.

Call the API from a backend. Requests with an `Origin` header get 403.

## Choose the server

Each game server has its own site. Select one with `?serverId=<server ID>`. Two routes can work without a selection.

- `GET /integrations` without a query lists every server the token can access.
- `/display-timezone` applies to all sites. A token with a `servers` list gets 403 there, even for reads.

`all`, `network` and proxies are not valid selections. Unknown query parameters return 400.

## Read routes

| Route | Returns |
| --- | --- |
| `/config` | `settings`, `publicWeb`, `logoUrl`, `availableMetrics`, `metricKinds`, `boards`, `seasons` and `excludedPlayers` |
| `/integrations` | `integrations`, each with `id`, `serverId`, `status`, `enabled` and `sources` |
| `/display-timezone` | `timezone`, or `null` if none is set |
| `/logo` | The logo image |
| `/cards/templates` | Player card `templates` |
| `/cards/backgrounds/{id}` | A custom player card background, JPEG |
| `/cards/entities/{addon}/{kind}` | Place card `templates` and the plugin's `design` |
| `/cards/entities/{addon}/{kind}/backgrounds/{id}` | A custom place card background, JPEG |
| `/assets/{addon}/{kind}/{file}` | A plugin PNG: `icon`, or `card-0` to `card-3` |

## Write routes

Send `Content-Type: application/json` on every write, even without a body. For routes marked "No body", even `{}` returns 413.

| Route | Body |
| --- | --- |
| `PUT /settings` | [Site settings](#site-settings) |
| `PUT /boards/{slug}` | [Board](#boards) |
| `DELETE /boards/{slug}` | No body |
| `PUT /board-order` | `expected` and `order`, two lists of slugs |
| `PUT /seasons/{slug}` | `title`, `startsOn` and `endsOn` as `YYYY-MM-DD` |
| `DELETE /seasons/{slug}` | No body |
| `PUT /excluded/{playerUuid}` | No body. Hides the player from this site |
| `DELETE /excluded/{playerUuid}` | No body. Removes the exclusion |
| `PUT /logo` | `dataBase64`, a PNG, JPEG or WebP up to 256 KiB and 2048 × 2048 pixels |
| `DELETE /logo` | No body |
| `PUT /cards/templates` | [Share cards](#share-cards) |
| `PUT /cards/entities/{addon}/{kind}` | [Share cards](#share-cards) |
| `PUT /integrations/{id}` | `enabled`, `true` or `false` |
| `POST /integrations/bukkit/{serverId}/import` | No body. The path and query need the same server ID |
| `PUT /display-timezone` | `timezone`, an IANA name, `UTC` or `null` |
| `POST /refresh` | No body |

The import and `/refresh` return 202 with `{"queued":true}` before the work is done.

### Boards

A `PUT` replaces the whole board. Start from the board in `/config` and change only what you need. The example keeps the existing `blocks-broken` board private and limits it to weekly and monthly rankings.

```json
{
  "slug": "blocks-broken",
  "title": "Blocks broken",
  "metricKey": "blocks_broken",
  "aggregation": "sum",
  "format": "number",
  "cadence": "secondary",
  "windows": ["weekly", "monthly"],
  "scopes": ["network"],
  "published": false
}
```

| Field | Values |
| --- | --- |
| `slug` | Optional. See below |
| `title` | 1 to 64 characters |
| `metricKey` | A key from `availableMetrics` |
| `aggregation` | `sum` or `max` for a `counter`, `last` or `max` for a `gauge`, `last` for a `place` |
| `format` | `number`, or `duration` for seconds |
| `cadence` | `primary` refreshes every minute, `secondary` every five minutes |
| `windows` | 1 to 5 of `daily`, `weekly`, `monthly`, `season` and `all_time` |
| `scopes` | `network`, the selected server ID or both |
| `published` | `true` or `false` |
| `sortOrder` | 0 to 1,000. Optional only if you send `slug` |

- **Create.** Omit `slug` and send `sortOrder`. If the slug in the URL exists, this overwrites that board.
- **Edit.** Repeat the URL's slug in the body. A missing board returns 404 instead of being created.
- **Rename.** Put the new slug in the body. Old public links stop working.

`metricKinds` gives the kind of each metric. Place boards allow only `number` and `["all_time"]`. `network` covers only the selected server. To use the server ID as a scope, first add it to `publicServers`.

To reorder, copy all slugs from `/config`, including drafts, into `expected`. Put the same slugs in the new order in `order`.

### Site settings

A `PUT` replaces all settings. Copy `settings` from `/config` before you edit.

| Field | Values and default for a new site |
| --- | --- |
| `siteName` | 1 to 64 characters. `Leaderboards` |
| `customDomain` | Hostname or `null`. `null` |
| `theme` | `light` or `dark`. `dark` |
| `accentColor` | Six-digit hex color. `#21c4b6` |
| `publicEnabled` | `true` or `false`. `false` |
| `showSkins` | `true` or `false`. `false` |
| `joinAddress` | Hostname with an optional port, or `null`. `null` |
| `publicServers` | Empty, or the selected server as `serverId` and `label`. Empty |

Only `showSkins` and `joinAddress` are optional. Omitting them resets them to `false` and `null`.

A board is public only if `publicEnabled` is `true`, `publicServers` contains the server and the board has `published: true`.

### Share cards

Send `templates` with up to eight cards. The list replaces the old one, and custom backgrounds of removed cards are deleted. Start from the matching `GET` response. For place cards, remove `design` before you send it back.

To add a background, set the card's `background` to `custom` and add `upload` with the card's `id` and `dataBase64`. Each request can upload one JPEG of up to 256 KiB.

## Handle errors

| Status | Meaning |
| --- | --- |
| 400 | `invalid_query` or `invalid_body` lists the wrong fields in `issues`. Others include `scope_not_public`, `metric_unavailable` and `aggregation_unsupported` |
| 401 | The token is missing or wrong |
| 403 | The token lacks a permission or this server |
| 404 | The server, board, season, image or integration does not exist |
| 409 | `slug_taken`, `domain_taken`, `season_overlap` or `board_order_changed` |
| 413 | The body is too large. The limit is 16 KiB, 144 KiB for board order and 400 KiB for logos and cards |
| 415 | `Content-Type` is not `application/json` |
| 429 | Too many requests. Wait for `Retry-After` |
| 503 | Storage is busy or not ready. Wait for `Retry-After` |

A write that returns 503 may still finish. Read `/config` before you retry.

Except for board order, saves do not detect changes made since your last read. The last save wins, even over a dashboard edit.
