---
title: Troubleshooting
description: Match a symptom to its cause and fix problems with data, storage, the dashboard and the network.
sidebar: { order: 11 }
---

Run `/fikaanalytics status` first. It names most problems.

## Dashboard

| Symptom | Fix |
| --- | --- |
| The page does not open | Check the `Web panel` line. By default the dashboard answers only on the server itself. See [reach the dashboard](../access/). |
| The page opens by IP but not by domain | Set `embedded-web.public-url` to the exact address and make the proxy keep the `Host` header. |
| The password is refused | Spaces count. After five wrong tries, wait up to 15 minutes. Behind a proxy, wrong tries by others [count too](../access/#limit-password-attempts). |
| Everything is read-only | Set `embedded-web.password` and check `write-permissions`, then reload. |
| **Settings** does not open | Set a dashboard password and include `analytics.settings.manage` in `write-permissions`. |
| `another FikaAnalytics server already serves the panel` | Set `embedded-web.enabled: true` on one server only. |
| An addon page is missing | Select the right server. The addon must run there, and the page needs its permission. |

## Data

| Symptom | Fix |
| --- | --- |
| A session is missing | Check the server and period filters. Allow about a minute for the write and the cache. |
| Days start at the wrong hour | The database keeps its time zone once it holds player activity. The server log names the zone in use. See [setup](../setup/#install-the-plugin). |
| No TPS | You selected a Velocity proxy. Select a game server. |
| `pending` grows or `dropped` is above 0 | Read the `Sink` and `Local storage` lines. The database is slow or unreachable. |
| Vault balances stopped | The economy plugin answered too slowly. Status gives the reason. Fix the provider and restart, or turn the setting off. |
| No country data | Behind a proxy, turn it on at the proxy. Private addresses have no country. |

## Database and network

| Symptom | Fix |
| --- | --- |
| The plugin rejects the database | Check `SELECT VERSION();`. MariaDB does not work. |
| The driver cannot be downloaded | Allow HTTPS to `repo.maven.apache.org` and check write access to the plugin folder. |
| TLS error | Use a certificate that Java trusts with `verify`, or `require` to encrypt without checking it. |
| The server ID is already in use | Two servers share an ID. Delete the copied plugin folder on the new server and install it fresh. |
| The database serves another workspace | Use the same `workspace-id` everywhere, or a separate database. |
| Old `remote:` section refused | Remove it and use `mode: remote` with a [shared database](../network/). |

## Ask for help

[Open an issue](https://github.com/skick1234/FikaPlugins/issues/new/choose) with the plugin, server and Java versions, the relevant log lines and the matching part of `status`. Remove passwords, tokens, webhook URLs, addresses and player data. Report security problems through [a private advisory](https://github.com/skick1234/FikaPlugins/security/advisories/new).
