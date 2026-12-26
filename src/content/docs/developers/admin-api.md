---
title: FikaAdmin HTTP API
description: Call FikaAdmin from your own backend to read players, moderate, preview changes, run console commands and read the audit log.
sidebar: { order: 9 }
---

Install [FikaAdmin](../../admin/setup/) on the dashboard server and give your backend an [API token](../../analytics/api/#create-an-api-token). Set `FIKA_API_TOKEN` on the backend. Keep the dashboard on a private connection.

Use the dashboard address with the prefix `/api/addons/fika-admin`. To list online players, grant `admin.players.view` and replace `srv-k3x9qa` with the target server ID.

```sh
ADMIN=http://127.0.0.1:8804/api/addons/fika-admin
curl -fsS "$ADMIN/players/srv-k3x9qa" \
  -H "Authorization: Bearer $FIKA_API_TOKEN"
```

Use `server-id` from the target's `config.yml`. If it is empty, read `plugins/FikaAnalytics/server-id.txt` on that server.

## What a token can do

The token controls which routes and servers the backend can use. The dashboard's `write-permissions` setting applies only to browser sessions. FikaAdmin still checks the license, the server's [allowed commands](../../admin/permissions/#allow-a-console-command) and any required previews.

For private analytics reports, use the [SQL views](../../analytics/api/#read-the-database). The token does not grant access to dashboard pages or settings.

## Read routes

Each entry lists the route, its required permission and the result.

<div class="api-routes">

| Route and permission | Returns |
| --- | --- |
| `GET /players/{serverId}`<br>`admin.players.view` | `limit` and `players`, the online players |
| `GET /players/{serverId}/{playerUuid}`<br>`admin.players.view` | Status, location, health and items |
| `GET /players/{serverId}/{playerUuid}/punishments`<br>`admin.players.punishments.view` | `plugin`, `asOfMs`, `rows` and `nextCursor` |
| `GET /luckperms/{serverId}`<br>`admin.luckperms.view` | `groups` |
| `GET /luckperms/{serverId}/{targetType}/{targetId}`<br>`admin.luckperms.view` | The `nodes` of a `user` or `group` |
| `POST /coreprotect/lookup`<br>`admin.coreprotect.lookup` | `rows`, `nextCursor` and `unresolved` names |
| `POST /coreprotect/summary`<br>`admin.coreprotect.lookup` | `timeline`, `totals`, `topPlayers` and `topMaterials` |
| `GET /winback/{serverId}`<br>`admin.winback.view` | `campaigns` |
| `GET /winback/{serverId}/{campaignId}`<br>`admin.winback.view` | `campaign` and `recipients` |
| `GET /console/{serverId}/stream`<br>`admin.console.view` | A live event stream |
| `GET /audit`<br>`admin.audit.view` | `entries` and `nextCursor`, newest first |
| `GET /audit/operations/{operationId}`<br>`admin.audit.view` | `status` and all `events` of one change |

</div>

- **Offline players.** `online` is `false`, the item lists are empty and `location` is `null`.
- **Punishments.** Filter with `types=ban,mute`, `status` (`active`, `expired` or `revoked`) and `limit` (1 to 100). `plugin` is `null` if [no punishment database](../../admin/operations/#show-punishment-history) is set up for that server.
- **Audit.** Filter with `serverId`, `actorId`, `action`, `phase`, `sinceMs`, `untilMs` and `limit` (1 to 200). A token limited to some servers must send `serverId`.
- **Pages.** Send `nextCursor` back as `cursor` with the same filters. `null` means there are no more rows.

### Search CoreProtect

```json
{
  "serverId": "srv-k3x9qa",
  "players": ["ExamplePlayer"],
  "actions": ["block_break", "container_take"],
  "sinceMs": 1767225600000,
  "limit": 50
}
```

`serverId` and `sinceMs` are required. You can add `untilMs`, `materials`, `entities`, `search`, `rolledBack` (`any`, `only` or `exclude`), and `radius` with `world`, `x` and `z`. `limit` goes up to 250. A summary takes the same filters without `limit` and `cursor`, and covers up to 31 days.

Actions are `block_break`, `block_place`, `block_interact`, `container_take`, `container_put`, `entity_kill`, `chat` and `command`.

### Follow the console

The stream uses server-sent events. `ready` opens it, `line` carries `seq`, `atMs`, `level` and `message`, `gap` tells you how many lines were `dropped`, and `end` gives a `reason`. It does not send older lines. All addons together can have 16 open streams.

```sh
curl -N "$ADMIN/console/srv-k3x9qa/stream" \
  -H "Authorization: Bearer $FIKA_API_TOKEN"
```

## Write routes

Each entry lists the route, its required permission and the JSON fields to send.

<div class="api-routes">

| Route and permission | Body |
| --- | --- |
| `POST /players/action`<br>`admin.players.warn`, `admin.players.kick`, `admin.players.freeze` or `admin.players.teleport` | `serverId`, `playerUuid`, `idempotencyKey`, `command` |
| `POST /console/{serverId}/command`<br>`admin.console.execute` or `admin.console.execute_any` | `command`, `idempotencyKey` |
| `POST /winback/stop`<br>`admin.winback.manage` | `serverId`, `campaignId`, `idempotencyKey` |
| `POST /audit/operations/{operationId}/reconcile`<br>`admin.audit.reconcile` | `outcome`, `note` |

</div>

The following changes require a [preview](#preview-then-execute). Replace the final `/preview` with `/execute` to apply a plan.

| Routes | Permission |
| --- | --- |
| `POST /players/inventory/preview` | `admin.players.inventory.edit` |
| `POST /luckperms/preview` | `admin.luckperms.edit` |
| `POST /coreprotect/rollback/preview` | `admin.coreprotect.rollback` or `admin.coreprotect.restore`, depending on `mode` |
| `POST /winback/preview` | `admin.winback.manage` |

A body can have up to 16 KiB. A `reason` has 1 to 256 characters.

### Act on a player

This sends a player a warning in chat. Replace the sample IDs.

```sh
curl -sS "$ADMIN/players/action" \
  -H "Authorization: Bearer $FIKA_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "serverId": "srv-k3x9qa",
    "playerUuid": "00000000-0000-4000-8000-000000000001",
    "idempotencyKey": "0f8c4f8e-3d0b-4a53-9f4e-2a3c1b6d7e90",
    "command": { "action": "warn", "reason": "Please stop spamming" }
  }'
```

`action` is `warn`, `kick`, `freeze`, `unfreeze` or `teleport`. A teleport also needs `destination` with `world`, `x`, `y` and `z`. `yaw` and `pitch` are optional. Warn, kick and teleport need an online player.

### Run a console command

The `command` field takes a single line of up to 1,024 characters.

```json
{ "command": "list", "idempotencyKey": "9a7c3e1f-2b4d-4c6e-8f0a-1b3d5f7a9c2e" }
```

`after.output` holds up to 500 lines of the answer. With `admin.console.execute`, the first word must be listed by name. If the server allows `"*"`, unlisted commands need `admin.console.execute_any`.

## Preview, then execute

A preview changes nothing. It returns a `planId`, `expiresAtMs` and what would change.

```sh
curl -sS "$ADMIN/luckperms/preview" \
  -H "Authorization: Bearer $FIKA_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "serverId": "srv-k3x9qa",
    "targetType": "group",
    "targetId": "vip",
    "add": [{ "node": "example.home", "value": true }],
    "remove": [],
    "reason": "New VIP perk"
  }'
```

Check `diff` before you send the returned `planId` and a new key to `/luckperms/execute`.

```json
{
  "planId": "<planId from the preview>",
  "idempotencyKey": "5b1f3c2a-8d4e-4f6a-9b7c-1d2e3f4a5b6c"
}
```

A plan works for 10 minutes, only with the token that created it, and is lost when the dashboard server restarts.

| Preview | Body, besides `serverId` |
| --- | --- |
| Inventory | `playerUuid`, `container` (`inventory` or `ender_chest`), `changes`, `reason` |
| LuckPerms | `targetType` (`user` or `group`), `targetId`, `add`, `remove`, `reason` |
| CoreProtect | `mode` (`rollback` or `restore`), `actions`, `sinceMs`, `reason`, and `players` or a `radius` |
| Win-back | `name`, `audience` (`awayDays`, `minOnlineMinutes`), `holdoutPercent`, `days`, `commands`, `message`, `announcement` |

- **Inventory.** Each change is `{"slot": 0, "item": {"material": "minecraft:diamond", "amount": 1}}`. `"item": null` clears the slot. To keep an item's data, send back the `snbt` you read. The player must be online.
- **LuckPerms.** Added nodes can have `expiryEpochSec` and `contexts`. `remove` takes node names, or `{"node": "...", "contexts": {}}` for one exact context. A name alone removes the node in every context.
- **CoreProtect.** Execute also needs `confirmMatchedRows`, equal to `diff.matchedRows`. `untilMs` has no effect, `y` is refused, and players must be names. See the [rollback rules](../../admin/coreprotect/#roll-back-or-restore).
- **Win-back.** Execute starts the campaign. See the [campaign limits](../../admin/winback/#start-a-campaign).

## Results

Use `operationId` to track a change in the audit log. Preview and reconcile requests have their own response formats.

```json
{
  "operationId": "7c9e6679-7425-40de-944b-e07fc1f90ae7",
  "status": "succeeded",
  "replayed": false,
  "after": { "online": true, "frozen": false, "location": null },
  "errorCode": null,
  "errorMessage": null
}
```

`after` depends on the action. The sample is shortened.

| HTTP | `status` | What to do |
| --- | --- | --- |
| 200 | `succeeded` | Nothing. The change is done |
| 200 | `applied` or `not_applied` | Nothing. Someone settled this operation earlier |
| 202 | `pending` | Send the same request again later. After three minutes, [settle it](#settle-an-unknown-result) |
| 502 | `failed` | Nothing changed. Fix the `errorCode`, then use a new key |
| 504 | `unknown` | It may have run. [Settle it](#settle-an-unknown-result) before you try again |

Common `errorCode` values are `player_offline`, `kick_cancelled`, `teleport_refused`, `command_not_allowed`, `unknown_command` and `agent_unavailable`.

## Retry safely

Create one UUID `idempotencyKey` for each change and store it before you send the request.

- **No answer.** Send the same key and body with the same token. If the change was recorded, you get its result with `replayed: true` and it does not run again.
- **New change.** Use a new key, also when only the server differs. A key used for something else returns `idempotency_key_reused`, or the old result if only the server differs.
- **Failed.** The key keeps returning the same failure. Use a new one.
- **Refused before it was recorded.** With 400, 403, 409 or 422, this request changed nothing. Fix the cause first.

Give your HTTP client a timeout of at least 90 seconds, because a rollback alone may take 60.

### Settle an unknown result

A `pending` or `unknown` operation blocks further changes to the same target with 409 `unresolved_operation`. Set `OPERATION_ID` to the original response's `operationId` and ask the game server for its result.

```sh
curl -sS "$ADMIN/audit/operations/$OPERATION_ID/reconcile" \
  -H "Authorization: Bearer $FIKA_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{ "outcome": "ask_agent", "note": "Backend timeout" }'
```

This never runs the action again. It returns the operation with `status` `applied` or `not_applied`. A `pending` operation must be at least three minutes old.

If you get `agent_outcome_unknown`, a person must check in game and send `applied` or `not_applied` as the `outcome`. Do not automate that choice.

## Errors

A request that fails before a change is recorded returns `error` instead of `status`. Some errors add `message` or fields such as `permission`, `serverId` or `operationId`. Check `error`, not the text.

```json
{ "error": "capability_missing", "capability": "luckperms", "serverId": "srv-k3x9qa" }
```

| HTTP | `error` | Cause |
| --- | --- | --- |
| 400 | `invalid_json`, `invalid_request` | The body or a parameter is wrong. `issues` names the field |
| 400 | `filter_too_broad` | The CoreProtect search needs a player, radius, material or entity |
| 400 | `confirmation_mismatch` | `confirmMatchedRows` differs from the preview |
| 403 | `forbidden` | The token lacks the permission or the server |
| 403 | `command_not_allowed` | The command is not on the server's list |
| 403 | `addon_not_entitled` | FikaAdmin has no valid [license](../../admin/license/) |
| 404 | `server_unknown` | The server is offline or the ID is wrong |
| 404, 410 | `plan_not_found`, `plan_expired` | Create a new preview |
| 409 | `plan_stale` | The data changed after the preview. Create a new one |
| 409 | `capability_missing` | That server lacks FikaAdmin or the needed plugin |
| 409 | `player_offline` | An inventory edit needs an online player |
| 409 | `unresolved_operation`, `idempotency_key_reused` | See [retry safely](#retry-safely) |
| 413 | `payload_too_large` | The body is over 16 KiB |
| 422 | `nothing_to_change` | The preview matches the current state |
| 429 | `rate_limited` | More than about 50 requests per second, shared with the dashboard. Wait for `Retry-After` |
| 500 | `audit_outcome_unrecorded` | The change was sent, but its result was not saved. Settle the `operationId` |
| 502, 503, 504 | `agent_error`, `agent_unavailable`, `agent_timeout` | The game server could not answer a read. No change was sent |
| 503 | `audit_unavailable` | The audit log cannot be written, so changes are refused |

A 504 with `status: "unknown"` may have changed something. A 504 with an `error` did not.

The audit log records token changes as `service:` and the token's name. See the [audit log](../../admin/audit/#audit-log).
