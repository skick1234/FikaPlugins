---
title: FikaMerchant Java API
description: Read shops, block placements or trades and react to sales from your own plugin.
slug: merchant/developers
sidebar: { order: 6 }
---

Compile against `fika-merchant-api-1.0.0.jar` from the [GitHub release](https://github.com/skick1234/FikaPlugins/releases). It contains the registry, shop types and events under `vn.fika.merchant.api`. The `-sources` JAR contains their source code. Use Java 21 and the Paper API.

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
    compileOnly("vn.fika.plugin:fika-merchant-api:1.0.0")
}

tasks.compileJava {
    options.release = 21
}
```

Keep it `compileOnly`. The FikaMerchant plugin provides these classes on the server, so do not put them in your JAR or the API JAR in `plugins/`.

Add `depend: [FikaMerchant]` to your `plugin.yml`. If FikaMerchant is optional, use `softdepend`, check `isPluginEnabled("FikaMerchant")` and keep all API calls in a separate class, as in [this example](../../developers/addons/#work-without-fikaanalytics). Without the plugin, even `FikaMerchantAPI.isEnabled()` fails because the class is missing.

## Count sales and open shops

This plugin counts revenue as sales happen. `/shopstats` shows it with the number of open shops that have stock. The totals start at zero when the plugin starts.

```yaml title="src/main/resources/plugin.yml"
name: ShopStats
version: '1.0.0'
main: example.ShopStats
api-version: '1.20.6'
folia-supported: true
depend: [FikaMerchant]
commands:
  shopstats:
    description: Show open shops and revenue
    permission: shopstats.use
permissions:
  shopstats.use:
    default: op
```

```java title="src/main/java/example/ShopStats.java"
package example;

import java.math.BigDecimal;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.LongAdder;
import net.kyori.adventure.text.Component;
import org.bukkit.command.Command;
import org.bukkit.command.CommandSender;
import org.bukkit.event.EventHandler;
import org.bukkit.event.EventPriority;
import org.bukkit.event.Listener;
import org.bukkit.plugin.java.JavaPlugin;
import vn.fika.merchant.api.FikaMerchantAPI;
import vn.fika.merchant.api.event.PlayerMerchantTradeEvent;

public final class ShopStats extends JavaPlugin implements Listener {
    private final Map<String, LongAdder> revenue = new ConcurrentHashMap<>();

    @Override
    public void onEnable() {
        getServer().getPluginManager().registerEvents(this, this);
    }

    @EventHandler(priority = EventPriority.MONITOR)
    public void onTrade(PlayerMerchantTradeEvent event) {
        revenue.computeIfAbsent(event.offer().currency(), currency -> new LongAdder())
            .add(event.totalPriceCents());
    }

    @Override
    public boolean onCommand(CommandSender sender, Command command, String label, String[] args) {
        if (!FikaMerchantAPI.isEnabled()) {
            sender.sendMessage(Component.text("FikaMerchant is not running."));
            return true;
        }
        long openShops = FikaMerchantAPI.registry().findAll().stream()
            .filter(shop -> shop.open() && shop.hasInStockOffer())
            .count();
        sender.sendMessage(Component.text("Open shops with stock: " + openShops));
        revenue.forEach((currency, cents) -> sender.sendMessage(Component.text(
            currency + ": " + BigDecimal.valueOf(cents.sum(), 2).toPlainString())));
        return true;
    }
}
```

On Folia, sales in different regions can fire the event at the same time. `ConcurrentHashMap` and `LongAdder` keep the totals correct. To read historical totals from a backend, use the [sales API](../../developers/merchant-sales/).

## Read and change shops

```java
MerchantRegistry shops = FikaMerchantAPI.registry();

