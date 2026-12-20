---
title: Staff permissions
description: Allow specific moderation actions, restrict remote commands and confirm changes in the audit log.
sidebar: { order: 2 }
---

Everyone who unlocks the dashboard shares the same browser permissions across the network. The audit log records browser actions as `config`. It cannot identify individual staff members. Restrict dashboard access to people you trust with all enabled actions and read access to logs and player data.

## Grant one action

To let staff warn players, edit the existing `embedded-web` section in `plugins/FikaAnalytics/config.yml` on the dashboard host. Keep the password and other settings intact. Replace just the permission list.

```yaml
embedded-web:
  write-permissions:
    - admin.players.warn
```

Run `/fikaanalytics reload` on the host. Open **Moderation** on a player profile. Check that staff can issue a warning but cannot kick the player. To revoke all dashboard writes, set `write-permissions: []` and reload again. Avoid `"*"`, which grants every write permission across add-ons.

| Action | Permission |
| --- | --- |
| Warn or kick | `admin.players.warn` or `admin.players.kick` |
| Freeze and unfreeze | `admin.players.freeze` |
| Teleport | `admin.players.teleport` |
| Edit inventory or Ender Chest | `admin.players.inventory.edit` |
| Roll back or restore blocks | `admin.coreprotect.rollback` or `admin.coreprotect.restore` |
| Edit LuckPerms nodes | `admin.luckperms.edit` |
| Run listed console commands | `admin.console.execute` |
| Resolve an uncertain result | `admin.audit.reconcile` |

## Allow one console command

1. Add `admin.console.execute` to the dashboard's list and run `/fikaanalytics reload`.
2. On the target game server, edit `plugins/FikaAdmin/config.yml`.

```yaml
console:
  allowed-commands:
    - list
```

3. Run `/fikaadmin reload` on that server. The command requires `fikaadmin.command.reload`, granted to operators by default.
4. In **Live console**, choose the target server and run `list`. Check the result in **Audit log**.

Only enter command roots, without slashes or arguments. Allowing a root also allows its subcommands. Avoid granting `admin.console.execute_any`, which skips the dashboard's list check. The target still enforces its own list. Set `allowed-commands: []` and reload FikaAdmin to disable remote commands on that server.

If a command times out, [check the outcome before trying again](../operations/#resolve-an-uncertain-result).
