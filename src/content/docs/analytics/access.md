---
title: Reach the dashboard
description: Open the private dashboard through SSH, an HTTPS reverse proxy or a Pterodactyl allocation.
sidebar: { order: 3 }
---

The dashboard listens on `127.0.0.1:8804`, which only the same machine can reach. Choose one way to open it from outside. Set `embedded-web.password` before you start. Without a password, everyone who reaches the dashboard can read all of it, and nobody can change anything in the browser.

| Your setup | Use |
| --- | --- |
| You have SSH access and few staff | [SSH tunnel](../setup/#open-the-dashboard) |
| Staff need a normal web address | HTTPS reverse proxy |
| The server runs on Pterodactyl or a similar panel | An extra allocation |

## HTTPS reverse proxy

Give the dashboard its own hostname. A path such as `example.net/stats` does not work. Set the public address in `config.yml`, then run `/fikaanalytics reload`.

```yaml
embedded-web:
  public-url: "https://stats.example.net"
```

With Caddy, which also gets the certificate:

```text
stats.example.net {
  reverse_proxy 127.0.0.1:8804
}
```

With nginx, inside a `server` block that already handles HTTPS:

```nginx
location / {
  proxy_pass http://127.0.0.1:8804;
  proxy_set_header Host $host;
}
```

The proxy must keep the original `Host` header. FikaAnalytics ignores `X-Forwarded-*` headers. Block direct access to port 8804 in your firewall.

### Limit password attempts

After five wrong passwords from one address, FikaAnalytics refuses every attempt from that address for up to 15 minutes, even with the right password. Behind a proxy, it sees only the proxy's address. One person can therefore lock the login for everyone. People who are already signed in are not affected.

Limit requests for each visitor in the proxy, above all to `/api/v1/auth/unlock`. With nginx, add the first line to the `http` block and the location next to the one above:

```nginx
limit_req_zone $binary_remote_addr zone=fika_unlock:1m rate=1r/m;

location = /api/v1/auth/unlock {
  limit_req zone=fika_unlock burst=2 nodelay;
  limit_req_status 429;
  proxy_pass http://127.0.0.1:8804;
  proxy_set_header Host $host;
}
```

This slows down guessing, but a patient visitor or several addresses can still cause a lockout. To prevent that, let only staff addresses or a VPN reach the hostname.

## Pterodactyl

Inside a container, `127.0.0.1` means the container itself, so the browser cannot reach the default address.

1. Ask for one more allocation. The public leaderboard needs another one.
2. Set `embedded-web.port` to the allocated port and `embedded-web.bind-host: "0.0.0.0"`.
3. Set a password. Other containers on the same machine may reach the port even if the internet cannot.
4. Restart the server and open `http://<node address>:<port>`. This connection has no encryption, so put a reverse proxy in front of it or limit it to a private network.

If you get only one allocation and no SSH access, that server cannot show the dashboard. Host it on another server in your [network](../network/).

A database on the Pterodactyl machine is usually reachable at `172.18.0.1`, not `127.0.0.1`. The database must listen on that address and accept the container's address.

## Public leaderboards

The public site has its own port, 8805 by default, and its own settings under `leaderboards.public-web`. Use a second hostname for it. Never point a public hostname at port 8804. See [publish your first leaderboard](../../leaderboards/setup/).
