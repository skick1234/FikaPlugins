---
title: Send data
description: Record player metrics, rank places, report onboarding steps, money and social contacts, and list your plugin under Integrations.
sidebar: { order: 2 }
---

All samples get the SDK with `FikaAnalyticsProvider.get()` in `onEnable` and close their handles in `onDisable`. See [build your first addon](../addons/) for the project setup.

## Player metrics

A `COUNTER` adds up what happened. A `GAUGE` stores the latest value.

```java title="src/main/java/example/JobStats.java"
package example;

import java.util.UUID;
import vn.fika.analytics.api.FikaAgentSdk;

final class JobStats implements AutoCloseable {
    private final FikaAgentSdk.PlayerMetric mined;
    private final FikaAgentSdk.PlayerMetric level;

    JobStats(FikaAgentSdk sdk) {
        mined = sdk.registerPlayerMetric("job-stats", "ores", FikaAgentSdk.MetricKind.COUNTER);
        level = sdk.registerPlayerMetric("job-stats", "miner_level", FikaAgentSdk.MetricKind.GAUGE);
    }

    void minedOre(UUID player, int amount) {
        mined.record(player, amount);
    }

    void levelChanged(UUID player, int newLevel) {
        level.record(player, newLevel);
    }

    @Override
    public void close() {
        mined.close();
        level.close();
    }
}
```

- Send increases to a counter, never a running total.
- Send a gauge again in every period you want it ranked in, even if it did not change. Send 0 when a player loses the value.
- The key becomes `addon_job_stats__ores` and may have up to 48 characters. Metric names start with a letter and use lowercase letters, digits and `_`.
- A server accepts 256 metrics between restarts and 20,000 waiting player values. Values go from -10¹⁵ to 10¹⁵. Counters cannot go down.
- A metric keeps its kind forever. Use a new name to change it.

## Places

Rank things that are not players, such as cities or shops. Each place gets a profile page and a share card.

```java title="src/main/java/example/CityRanking.java"
package example;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import vn.fika.analytics.api.FikaAgentSdk;

final class CityRanking implements AutoCloseable {
    record City(String id, String name, UUID mayor, int residents, int chunks) {}

    private static final FikaAgentSdk.EntityDesign DESIGN = new FikaAgentSdk.EntityDesign(
        "City", "Thành phố", "Mayor", "Thị trưởng", null,
        List.of(new FikaAgentSdk.EntityCard("City", "Thành phố", FikaAgentSdk.CardLayout.SPOTLIGHT, null)));

    private final FikaAgentSdk.EntityPublisher publisher;

    CityRanking(FikaAgentSdk sdk) {
        publisher = sdk.registerEntities("my-cities");
    }

    CompletableFuture<Void> publish(List<City> cities) {
        return publisher.replace("city", DESIGN, Map.of(
            "residents", cities.stream()
                .map(city -> new FikaAgentSdk.Place(city.id(), city.name(), city.mayor(), city.residents())).toList(),
            "chunks", cities.stream()
                .map(city -> new FikaAgentSdk.Place(city.id(), city.name(), city.mayor(), city.chunks())).toList()));
    }

    @Override
    public void close() {
        publisher.close();
    }
}
```

- Call `replace` on a background thread, with the complete list each time. A place you leave out disappears. If you could not read everything, skip the call.
- Wait for the future before you send the same type again. It fails while the database is still opening, so try again later.
- Give both label languages. Repeat the English text if you have no translation.
- The owner's UUID controls privacy. If that player hides their profile, the place disappears too.
- Keep a place's ID when its name or owner changes. IDs use up to 64 letters, digits, `_`, `.`, `:` or `-`.
- Each type takes 32 metrics and 5,000 places. An addon ID can have up to 48 characters and a type up to 24.
- An icon or background is an optional PNG of up to 256 KiB and 2048 × 2048 pixels.

The metric key for a board is `place:city:my-cities:residents`.

## Show your plugin under Integrations

Register an integration if your plugin offers metrics for leaderboards. The owner can then pause it and create boards from it.

