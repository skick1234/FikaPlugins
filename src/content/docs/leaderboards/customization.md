---
title: Ranking rules and privacy
description: Choose what each board measures, set up seasons, design share cards and let players control their public profiles.
sidebar:
  order: 2
---

After [publishing your first board](../setup/), open **Operations** > **Leaderboards** in the private dashboard. The built-in boards cover playtime, PvP kills, mob kills and blocks broken.

## Pick the right calculation

In **Boards**, choose **Edit** for an existing board or **Add board** for a new one. Choose a short URL slug carefully. You can change the display name later, but the slug stays fixed.

| What you want to rank | Calculation | Example |
| --- | --- | --- |
| Activity over a period | Total for the period | Blocks broken this month |
| Best day for a counter | Highest daily total | Most mob kills in a single day this week |
| Most recent measurement | Last value in the period | A level recorded by another plugin |
| Personal record | Highest value in the period | Best kill streak this season |

A player who breaks 20 blocks on Monday and 35 on Tuesday has a weekly total of 55 and a highest daily total of 35. Playtime excludes AFK time. Players with equal scores share a rank, so the next ranks can read 1, 2, 2, 4.

Select **Period** and **Scope**, then enable **Publish this board** and save. Use **Sort order** to put your main board first. The public homepage opens the first visible board that supports the selected period.

- Daily, weekly and monthly boundaries follow the workspace `timezone`. Weeks start on Monday. Changing the display timezone does not move the cutoff.
- For seasonal rankings, add dates under **Seasons**. Seasons cannot overlap. Between seasons the board shows the latest completed season.
- All-time rankings include the available history. Use **Every minute** for the main board or **Every 5 minutes** for less frequently viewed boards.

### Other data sources

A custom player metric appears in **Metric** after its provider sends data. Only publish stats you intend visitors to see. For example, a balance board makes player balances public.

If an integration supplies cities or venues, select its place metric. These boards use the latest data from the integration. The editor hides calculation, period, format and refresh controls. Selecting a place opens its own profile.

## Style the site and share cards

In **Appearance**, set the display name, theme and accent color, then select **Save settings**. Upload a PNG, JPEG or WebP logo up to 256 KiB. Uploading or removing a logo takes effect immediately.

In **Share cards**, save up to eight player templates with one to four stats each. Choose a **Default template** to show it first. For a board rank to appear, publish the board and enable the template's period.

On a public profile, choose **Share card** and **Download PNG** to test the 1200 × 630 image. Discord link previews use a separate image. Set the public HTTPS origin in `leaderboards.public-web.public-url` to include the preview URL.

## Protect player privacy

Players with `fikaanalytics.command.privacy` can manage their own visibility in game.

| Command | Effect |
| --- | --- |
| `/fikaanalytics privacy` | Check visibility. |
| `/fikaanalytics privacy hide` | Hide the profile, rankings, skin and share cards. |
| `/fikaanalytics privacy show` | Read the warning before opting back in. |
| `/fikaanalytics privacy show confirm` | Confirm within 30 seconds of the previous command. |

To keep a staff or test account off the site, enter its UUID under **Excluded players**. A player cannot override an administrator's exclusion. Hiding a player also hides places they own. Existing downloads and previews saved by other services can remain visible.

## Troubleshoot a board

| Symptom | What to check |
| --- | --- |
| Board missing | Check that the site is enabled, the board is published and the selected server and period are in scope. |
| No rows | Confirm the game server ID and choose a period with activity. Select **Refresh data** and wait for a new snapshot. |
| Player missing after opting back in | Check the exclusion list and wait for the next refresh, normally up to five minutes. |
| Default skins | Check **Show player skins and avatars** in Appearance. A failed skin request falls back to a default skin. |
| Old results | A warning appears after 15 minutes. Run `/fikaanalytics status` and check database connectivity before requesting another refresh. |
