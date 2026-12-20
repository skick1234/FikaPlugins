---
title: Install FikaAdmin
description: Connect FikaAdmin to a private FikaAnalytics dashboard and check the license before granting staff access.
sidebar: { order: 1 }
---

FikaAdmin adds moderation, console access and an audit log to the private FikaAnalytics dashboard. Start with read-only access so you can verify the connection without changing a player's data.

## Install the add-on

1. Set up [FikaAnalytics](../../analytics/setup/) on Paper, Leaf or Folia 1.20.6 or later with Java 21 or later.
2. Stop the server. Put the FikaAdmin JAR in `plugins/` alongside FikaAnalytics. On a [network](../../analytics/network/), install both JARs on the dashboard host and every game server you want to manage. FikaAdmin does not run on Velocity.
3. If you use CoreProtect or LuckPerms, install it on the game servers where you need those tools. Both are optional.
4. On the dashboard host, open `plugins/FikaAnalytics/config.yml`. Keep `embedded-web.write-permissions` empty. Set a strong `embedded-web.password` before sharing access.

Keep the default listener at `127.0.0.1:8804` behind a private tunnel or a secured HTTPS reverse proxy. An empty password lets anyone who can reach the dashboard read sensitive data, including the console.

## Activate the dashboard host

One license covers the managed servers on a network sharing a database. Only the dashboard host needs the license.

- If the marketplace supplied a JAR with a license, leave `license.key` empty in the **FikaAnalytics** configuration.
- If you received a separate key, enter it in `license.key` on the dashboard host. This value takes precedence over the JAR.

Allow outbound HTTPS to `license.skick.xyz` for first activation. Start the servers. The dashboard host checks the license once per run. Changing the key requires a restart.

## Verify the installation

Run `/fikaanalytics status` on the dashboard host. Look for `active for this run`. Unlock the dashboard and open **FikaAdmin** then **Audit log**. An empty log is normal before the first change. Open an online player's profile and check the **Moderation** tab for the intended server.

If status reports `locked until restart`, check the license source and the reason shown. Fix the issue and restart the host. During a service outage the host can start from a valid cached grant for up to 72 hours after issuance. Restarting does not extend that window.

Next, [grant only the actions your staff needs](../permissions/).
