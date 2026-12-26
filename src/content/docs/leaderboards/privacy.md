---
title: Player privacy
description: Let players hide their profile, exclude staff accounts and know which copies you cannot remove.
sidebar: { order: 4 }
---

A public profile shows a player's name, playtime, active days, streaks and their ranks on public boards. It never shows IP addresses, sessions or anything from the staff dashboard.

## Players hide themselves

Everyone can use these commands by default. The permission is `fikaanalytics.command.privacy`.

| Command | Effect |
| --- | --- |
| `/fikaanalytics privacy` | Shows whether the profile is public |
| `/fikaanalytics privacy hide` | Hides the profile, ranks, skin and share cards |
| `/fikaanalytics privacy show` | Explains what becomes public again |
| `/fikaanalytics privacy show confirm` | Confirms within 30 seconds |

Hiding works at once, on every server that shares the database. It also hides places the player owns and their values in placeholders. After `show confirm`, the player returns within five minutes.

Hiding does not delete anything. Staff still see the player in the private dashboard.

If you run only a proxy with the plugin, players can still use the command there.

## Staff exclude players

Under **Leaderboards**, open **Excluded players** and enter the full UUID with hyphens. Use this for staff and test accounts. It applies to the selected server only, and the player cannot undo it.

This list is separate from [report exclusions](../../analytics/reports/#exclude-bots-and-test-accounts), which only affect the private dashboard.

## Search engines and copies

Public pages ask search engines not to index them. Images that people downloaded and previews that Discord saved remain after a player hides their profile. If you put a CDN in front of the site, keep the server's cache headers. Otherwise it may keep showing hidden players.
