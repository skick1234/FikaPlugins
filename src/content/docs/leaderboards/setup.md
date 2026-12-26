---
title: Publish your first leaderboard
description: Give players a public playtime ranking on its own port while the staff dashboard stays private.
sidebar: { order: 1 }
---

FikaLeaderboards is part of the [FikaAnalytics](../../analytics/setup/) JAR, so there is nothing else to install. It publishes nothing until you turn it on. After you publish a board, your website or bot can read it through the [public HTTP API](../../developers/leaderboards-api/).

## Turn on the public port

Edit the existing section in `plugins/FikaAnalytics/config.yml`, then restart the server.

```yaml
leaderboards:
  public-web:
    enabled: true
    bind-host: "127.0.0.1"
    port: 8805
    public-url: ""
```

Run `/fikaanalytics status` and check the `Public leaderboards` line. If it says the port is in use, pick another one and restart.

On a network, any server that shares the database can host the public site. It does not have to be the dashboard server.

:::caution
Only port 8805 is meant for visitors. Keep the dashboard port 8804 private and protect it with a password.
:::

## Publish Playtime

1. On the dashboard server, set `embedded-web.password` and make sure `embedded-web.write-permissions` includes `leaderboards.manage` or `"*"`. Run `/fikaanalytics reload`. Sign in, select the game server and open **Leaderboards**.
2. Under **Appearance**, enter a display name, turn on **Enable public site** and select **Save settings**.
3. Under **Boards**, turn on **Playtime**.
4. Select **Refresh data**. The first results take about a minute.

Each server has its own public site, boards, seasons and share cards. Velocity cannot have one, because rankings use game server data.

![A public playtime leaderboard with sample players.](../../../assets/playtime.png)

## Look at it before you share it

On the server machine, open `http://127.0.0.1:8805/fika-leaderboards` in a private window. From elsewhere, use an SSH tunnel to port 8805. Check the names, then open a profile to see what visitors can read.

## Open it to visitors

1. Point a hostname such as `top.example.net` at your reverse proxy.
2. Forward the whole hostname to port 8805 and keep the original `Host` header. With Caddy:

   ```text
   top.example.net {
     reverse_proxy 127.0.0.1:8805
   }
   ```

3. Set `leaderboards.public-web.public-url: "https://top.example.net"` and run `/fikaanalytics reload`. Link previews on Discord need this address for their images.
4. Open the hostname from another network. You should see the ranking without a login.

The server allows 20 requests per second for each address, with short bursts of up to 40. Leaderboard and profile pages count as well as API requests. Requests above the limit get error 429. Behind a proxy, all visitors share the proxy's address and therefore one limit. Set a lower limit per visitor in the proxy, so that one visitor cannot use it up.

Without a proxy, set `bind-host: "0.0.0.0"` and open the port. The site then has no encryption. On Pterodactyl you need [one more allocation](../../analytics/access/#pterodactyl).

| Page | Path |
| --- | --- |
| First visible board | `/fika-leaderboards` |
| One board | `/fika-leaderboards/boards/playtime` |
| Player profile | `/fika-leaderboards/players/Alex` |
| The site of one server on a network | Add `?serverId=<server ID>` |

If visitors get error 421, the `Host` header does not match `public-url`.

To take one board down, turn it off under **Boards**. To close the whole site, turn off **Enable public site** and save.