```java title="src/main/java/example/TownyIntegration.java"
package example;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import vn.fika.analytics.api.FikaAgentSdk;

final class TownyIntegration implements AutoCloseable {
    private final FikaAgentSdk.Integration integration;
    private final FikaAgentSdk.PlayerMetric plots;

    TownyIntegration(FikaAgentSdk sdk, String version) {
        integration = sdk.registerIntegration("my-towns", "My Towns", version);
        plots = sdk.registerPlayerMetric("my-towns", "plots", FikaAgentSdk.MetricKind.GAUGE);
    }

    void collect(Map<UUID, Integer> plotsByPlayer) {
        if (!integration.enabled()) return;
        plotsByPlayer.forEach(plots::record);
        integration.ready(List.of(
            new FikaAgentSdk.IntegrationSource(plots.key(), "Plots per player", "Số lô đất mỗi người chơi")));
    }

    void collectionFailed() {
        integration.failed();
    }

    @Override
    public void close() {
        integration.close();
        plots.close();
    }
}
```

`enabled()` is false until the server has read its saved settings, and whenever the owner pauses you. Check it before each collection. `ready` takes up to 256 sources, and all of them must belong to the same addon ID. Give each source both label languages, or repeat the English text. Call `failed` when a collection breaks. The page then shows an error and keeps the last list.

`sdk.hasIntegration("lands")` tells you whether another plugin already sends that data.

## Onboarding

Report the first steps of a new player. **Growth** shows how many reach each one and how many of them return.

```java title="src/main/java/example/TownOnboarding.java"
package example;

import java.util.List;
import java.util.UUID;
import vn.fika.analytics.api.FikaAgentSdk;

final class TownOnboarding implements AutoCloseable {
    private final FikaAgentSdk.Onboarding onboarding;

    TownOnboarding(FikaAgentSdk sdk) {
        onboarding = sdk.registerOnboarding("my-towns", "My Towns", List.of(
            new FikaAgentSdk.OnboardingStep("tutorial", "Finish the tutorial", "Hoàn thành hướng dẫn"),
            new FikaAgentSdk.OnboardingStep("join_town", "Join a town", null)));
    }

    void joinedTown(UUID player) {
        onboarding.complete(player, "join_town");
    }

    @Override
    public void close() {
        onboarding.close();
    }
}
```

Only the first completion counts, so you can call it every time. Report actions as they happen, not old progress at login. An addon can have 16 steps. If a step changes its meaning, give it a new ID.

## Economy

Report where money enters and leaves the server.

```java title="src/main/java/example/ShopEconomy.java"
package example;

import java.util.List;
import java.util.UUID;
import vn.fika.analytics.api.FikaAgentSdk;

final class ShopEconomy implements AutoCloseable {
    private final FikaAgentSdk.Economy economy;

    ShopEconomy(FikaAgentSdk sdk) {
        economy = sdk.registerEconomy("my-shop", "My Shop", new FikaAgentSdk.Currency("coins", "Coins", 2), List.of(
            new FikaAgentSdk.EconomyCategory("sell", "Items sold to the server", null, false),
            new FikaAgentSdk.EconomyCategory("pay", "Player payments", null, true)));
    }

    void soldFourDiamonds(UUID player) {
        economy.record(player, "sell", 50_00, "minecraft:diamond", 12_50);
    }

    void paid(UUID from, UUID to, long amount) {
        economy.record(from, "pay", -amount);
        economy.record(to, "pay", amount);
    }

    @Override
    public void close() {
        economy.close();
    }
}
```

- Amounts are whole numbers in the smallest unit. With two decimals, `50_00` is 50.00. Positive amounts go to the player, negative amounts leave them.
- The last argument of a category marks a transfer between players. Record both sides. Transfers create no money. Record a tax in a normal category.
- Give the item and unit price only when the event sets a price, and only on one side of a trade.
- Plugins that share a currency ID must use the same number of decimals, from 0 to 8.
- A handle takes 1 to 16 categories.

## Social contacts

Report when two players do something together. **Growth**, then **Connections**, compares how many new players return with and without a contact on their first day.

```java title="src/main/java/example/TradeContacts.java"
package example;

import java.util.List;
import java.util.UUID;
import vn.fika.analytics.api.FikaAgentSdk;

final class TradeContacts implements AutoCloseable {
    private final FikaAgentSdk.Social social;

    TradeContacts(FikaAgentSdk sdk) {
        social = sdk.registerSocial("my-shop", "My Shop",
            List.of(new FikaAgentSdk.SocialKind("trade", "Trade", "Giao dịch")));
    }

    void traded(UUID buyer, UUID seller) {
        social.contact(buyer, seller, "trade");
    }

    @Override
    public void close() {
        social.close();
    }
}
```

One call counts for both players, and repeats change nothing. Being online together is not a contact. An addon can have eight kinds. PvP kills are recorded without an addon.

Onboarding, economy and social each accept 32 addons per server. Look for refused values in `/fikaanalytics status`.
