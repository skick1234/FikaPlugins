---
title: Staff permissions
description: Limit dashboard actions, allow single console commands and understand the shared staff identity.
sidebar: { order: 3 }
---

Changes in the browser need a [dashboard password](../../analytics/setup/#install-the-plugin). Without one, all of FikaAdmin is read-only.

Everyone who unlocks the dashboard has the same permissions on every server. FikaAdmin has no staff accounts. The audit log shows **Shared password** for all dashboard actions, so it cannot tell you which person acted. Share the password only with people you trust with every action you enable.

In-game permissions such as LuckPerms groups do not affect the dashboard.

## Limit the actions

`embedded-web.write-permissions` defaults to `["*"]`, which allows everything once a password is set. To let staff only warn and kick, list those keys in `plugins/FikaAnalytics/config.yml` on the dashboard server. Keep the other settings.

```yaml
embedded-web:
  write-permissions:
    - admin.players.warn
    - admin.players.kick
```

Run `/fikaanalytics reload`. You can also edit **Write permissions** in the dashboard **Settings**, separated by commas. Anyone with `analytics.settings.manage` can change this list, so leave that key out for staff.

Use `[]` to make the whole dashboard read-only. [API tokens](../../analytics/api/#create-an-api-token) have their own permissions and are not limited by this list.

| Action | Permission |
| --- | --- |
| Warn | `admin.players.warn` |
| Kick | `admin.players.kick` |
| Freeze and unfreeze | `admin.players.freeze` |
| Teleport | `admin.players.teleport` |
| Edit inventory or Ender Chest | `admin.players.inventory.edit` |
| Roll back blocks | `admin.coreprotect.rollback` |
| Restore blocks | `admin.coreprotect.restore` |
| Edit LuckPerms nodes | `admin.luckperms.edit` |
| Run allowed console commands | `admin.console.execute` |
| Skip the dashboard's command check | `admin.console.execute_any` |
| Start and stop win-back campaigns | `admin.winback.manage` |
| Settle an unknown result | `admin.audit.reconcile` |

Reading is always allowed for anyone who can open the dashboard. That includes inventories, the console, chat and command logs in CoreProtect, punishment history and the audit log.

## Allow a console command

Two lists must agree. The dashboard needs `admin.console.execute`, and each game server has its own list of commands. The server list is empty by default, so no command runs from the dashboard until you add one.

1. On the game server, edit `plugins/FikaAdmin/config.yml`.

```yaml
console:
  allowed-commands:
    - list
    - whitelist
```

2. Run `/fikaadmin reload` on that server.
3. Open **Live console**, choose the server at the top and send `list`.

Enter only the first word of a command, without a slash. This also allows everything after it. `whitelist` allows `whitelist add` and `whitelist off`. Some commands can run other commands, such as `execute` and `sudo`. Do not add those.

`"*"` allows every command on that server. `admin.console.execute_any` alone does not, because the server still checks its own list. Set `allowed-commands: []` and reload to turn remote commands off.

[Win-back rewards](../winback/) use the same list.
