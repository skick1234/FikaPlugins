---
title: FikaAnalytics Java SDK
description: Add the FikaAnalytics SDK to a Paper plugin, record a player metric and follow the thread and compatibility rules.
sidebar: { order: 1 }
---

Use the SDK to send statistics, publish rankings or add pages to the dashboard. The example below records a player's completed quests. It needs a Java 21 Paper plugin project.

## Add the SDK

Use `fika-analytics-api-1.0.0.jar` from the [GitHub release](https://github.com/skick1234/FikaPlugins/releases) that matches your server's FikaAnalytics version. Gradle can download the JAR for you.

```kotlin title="build.gradle.kts"
plugins {
    java
}

repositories {
    maven("https://repo.papermc.io/repository/maven-public/")
    ivy("https://github.com/skick1234/FikaPlugins/releases/download") {
        patternLayout { artifact("v[revision]/[module]-[revision].jar") }
        metadataSources { artifact() }
        content { includeGroup("vn.fika.plugin") }
    }
}

dependencies {
    compileOnly("io.papermc.paper:paper-api:1.20.6-R0.1-SNAPSHOT")
    compileOnly("vn.fika.plugin:fika-analytics-api:1.0.0")
}

tasks.compileJava {
    options.release = 21
}
```

Keep it `compileOnly`. If you put the SDK inside your JAR, your plugin gets its own copy of the classes and cannot find the running FikaAnalytics.

## Record a metric

This plugin counts finished quests.

```yaml title="src/main/resources/plugin.yml"
name: QuestStats
version: '1.0.0'
main: example.QuestStats
api-version: '1.20.6'
folia-supported: true
depend: [FikaAnalytics]
```

```java title="src/main/java/example/QuestStats.java"
package example;

import java.util.UUID;
import org.bukkit.plugin.java.JavaPlugin;
import vn.fika.analytics.api.FikaAgentSdk;
import vn.fika.analytics.api.FikaAnalyticsProvider;

public final class QuestStats extends JavaPlugin {
    private FikaAgentSdk.PlayerMetric quests;

    @Override
    public void onEnable() {
        quests = FikaAnalyticsProvider.get()
            .registerPlayerMetric("quest-stats", "quests", FikaAgentSdk.MetricKind.COUNTER);
    }

    public void questFinished(UUID player) {
        quests.record(player, 1);
    }

    @Override
    public void onDisable() {
        if (quests != null) quests.close();
    }
}
```

Call `questFinished` from your own code. After the next write, open **Metrics** in the dashboard and search for `quests`. To rank it, open **Leaderboards**, then **Boards**, and select **Add board**. It is private until the owner publishes it.

## Choose an SDK method

`FikaAnalyticsProvider.get()` returns the running `FikaAgentSdk`. Store each handle in your plugin and call its `close()` method in `onDisable`.

| Registration | What the handle does |
| --- | --- |
| `registerPlayerMetric` | [Record a counter or gauge](../data/#player-metrics) with `PlayerMetric.record` |
| `registerEntities` | [Replace a ranking of places](../data/#places) with `EntityPublisher.replace` |
| `registerIntegration` | [List a data source](../data/#show-your-plugin-under-integrations) with `Integration.ready` |
| `registerOnboarding` | [Mark a player's first steps](../data/#onboarding) with `Onboarding.complete` |
| `registerEconomy` | [Track prices and transfers](../data/#economy) with `Economy.record` |
| `registerSocial` | [Record contact between two players](../data/#social-contacts) with `Social.contact` |

These registrations use a matching method to unregister instead of a handle.

| Register | Unregister |
| --- | --- |
| [`registerWebAddon`](../dashboard-pages/) for dashboard pages and [HTTP routes](../dashboard-pages/#your-own-http-routes) | `unregisterWebAddon(addonId)` |
| [`registerCapability`](../rpc/#capability) for a feature on a server | `unregisterCapability(id)` |
| [`registerRpcHandler`](../rpc/#a-complete-example) for a call to another server | `unregisterRpcHandler(method)` |

For an interactive dashboard page, [bundle JavaScript and CSS](../custom-pages/) with the addon.

## Work without FikaAnalytics

To make the integration optional, use `softdepend: [FikaAnalytics]`. Put all SDK calls in a separate class and load it only when the plugin is present. Otherwise Java looks for missing classes and your plugin fails to start.

```java title="src/main/java/example/OptionalStats.java"
package example;

import org.bukkit.plugin.java.JavaPlugin;
import vn.fika.analytics.api.FikaAgentSdk;
import vn.fika.analytics.api.FikaAnalyticsProvider;

public final class OptionalStats extends JavaPlugin {
    private AutoCloseable stats;

    @Override
    public void onEnable() {
        if (getServer().getPluginManager().isPluginEnabled("FikaAnalytics")) stats = Stats.open();
    }

    @Override
    public void onDisable() {
        if (stats == null) return;
        try {
            stats.close();
        } catch (Exception error) {
            getLogger().warning("Could not close statistics: " + error.getMessage());
        }
    }

    private static final class Stats {
        static AutoCloseable open() {
            return FikaAnalyticsProvider.get()
                .registerPlayerMetric("optional-stats", "visits", FikaAgentSdk.MetricKind.COUNTER);
        }
    }
}
```

## Rules for every addon

- **IDs.** Choose one addon ID, such as `quest-stats`, and never change it. Use lowercase letters and digits with single hyphens between words. Stored data and board links depend on it.
- **Threads.** `record`, `complete` and `contact` only change memory. Call them from any thread, including Folia region threads. Read your own files and databases on a background thread. Never wait for a `CompletableFuture` on the game thread.
- **Return values.** `true` means the value is in memory and will be saved soon. `false` means it was refused, for example because a buffer is full. A crash can lose the last seconds.
- **Shutdown.** Close every handle and unregister every page in `onDisable`.
- **Servers.** Report an event only on the server where it happened. Two reports of one event count twice.
- **Language.** Labels are English first. Many methods also take a Vietnamese label.
- **Privacy.** Data stays with the server owner. The SDK cannot send it to telemetry, and players who hide their profile stay off public pages without any work from you.

Player metrics and rankings need a game server. They do not work on Velocity.

## Threads and null values

A parameter or result is never `null` unless this table says so. A missing label, ID or list throws `NullPointerException` or `IllegalArgumentException` when you register, so a mistake shows up at startup.

| Call | Thread | `null` |
| --- | --- | --- |
| `FikaAnalyticsProvider.get()` | Any | Never returns `null`. Throws `IllegalStateException` while FikaAnalytics is off. |
| `register...` and `close` | Any. Use `onEnable` and `onDisable`. | `labelVi` can be `null` for onboarding steps, economy categories and social kinds. Places and integration sources need both languages. |
| `PlayerMetric.record`, `Onboarding.complete`, `Economy.record`, `Social.contact` | Any, including Folia region threads | A `null` player or ID returns `false`. It never throws. |
| `EntityPublisher.replace` | A background thread. It checks and copies the images before it returns. | `icon` and `background` can be `null`. The owner UUID cannot. The future completes with `null` on a database thread. |
| `Integration.enabled`, `ready`, `failed` | Any. Call them from one thread at a time. | None |
| `AddonWeb.Handler`, `EventStream` | FikaAnalytics calls them on background threads, several at once. Use thread-safe collections. | Return a response, never `null`. Throw `AddonWeb.Failure` for an error. |
| `Request.param`, `header`, `json` | Inside the handler | `param` throws for a name that is not in the route. `header` returns an `Optional`. |
| `Context.query`, `transaction`, `rpc`, `lapsedPlayers` | Any. Waiting for the result is fine in a handler, never on the game thread. | `capabilities` returns an empty `Optional` if the server is offline. |
| `RpcHandler` with `ASYNC` | A background thread, several at once | `RpcResult.success(null)` is valid. A `null` result counts as an error. |
| `RpcHandler` with `GLOBAL_OR_REGION_SYNC` | The main thread, or the global region thread on Folia. Use the entity or region scheduler before you touch a player or block. Not available on Velocity. | Same as `ASYNC` |

In `AddonWeb` and `DashboardUi`, `labelVi`, `requiredCapability`, `unit`, `decimals`, `maxLength` and starting values can be `null`. Chart values can be `null` where data is missing.

Each ID has one owner. A second `registerPlayerMetric`, `registerEntities`, `registerIntegration`, `registerOnboarding`, `registerEconomy`, `registerSocial`, `registerWebAddon` or `registerRpcHandler` for the same ID throws `IllegalStateException` until the first is closed or unregistered. Only `registerCapability` replaces the earlier one, so that you can update its version or metadata without a gap. Start capability and RPC names with your addon ID to avoid clashes.

## Compatibility

The SDK has the same version as FikaAnalytics. Within 1.x, updates can add classes and methods, but they do not remove or change existing ones. Compile against the oldest version you support.

If you call a method that a server's older FikaAnalytics does not have, Java throws `NoSuchMethodError`. Catch it when a feature is optional, or tell owners which version they need.

Only the classes in `vn.fika.analytics.api` are public. Do not read the database tables or call other classes of the plugin. For database access, use the [SQL views](../../analytics/api/#read-the-database).

Methods for license keys and `AddonWeb.Tier.PAID` are for FikaAdmin. Register your addon as `FREE`.
