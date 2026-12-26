---
title: Custom pages
description: Ship your own JavaScript and CSS for a dashboard page that needs more than charts, tables and forms.
sidebar: { order: 4 }
---

Use this only when [Java pages](../dashboard-pages/) cannot do the job, for example for a live view. Your code runs inside the dashboard with the rights of the person who opened it. Owners must trust your plugin.

## Register the page

```java title="src/main/java/example/LivePage.java"
package example;

import java.util.List;
import vn.fika.analytics.api.AddonWeb;

final class LivePage {
    static AddonWeb.Addon addon(String version) {
        String view = "live-info.view";
        var page = AddonWeb.DashboardPage.module("live", "Live info", view, null);
        var dashboard = new AddonWeb.Dashboard("Live info", List.of(page)).withModule(LivePage.class);
        return new AddonWeb.Addon("live-info", version, AddonWeb.Tier.FREE,
            List.of(new AddonWeb.Permission(view, true)), List.of(), dashboard);
    }
}
```

`withModule` takes a class from your plugin, so the dashboard can find the files in your JAR.

## Add the files

Put both files in your resources, even if the CSS is empty. The folder name is the addon ID.

```js title="src/main/resources/fika-ui/live-info/index.js"
import { pageHeader } from "/studio/sdk.js";
import { h } from "/studio/design.js";

export default {
  registration: { addonId: "live-info" },
  pages: {
    live(root, host) {
      const server = host.servers.find(item => item.serverId === host.serverId);
      const time = h("p", { class: "live-info__time" });
      const show = () => { time.textContent = new Date().toLocaleTimeString(); };
      show();
      const timer = setInterval(show, 1000);
      host.signal.addEventListener("abort", () => clearInterval(timer), { once: true });
      root.append(pageHeader(server?.serverName ?? host.serverId, null), time);
    }
  },
  playerTabs: {}
};
```

```css title="src/main/resources/fika-ui/live-info/index.css"
.live-info__time { font-size: 2rem; }
```

Restart the server and reload the browser. The page is at `#/addons/live-info/live`.

- Page names in `pages` must match the page IDs in Java.
- The dashboard serves only `index.js` and `index.css`, up to 2 MiB each. Bundle other code and images into them.
- `host.serverId` is the selected server. The page starts again when it changes.
- `host.signal` aborts when the person leaves the page. Stop timers and requests then.
- Start every CSS class with your addon ID, so it cannot change other pages.
- Load data from [your own routes](../dashboard-pages/#your-own-http-routes), and check permissions there. For writes, a Java form is easier because it already handles request protection.
- Never put secrets in these files.

:::caution[This part can change]
`/studio/sdk.js` and `/studio/design.js` have no published type definitions yet. The [compatibility rules](../addons/#compatibility) cover the Java SDK, not these two modules. Import as little from them as you can and test your page with each FikaAnalytics update.
:::