for (MerchantSnapshot shop : shops.findByOwner(player.getUniqueId())) {
    getLogger().info(shop.displayName() + ": " + shop.inStockOfferCount() + " offers in stock");
}
```

`registry()` throws `IllegalStateException` while FikaMerchant is disabled. `MerchantRegistry` is also a Bukkit service.

Snapshots never change. Ask for a new one to see the current state.

| Method | Use |
| --- | --- |
| `findById`, `findByOwner`, `findInWorld`, `findInBounds`, `findAll`, `countByOwner` | Find shops. `findInWorld` and `findInBounds` check every shop, so do not call them each tick. |
| `merchantLimitFor` | The limit of an online player. `Integer.MAX_VALUE` means no limit. |
| `updateAppearance`, `setOpen` | Change the name, skin, pose, look or status. Returns the current shop. An empty result means the shop is missing or cannot be changed now, for example because storage is paused. Names are cut to 64 characters. |
| `removeMerchant`, `confirmRemoval` | Remove a shop. Unsold stock goes to `/merchant reclaim`. `removeMerchant` returns `false` if the shop is missing or cannot be changed now. |
| `recentTrades` | The latest 1 to 100 sales of a shop, newest first. A sale appears after its background save. |
| `skinPresets` | The skins from `config.yml`. |
| `createPermitItem`, `isPermitItem` | Give or recognize shop permits. |

Prices are whole numbers in hundredths. `1250` means 12.50. `MerchantOffer.priceCents()` is the price of one bundle of `unitAmount()` items. `stockAmount()` and `totalSold()` count items, and `availableLots()` counts full bundles.

Always read `currency()` with a price. It is `vault`, `playerpoints` or `coinsengine:<currency>`. Use `revenueByCurrency()` for the revenue of a shop. `totalRevenueCents()` covers only Vault.

## Threads

| Call | Thread |
| --- | --- |
| `find...`, `countByOwner`, `skinPresets`, `isEnabled`, `registry` | Any thread. They read memory. |
| `updateAppearance`, `setOpen`, `removeMerchant` | Any thread. They change memory at once and save in the background. They can wait for a purchase in the same shop. |
| `recentTrades` | Never the main thread or a region thread. It reads the database and returns an empty list if that fails. |
| `confirmRemoval` | Any thread. The stage can complete at once or on a storage thread, so return to the right scheduler before you use Bukkit. |
| `merchantLimitFor` | The thread that owns the player. On Paper, that is the main thread. |
| `createPermitItem`, `isPermitItem` | The main thread, or the region thread that owns the item. |

## Null values

`MerchantRegistry` methods never return `null`. They return an empty `Optional` or list instead. A `null` ID, owner or world gives an empty result, `false` or `0`. `merchantLimitFor(null)` returns the default limit. `createPermitItem` returns a stack of 1 to 64 permits.

Check for `null` when you read optional fields or convert a location.

| Value | Meaning of `null` |
| --- | --- |
| Any field of `MerchantAppearancePatch` | Keep the current value. |
| `MerchantSkin.presetId()` | The skin is not a preset. |
| `MerchantSkin.value()`, `signature()` | No signed texture. Check `hasSignedTexture()`. |
| `MerchantSkinPreset.permission()` | Everyone can use the preset. |
| `MerchantLocation.toBukkit(server)` | The world is not loaded. |
| `cancelReason()` of both `Pre` events | No plugin gave a reason. Players see a general message. |
| The `reason` you pass to `removeMerchant` | Counts as `API_REMOVED`. |

`itemBytes()` returns a copy that `ItemStack.deserializeBytes` can read. `ownerName()`, `displayName()`, `buyerName()` and `itemLabel()` can be empty but not `null`.

## Events

| Event | When |
| --- | --- |
| `PlayerMerchantPreCreateEvent` | Before a shop is placed. Can be cancelled. |
| `PlayerMerchantCreateEvent` | After a shop is placed. |
| `PlayerMerchantPreTradeEvent` | Before money and items move. Can be cancelled. |
| `PlayerMerchantTradeEvent` | After the buyer received the items. `offer()` has the stock left after the sale. |
| `PlayerMerchantAppearanceChangeEvent` | After a name, skin, pose or look change. |
| `PlayerMerchantRemoveEvent` | After a shop is removed, with the reason. |

```java
@EventHandler
public void onTrade(PlayerMerchantPreTradeEvent event) {
    if (event.buyer().getWorld().getName().equals("event")) {
        event.setCancelReason("Shops are closed during the event.");
        event.setCancelled(true);
    }
}
```

The buyer sees the cancel reason. The shop stays locked while `PlayerMerchantPreTradeEvent` runs, so return quickly and do not wait for other threads. A later check can still stop the sale, so count sales in `PlayerMerchantTradeEvent`. On Folia, the placement and trade events run on the region thread of the player. `PlayerMerchantTradeEvent` has UUIDs instead of `Player` objects, because the owner can be offline or in another region. The appearance and removal events run on the global thread. Schedule work for other players or places yourself.

## Remove a shop and refund

`removeMerchant` returns `true` before the database has stored the removal. If you pay money back, wait for the confirmation.

```java
if (shops.removeMerchant(shopId, MerchantRemovalReason.API_REMOVED)) {
    shops.confirmRemoval(shopId).thenAccept(removed -> {
        if (removed) {
            getServer().getGlobalRegionScheduler().execute(this, () -> refundOnce(shopId));
        }
    });
}
```

Save the pending refund under the shop ID before you call it. If the result is `false` or an error, check again later. A `true` result only says that the shop is gone, so make sure your own code pays once.
