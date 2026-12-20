---
title: Publish your first leaderboard
description: Give players a public playtime leaderboard while keeping your FikaAnalytics dashboard private.
sidebar:
  order: 1
---

FikaLeaderboards comes with [FikaAnalytics](../../analytics/setup/). You can publish a board in Local or Remote mode without installing another JAR. Start with the built-in **Playtime** board and one game server.

## Enable the public port

Edit the existing sections in `plugins/FikaAnalytics/config.yml`. Keep your other settings. If you already grant staff write permissions, add `leaderboards.manage` to that list.

```yaml
embedded-web:
  enabled: true
  bind-host: "127.0.0.1"
  port: 8804
  write-permissions: [leaderboards.manage]

leaderboards:
  public-web:
    enabled: true
    bind-host: "127.0.0.1"
    port: 8805
    public-url: ""
```

This example puts both services on the same machine. In Remote mode, set the write permission on the dashboard host and enable the public port on the node that serves the rankings.

**Keep port 8804 private.** Anyone who can open the dashboard gets its configured write permissions. Set a strong `embedded-web.password` before granting access and use a private network or SSH tunnel. Only port 8805 serves the public site.

Restart the server after changing `enabled`, `bind-host` or `port`. Run `/fikaanalytics status` and check **Public leaderboards**. If it reports a port conflict, choose an unused port and restart.

## Publish Playtime in Studio

1. Open **Operations** > **Leaderboards** in the private dashboard and select **Appearance**.
2. Turn on **Enable public site**, then select **Add server**. Use the game server's `server-id`. If that setting is empty, read `plugins/FikaAnalytics/server-id.txt` on the game server.
3. Enter a display name and select **Save settings**. Only add servers whose data you intend to publish. The **All servers** scope combines this list and excludes Velocity proxy sessions.
4. Under **Boards**, switch on **Playtime**. Leave the other boards hidden for now.
5. Select **Refresh data**. Allow about a minute for the first results. A player needs some active playtime on the selected server to appear.

![A sample public playtime leaderboard with a podium and monthly rankings.](../../../assets/playtime.png)

## Test before sharing

On the machine running the public service, open `http://127.0.0.1:8805/fika-leaderboards/boards/playtime` in a private browser window. From another machine, use a tunnel to port 8805. Check the displayed names and open a player profile to review the activity visitors can see.

To publish over HTTPS, point a dedicated hostname at your reverse proxy. Forward the entire origin to port 8805, preserve the original `Host` header and respect the server's cache headers. The page also needs assets and API routes outside the board path.

Set `leaderboards.public-web.public-url` to the HTTPS origin alone, such as `https://top.example.net`, and run `/fikaanalytics reload`. Setting **Custom domain** in Studio does not configure DNS or TLS.

| Page | Example path on your public hostname |
| --- | --- |
| First visible board | `/fika-leaderboards` |
| Playtime | `/fika-leaderboards/boards/playtime` |
| Public player profile | `/fika-leaderboards/players/Alex` |

Select **Open public site** in Studio or visit the public hostname from outside your network. A visitor should see the rankings without a dashboard login. If you get HTTP 421, compare the forwarded `Host` header with `public-url`.

To take a board down, turn it off under **Boards**. To hide all boards at once, clear **Enable public site** and save. See [ranking rules and privacy](../customization/) before publishing additional stats.
