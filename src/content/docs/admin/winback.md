---
title: Win-back campaigns
description: Reward players who return after a long absence and measure whether the reward made a difference.
sidebar: { order: 6 }
---

A win-back campaign picks players who stopped playing and gives them a reward when they return. A random part of them gets nothing. Comparing both groups shows how many players came back because of the reward and how many would have come back anyway.

## Prepare the server

Add the first word of each reward command to `console.allowed-commands` in `plugins/FikaAdmin/config.yml` on the game server. To announce campaigns on Discord, set the webhook too.

```yaml
console:
  allowed-commands:
    - crate
win-back:
  discord-webhook-url: "https://discord.com/api/webhooks/<id>/<token>"
```

Run `/fikaadmin reload`. Keep the webhook private. Starting a campaign needs `admin.winback.manage`.

## Start a campaign

1. Open **FikaAdmin** → **Win-back** and select **New campaign**. Only admins see its name.
2. Under **Who to invite**, set the days away (7 to 365) and the hours played before.
3. Under **What they get**, add up to five commands, a message or both. The console runs the commands. `{player}` and `{uuid}` are replaced in commands, but not in the message.
4. Choose how long it runs (7, 14 or 30 days) and the share to hold back (10, 20, 30 or 50%).
5. Select **Preview players**, check the numbers and select **Start campaign**.

![A win-back campaign with 207 sample players in the reward group and 52 held back.](../../../assets/winback.png)

A campaign needs at least 10 matching players. If more than 500 match, FikaAdmin picks 500 at random. Each server runs one campaign at a time and keeps the last 50.

A Discord announcement goes out once, as soon as the campaign starts. It lists the players who have a reward waiting. It pings nobody and never names the other group.

## How rewards arrive

A player gets the reward about two seconds after their first join during the campaign. If they leave before that, they get it at the next join. Players who are online when you start count from their next join.

FikaAdmin never sends a reward twice. If a command fails or the server stops in the middle, the page shows **Failed** or **Unknown**. Check the server log, then give what is missing by hand.

Player names with spaces or unusual characters do not work with `{player}`. Use `{uuid}` if your players join with such names.

## Read the result

The page compares the share of each group that came back and shows the likely range of the difference. It calls the result clear only when that range does not include zero. Small groups rarely give a clear answer.

**Stayed** means the player joined again on a later day within a week. FikaAdmin fills it in once that week has passed.

**Stop** ends the campaign early. Results stay, but you cannot restart it.
