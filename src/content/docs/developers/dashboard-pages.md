---
title: Add dashboard pages
description: Show statistics, charts, tables and forms in the private dashboard from Java, without writing any web code.
sidebar: { order: 3 }
---

Your plugin describes a page in Java and the dashboard draws it. It gets the right theme, language and mobile layout. Install the plugin on the server that hosts the dashboard.

## A page with charts

```java title="src/main/java/example/HostInfoPlugin.java"
package example;

import static vn.fika.analytics.api.DashboardUi.*;

import java.util.List;
import org.bukkit.plugin.java.JavaPlugin;
import vn.fika.analytics.api.AddonWeb;
import vn.fika.analytics.api.FikaAgentSdk;
import vn.fika.analytics.api.FikaAnalyticsProvider;

public final class HostInfoPlugin extends JavaPlugin {
    private static final String ID = "host-info";
    private static final String VIEW = "host-info.view";
    private FikaAgentSdk sdk;

    @Override
    public void onEnable() {
        var page = new AddonWeb.DashboardPage("summary", "Summary", VIEW, HostInfoPlugin::summary);
        var addon = new AddonWeb.Addon(ID, getPluginMeta().getVersion(), AddonWeb.Tier.FREE,
            List.of(new AddonWeb.Permission(VIEW, true)), List.of(),
            new AddonWeb.Dashboard("Host info", List.of(page)));
        sdk = FikaAnalyticsProvider.get();
        sdk.registerWebAddon(addon);
    }

    private static AddonWeb.Response summary(AddonWeb.Request request, AddonWeb.Context context) {
        String server = request.selectedServerId();
        return AddonWeb.Response.dashboard(
            stats("Today", List.of(new AddonWeb.Stat("Server", server), new AddonWeb.Stat("Sales", "124"))),
            line("Online", List.of(1767225600000L, 1767225660000L), new Series("Players", List.of(12, 14)))
                .width(Width.HALF),
            bar("Revenue", List.of("Mon", "Tue"), BarMode.GROUPED, new Series("Shop", List.of(4.5, 8)))
                .format(Format.NUMBER, "coins", 2).width(Width.HALF),
            table("Orders", List.of("Item", "Count"), List.of(List.of("Apple", "4"))));
    }

    @Override
    public void onDisable() {
        if (sdk != null) sdk.unregisterWebAddon(ID);
    }
}
```

The page appears in the sidebar under **Host info**. This sample shows fixed numbers. In a real page, load the data for `request.selectedServerId()`, which is the server selected at the top of the dashboard. `context.serverId()` is the server that hosts the dashboard. If your plugin only has local data, throw `AddonWeb.Failure.notFound` for other servers.

The dashboard calls your handler on a background thread, never on the game thread. Copy what you need from Bukkit in advance, or use the right scheduler.

## Sections

A page has 1 to 24 sections.

| Section | Content |
| --- | --- |
| `stats` | 1 to 8 labels with values |
| `table` | Up to 12 columns and 200 rows |
| `line` | Up to 2,048 times in milliseconds, in rising order |
| `bar` | Up to 100 categories, grouped or stacked |
| `rank` | Up to 100 labels with values, in your order |
| `heatmap` | Up to 64 by 64 values |
| `histogram` | Up to 100 ranges of equal width |
| `text` | Plain text up to 4,096 characters |
| `html` | Simple markup up to 16,384 characters |
| `form` | 1 to 32 fields |

- Lines and bars take 1 to 3 series. Use `null` for a missing value.
- Call `format` before `width`. `Format.DURATION` takes seconds, `Format.BYTES` takes bytes and `Format.PERCENT` takes a fraction such as 0.25.
- Labels, cells and `text` always appear as plain text. Put player input there.
- `html` keeps headings, lists, tables, code and `<details>`. It removes links, images, styles and scripts.
- `withVietnamese` adds a translation to pages, groups, sections and fields.

## Forms

A form saves through its own route and needs a separate write permission.

