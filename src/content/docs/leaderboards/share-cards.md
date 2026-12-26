---
title: Share cards
description: Design the images players share, add your server address and offer a season recap.
sidebar: { order: 3 }
---

Every public profile has a **Share card** button. It creates a 1200 × 630 PNG that players can download and post.

![A sample player card with playtime, best rank and the server address.](../../../assets/share-card.png)

## Design player cards

Open **Leaderboards**, then **Share cards**. Three designs are ready to use, and you can keep up to eight.

1. Choose a template or select **New template**.
2. Pick a background or upload a PNG, JPEG or WebP. Your browser crops it to the card size.
3. Show the character in 3D, in 2D, as a head or not at all. Drag it and the statistics into place.
4. Choose one to four statistics and the ranking period.
5. Select **Save template**.

**Default template** puts a design first. A rank appears only if its board is public and has the period you chose. Otherwise the card says **Unranked**.

## Design place cards

If a plugin sends places, choose the type under **Profile**, such as a land. **Spotlight** puts ranks below the name, and **Banner** puts them side by side. You can hide the owner's name. **Restore defaults** brings back the plugin's own design and deletes your uploads for that type.

## Print your server address

Under **Appearance**, enter **Join address on cards**, such as `cards.example.net`. It appears on every card and link preview, and it is public. You can add a port. IP addresses are not accepted.

Use a hostname only for cards and point it at your server in DNS. Then add it as a [campaign](../../analytics/reports/#campaigns) to count the players that cards bring in.

## Season recap

Players who were active in the current or last [season](../customization/#seasons) also get a **Season recap** card. It shows their playtime, active days and best rank in that season. You do not need to set it up. Ranks need a public board with the season period.

## Link previews

When someone posts a board or profile link on Discord, the server creates a preview image. It does not use your card templates. Previews need `leaderboards.public-web.public-url` and always use English text.

Images that players downloaded, and previews that Discord saved, stay outside your control.
