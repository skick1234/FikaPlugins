---
title: Commands, permissions and settings
description: Look up commands and permissions, change settings in the browser or on disk and see what needs a restart.
sidebar: { order: 7 }
---

## Commands

| Command | Result | Permission |
| --- | --- | --- |
| `/fikaanalytics status` | Collection, storage, dashboard and network health | `fikaanalytics.command.status` |
| `/fikaanalytics reload` | Apply edits to `config.yml` and `metrics.yml` | `fikaanalytics.command.reload` |
| `/fikaanalytics backup` | Back up the H2 database now | `fikaanalytics.command.backup` |
| `/fikaanalytics player <name or UUID>` | A player's last seen time and activity over the last seven days on this server | `fikaanalytics.command.player` |
| `/fikaanalytics privacy` | Show, hide or restore your own public profile | `fikaanalytics.command.privacy` |

Operators have the first four. `fikaanalytics.admin` grants those four together. Everyone has the privacy command. These permissions give no access to the dashboard.

For an offline player, `player` needs the full UUID with hyphens.

### With Velocity

On the proxy, use `/fikaproxy` with the same subcommands. `/fikaserver` always reaches the game server. When both run the plugin, a player's `/fikaanalytics` command goes to the game server, except `privacy`, which the proxy can answer. Grant proxy permissions in your proxy's permission plugin.

## Change settings

You have two ways, with the same result:

- **In the browser.** Select a server and open **Settings**, the icon with two sliders in the header. This needs a dashboard password and the `analytics.settings.manage` permission, which the default `write-permissions: ["*"]` includes. Saving applies the change at once.
- **On disk.** Edit `config.yml` or `metrics.yml`, then run `/fikaanalytics reload`. `metrics.yml` can only be edited on disk.

If a value is wrong, reload says `Reload rejected`, names the key and keeps the running settings.

| Applies at once | Needs a restart |
| --- | --- |
| Server name, AFK time, write interval | Mode, workspace, server ID |
| Vault balances, player countries | All database settings and the backup interval |
| Dashboard password, write permissions, API tokens, public URLs | Turning a web page on or off, its address and port |
| Alerts, Tebex, telemetry | Query limits, cache time, network key, license key |
| Everything in `metrics.yml` | |

After a reload, `Still running the old value until restart` lists changes that wait. If you change the address or port of the dashboard, its password and permissions wait for the restart too.

Changing the password signs everyone out. The time zone [stays fixed once the database holds player activity](../setup/#install-the-plugin).
