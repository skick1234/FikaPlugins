---
title: License and activation
description: Where the key goes, what happens offline, and how to move FikaAdmin to another server.
sidebar: { order: 2 }
---

One license covers one network, which means all servers that share one FikaAnalytics database and `workspace-id`. The number of servers is not limited. Only the server that hosts the dashboard needs the key. The license does not expire.

## Where the key comes from

- **Inside the JAR.** Some marketplaces add your key when you download the file. Leave `license.key` empty. Do not share the JAR, because it contains your key.
- **In the configuration.** Enter the key in `license.key` in `plugins/FikaAnalytics/config.yml`, not in the FikaAdmin folder. This key takes precedence over the one in the JAR.

The server reads the key only when it starts. After you change it, restart. A reload does not apply it.

## Activation

The first online start activates the license for that installation and its `workspace-id`. After that, the plugin contacts `license.skick.xyz` once each time the dashboard server starts. It never checks again while the server runs, so a license problem cannot lock FikaAdmin in the middle of a session.

The request contains your license key, a public key made for this installation and a hash of the `workspace-id`. It contains no player data or server name.

## Start without a connection

If the license service cannot be reached at startup, FikaAdmin uses the last signed grant for up to 72 hours after it was issued. `/fikaanalytics status` shows the exact deadline. Restarting does not extend it.

A server that is already running keeps FikaAdmin for as long as it runs, even without a connection. A first start always needs a connection. If FikaAdmin locks because the service was unreachable, restart once the connection works.

FikaAnalytics and FikaLeaderboards never depend on the license.

## Move to another server

**If you still have the files,** stop the old server and move the whole `plugins/FikaAnalytics/` folder. Keep the same `workspace-id`. The file `license-identity.key` carries the activation, so nothing else is needed. Never run two copies of this folder.

**If you lost the files or start a new installation,** ask the seller to reset your license. You get a new key or download the JAR again, depending on where you bought it. The old key stops working at the next online start.

Changing `workspace-id` counts as a new installation and also needs a reset. Never edit `license-identity.key`.

## After a refund

A refund or chargeback ends the license. FikaAdmin keeps working until the dashboard server restarts, then locks at the next online start. FikaAnalytics, your statistics and the stored audit log stay. If you buy again, use the new key.

## Status messages

Run `/fikaanalytics status` on the dashboard server.

| Message | What to do |
| --- | --- |
| `active for this run` | Nothing. The license works. |
| `waiting for license.key or the license inside the FikaAdmin JAR` | Add the key and restart, or download the JAR again. |
| `is not a complete license key` | Copy the whole key again, then restart. |
| `answered invalid_license` | Check the key for missing characters. After a reset, use the new key. For a new purchase, wait a few minutes and restart. |
| `answered activated_elsewhere` | The license belongs to another installation or `workspace-id`. Restore the old folder or ask for a reset. |
| `answered revoked` | The license ended. Contact the seller. |
| `no_entitlement` or `expired` with `network` or `unavailable` | Allow HTTPS to `license.skick.xyz` and restart. |
| `not_yet_valid` | Correct the clock of the machine and restart. |
| `idle, this server does not serve the panel` | Normal on the other servers of a network. |

When you ask for help, send the `License:` line. It never contains the key.
