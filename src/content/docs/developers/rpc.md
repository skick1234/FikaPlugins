---
title: Capabilities and RPC
description: Announce what your addon supports on each server and call its Java code from a dashboard page with capabilities and RPC.
sidebar: { order: 5 }
---

A dashboard page runs on the server that hosts the dashboard. Use a remote procedure call (RPC) to read live data or perform an action on another server.

- A **capability** tells the dashboard that a server supports a feature.
- An **RPC method** is Java code on that server that a page or route can call.

You do not need RPC to [record statistics](../data/), or if your page only reads data that the host already has. To limit a page to certain servers, a [capability alone](../dashboard-pages/#pages-for-one-kind-of-server) is enough.

## Host and target

| Server | What your addon does there |
| --- | --- |
| Host. It runs the dashboard. | Registers the page with `registerWebAddon` and calls `context.rpc`. |
| Target. It is the server selected in the dashboard. | Registers the capability and the RPC handler. |

Install the same JAR on the host and on every target. One server can be both. Calls to other servers need a [server network](../../analytics/network/) with a shared PostgreSQL or MySQL database. With H2, the host can call only itself.

Only the host can start a call, and only from a page or route handler, because the SDK passes `AddonWeb.Context` only to those handlers. A target cannot call the host or another target.

## A complete example

This plugin asks the selected server for its live player and world counts. [Add the SDK](../addons/#add-the-sdk) to your project. In `plugin.yml`, set `main: example.LiveStatus`, `depend: [FikaAnalytics]` and `folia-supported: true`.

```java title="src/main/java/example/LiveStatus.java"
package example;

import static vn.fika.analytics.api.DashboardUi.stats;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.bukkit.plugin.java.JavaPlugin;
import vn.fika.analytics.api.AddonWeb;
import vn.fika.analytics.api.FikaAgentSdk;
import vn.fika.analytics.api.FikaAnalyticsProvider;

public final class LiveStatus extends JavaPlugin {
    private static final String ID = "live-status";
    private static final String VIEW = "live-status.view";
    private static final String METHOD = "live-status.read";
    private FikaAgentSdk sdk;

    @Override
    public void onEnable() {
        String version = getPluginMeta().getVersion();
        FikaAgentSdk running = FikaAnalyticsProvider.get();
        running.registerRpcHandler(METHOD, FikaAgentSdk.ExecutionContext.GLOBAL_OR_REGION_SYNC, this::read);
        sdk = running;
        sdk.registerCapability(new FikaAgentSdk.Capability(ID, version, Map.of()));

        var page = new AddonWeb.DashboardPage("status", "Live status", VIEW, ID, LiveStatus::page);
        sdk.registerWebAddon(new AddonWeb.Addon(ID, version, AddonWeb.Tier.FREE,
            List.of(new AddonWeb.Permission(VIEW, true)), List.of(),
            new AddonWeb.Dashboard("Live status", List.of(page))));
    }

    private FikaAgentSdk.RpcResult read(FikaAgentSdk.RpcPayload payload) {
        return FikaAgentSdk.RpcResult.success(Map.of(
            "players", getServer().getOnlinePlayers().size(),
            "worlds", getServer().getWorlds().size()));
    }

    private static AddonWeb.Response page(AddonWeb.Request request, AddonWeb.Context context) throws Exception {
        var call = new AddonWeb.RpcCall(request.selectedServerId(), METHOD, Map.of(),
            UUID.randomUUID().toString(), request.principal().actorId(), Duration.ofSeconds(5));
        AddonWeb.RpcOutcome outcome;
        try {
            outcome = context.rpc(call).get(12, TimeUnit.SECONDS);
        } catch (TimeoutException error) {
            throw AddonWeb.Failure.unavailable("The server did not answer", 5_000);
        }
        return switch (outcome) {
            case AddonWeb.RpcOutcome.Completed(var result)
                when result.ok() && result.data() instanceof Map<?, ?> data ->
                AddonWeb.Response.dashboard(stats("Now", List.of(
                    new AddonWeb.Stat("Players", String.valueOf(data.get("players"))),
                    new AddonWeb.Stat("Worlds", String.valueOf(data.get("worlds"))))));
            case AddonWeb.RpcOutcome.Completed(var result) ->
                throw AddonWeb.Failure.unavailable("The server refused: " + result.errorCode(), 5_000);
            case AddonWeb.RpcOutcome.NotDelivered(var reason) ->
                throw AddonWeb.Failure.unavailable("The call was not delivered: " + reason, 5_000);
            case AddonWeb.RpcOutcome.Unknown(var reason) ->
                throw AddonWeb.Failure.unavailable("No answer from the server: " + reason, 5_000);
        };
    }

    @Override
    public void onDisable() {
        if (sdk == null) return;
        sdk.unregisterWebAddon(ID);
        sdk.unregisterCapability(ID);
        sdk.unregisterRpcHandler(METHOD);
    }
}
```

The page names `live-status` as its required capability, so FikaAnalytics checks that the selected server has it before it calls the page handler.

## Methods you use

On the target, use `FikaAgentSdk` to register features and their handlers.

```java
void registerCapability(Capability capability);
void unregisterCapability(String id);
void registerRpcHandler(String method, ExecutionContext context, RpcHandler handler);
void unregisterRpcHandler(String method);
```

On the host, use `AddonWeb.Context` to check the target and call a method.

```java
Optional<List<FikaAgentSdk.Capability>> capabilities(String serverId);
CompletableFuture<RpcOutcome> rpc(RpcCall call);
```

`capabilities` returns an empty `Optional` if the server is offline or unknown.

### Capability

`new Capability(id, version, meta)` takes an ID and a version of 1 to 64 characters each. `meta` holds up to 16 values that the host can read without a call, such as a list of supported modes. A value is a string, a finite number, a boolean or a list of strings.

On a network, `meta` is stored in the shared database. Do not put secrets in it.

### RpcCall

| Field | Rule |
| --- | --- |
| `serverId` | The target. Use `request.selectedServerId()` in a page, or the server parameter in a route. |
| `method` | 1 to 96 lowercase letters, digits, dots, hyphens or underscores. Start it with your addon ID. |
| `arguments` | A map of JSON values |
| `requestId` | A new lowercase UUID for every call |
| `actorId` | 1 to 128 characters. Pass `request.principal().actorId()`. |
| `timeout` | A call that has not started after 30 seconds never starts. The longest wait for a result is 120 seconds. |

`registerRpcHandler` does not check the method name. A name that breaks the rule registers, but every call to it fails with `invalid_request`. Do not use names that start with `admin.`, `analytics.` or `console.`. Fika plugins use them.

### Arguments and results

Arguments and results travel as JSON, even when the host calls itself. Use maps with string keys, lists, strings, finite numbers, booleans and `null`. Read numeric values through `Number`. The 1 MiB limit applies to the entire encoded message, including metadata. Send IDs or small summaries for large datasets.

## Threads

| Context | Where the handler runs | Use it for |
| --- | --- | --- |
| `ASYNC` | A background thread, several at once | Files, databases, HTTP and thread-safe memory |
| `GLOBAL_OR_REGION_SYNC` | The main thread on Paper and Leaf. The global region thread on Folia. | Short reads and changes of server-wide state |

A handler returns its result directly, not as a future. Each server runs up to 8 RPC calls at once and answers `busy` to the rest, so set a timeout on anything slow.

- **Folia.** Despite its name, `GLOBAL_OR_REGION_SYNC` never chooses a region for you. To touch a player, entity or block, register the method as `ASYNC`. Schedule the work on the entity or region scheduler, complete a `CompletableFuture` there, and wait for it in the handler with a timeout. Never wait inside a `GLOBAL_OR_REGION_SYNC` handler.
- **Velocity.** A proxy can be a target for `ASYNC` methods. `GLOBAL_OR_REGION_SYNC` methods fail with `context_unavailable`. Declare a dependency on the plugin ID `fikaanalytics` and register after FikaAnalytics has handled `ProxyInitializeEvent`. Before that, `FikaAnalyticsProvider.get()` throws `IllegalStateException`.
- **Host.** Page and route handlers run on background threads, so they can wait for `context.rpc`. Give `get` at least 6 seconds more than the call's own timeout, because delivery problems on a network can take longer to confirm.

## Permissions

FikaAnalytics checks the permission of the page or route on the host. It does not check your addon's permissions again on the target. `actorId` is for your logs. It does not prove that someone may do something.

- Call a method that changes something only from a [form](../dashboard-pages/#forms) or a `Route.write` route with a permission declared as `readOnly = false`.
- Validate every argument in the RPC handler, even if the form already did.
- Expose one narrow action per method. Do not accept console commands, SQL or file paths.
- In your own [HTTP routes](../dashboard-pages/#your-own-http-routes), name the server parameter with `withServerParam` so that access limits for that server apply. A route does not check capabilities by itself. Call `context.capabilities` first and throw `AddonWeb.Failure.capabilityMissing` if yours is absent. `Route.form` can do this for you if you pass the capability ID.

## Handle errors

In the RPC handler, return `RpcResult.failure(code, message)` for problems you expect, such as `player_offline`. Codes can have 64 characters and messages 512. Longer text is cut. If the handler throws or returns `null`, the host gets `handler_error` and the details of an exception stay in the target's log.

Check the outcome of `context.rpc` before retrying a change.

| Outcome | Meaning | Retry a change? |
| --- | --- | --- |
| `Completed` | The target answered. Check `result.ok()`, then `data` or `errorCode`. | Depends on the code |
| `NotDelivered` | The handler did not run. | Yes, with a new `requestId` |
| `Unknown` | No answer came in time. The handler may have run. | Only if running it twice is safe |

To make a change safe to repeat, put your own operation ID in `arguments` and have the target remember which IDs it has finished.

FikaAnalytics reports delivery and handler errors separately.

| Code | Outcome | Cause |
| --- | --- | --- |
| `method_not_found` | `Completed` | Your addon is missing, disabled or older on the target. |
| `context_unavailable` | `Completed` | The target is a Velocity proxy and the method is not `ASYNC`. |
| `busy` | `Completed` | The target already runs 8 calls. |
| `expired` | `Completed` | The call reached the handler too late and did not run. |
| `handler_error` | `Completed` | The handler threw, returned `null` or returned data that is not valid JSON. It may have changed something first. |
| `result_too_large` | `Completed` | The handler ran, but its result was too large to send. |
| `agent_offline` | `NotDelivered` | The target is offline, or the network has no shared database. |
| `agent_busy` | `NotDelivered` | The host already waits for 64 calls. |
| `invalid_request` | `NotDelivered` | A field of `RpcCall` breaks a rule above. |
| `payload_too_large` | `NotDelivered` | The arguments are too large. |

This list is not complete. Treat any other code as a failure.

## Start and stop

1. In `onEnable`, register the RPC handler before the capability. The dashboard then never offers a method that does not exist yet.
2. In `onDisable`, unregister the page, then the capability, then the RPC handler. Calls that already run are not stopped.
3. If a feature depends on another plugin, register its capability only while that plugin works. Other servers can take a few seconds to see a change, so still handle `method_not_found`.

A second `registerRpcHandler` for the same method throws `IllegalStateException`. Unregister the first one before you replace it. `registerCapability` replaces the capability with the same ID, so call it again to change the version or `meta`.