```java title="src/main/java/example/WelcomePages.java"
package example;

import static vn.fika.analytics.api.DashboardUi.*;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import vn.fika.analytics.api.AddonWeb;

final class WelcomePages {
    private static final String VIEW = "welcome.view";
    private static final String MANAGE = "welcome.manage";
    private final Map<String, String> messages = new ConcurrentHashMap<>();

    AddonWeb.Addon addon(String version) {
        var save = AddonWeb.Route.form("message", MANAGE, (request, context) -> {
            var body = request.json();
            var value = body.isJsonObject() ? body.getAsJsonObject().get("message") : null;
            if (value == null || !value.isJsonPrimitive() || value.getAsString().isBlank()
                || value.getAsString().length() > 200) {
                throw AddonWeb.Failure.invalidAt("message", "Enter 1 to 200 characters");
            }
            messages.put(request.param("serverId"), value.getAsString());
            return AddonWeb.Response.empty();
        });
        var page = new AddonWeb.DashboardPage("settings", "Welcome message", VIEW, (request, context) -> {
            String current = messages.getOrDefault(request.selectedServerId(), "Welcome!");
            return AddonWeb.Response.dashboard(
                text("Current message", current),
                form("Change it", save, "Save", Field.input(Input.TEXT, "message", "Message", current, 200).required()));
        });
        return new AddonWeb.Addon("welcome", version, AddonWeb.Tier.FREE,
            List.of(new AddonWeb.Permission(VIEW, true), new AddonWeb.Permission(MANAGE, false)),
            List.of(save), new AddonWeb.Dashboard("Welcome", List.of(page)));
    }
}
```

The sample keeps messages in memory. Save yours to a file or database before you return, because the dashboard then reports success.

- The dashboard hides the form from people without the write permission. Without a dashboard password, that is everyone. With one, the default `write-permissions: ["*"]` includes yours.
- Check every value in the handler, even if the field has limits.
- Text, dates and choices arrive as strings, checkboxes as booleans, and numbers as numbers or `null`.
- Everyone who uses the password shares one identity, so you cannot tell staff members apart.

## Pages for one kind of server

If a page works only where your plugin runs, register a capability on those servers and require it on the page.

```java title="src/main/java/example/Capabilities.java"
package example;

import java.util.Map;
import vn.fika.analytics.api.AddonWeb;
import vn.fika.analytics.api.FikaAgentSdk;

final class Capabilities {
    static void announce(FikaAgentSdk sdk, String version) {
        sdk.registerCapability(new FikaAgentSdk.Capability("my-shop", version, Map.of()));
    }

    static AddonWeb.DashboardPage page(AddonWeb.Handler handler) {
        return new AddonWeb.DashboardPage("shop", "Shop", "my-shop.view", "my-shop", handler);
    }
}
```

The dashboard hides the page for servers without the capability. To read live data on the selected server, [register an RPC handler](../rpc/). Call `unregisterCapability` when you shut down.

## Your own HTTP routes

Add routes to the addon to serve JSON under `/api/addons/<addon ID>/`. The host checks the password, permissions, request size and rate limit before it calls you.

```java title="src/main/java/example/OrderRoutes.java"
package example;

import com.google.gson.JsonObject;
import java.util.List;
import vn.fika.analytics.api.AddonWeb;

final class OrderRoutes {
    static List<AddonWeb.Route> routes() {
        return List.of(AddonWeb.Route.get("servers/{serverId}/orders", AddonWeb.Access.read("my-shop.view"),
            (request, context) -> {
                var body = new JsonObject();
                body.addProperty("serverId", request.param("serverId"));
                return AddonWeb.Response.json(body);
            }).withServerParam("serverId"));
    }
}
```

- Paths use lowercase segments and `{name}` parameters. Name the server parameter with `withServerParam`, so that [API tokens](../../analytics/api/#create-an-api-token) limited to certain servers work.
- Use `Route.write` for changes, with a permission declared as `readOnly = false`.
- A request body can be 16 KiB. Raise it with `withMaxBodyBytes` up to 1 MiB.
- Return errors with `AddonWeb.Failure`, such as `notFound` or `conflict`.
- `context.query` and `context.transaction` run SQL in the FikaAnalytics database on background threads. Use your own tables with your own prefix, and never touch tables that start with `fa_`.
- Your routes are never available on the public leaderboard port.
