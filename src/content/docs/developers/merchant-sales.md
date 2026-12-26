---
title: FikaMerchant sales API
description: Read private sales reports from FikaMerchant over HTTP, with revenue per currency, best sellers and recent sales.
sidebar: { order: 11 }
---

Use this read-only API to send shop sales to your own backend. To react to each sale inside a plugin, use the [Java API](../../merchant/developers/).

Reports contain buyer names and prices. Keep them and the token on your backend.

## Before you start

1. [Turn on sales reports](../../merchant/data/#turn-on-sales-reports) on the dashboard server and on each server with shops.
2. [Create an API token](../../analytics/api/#create-an-api-token) with the `merchant.sales.view` permission.
3. List the servers it may read in the token's `servers`. Without that key, it can read every server.

## Request a report

Set `FIKA_API_TOKEN` on your backend. Replace the address with your dashboard's and `survival` with the ID of the server that has the shops.

```sh
curl -sS --max-time 15 \
  "http://127.0.0.1:8804/api/addons/fika-merchant/servers/survival/sales?days=1" \
  -H "Authorization: Bearer $FIKA_API_TOKEN"
```

`days` is `1`, `7` or `30`. The default is `7`. Each request covers one server.

```json
{
  "days": 1,
  "fromMs": 1767139200000,
  "toMs": 1767225600000,
  "currencies": [
    { "currency": "playerpoints", "symbol": "Points", "orders": 1, "quantity": 4, "revenueCents": "2400" },
    { "currency": "vault", "symbol": "Coins", "orders": 2, "quantity": 24, "revenueCents": "15050" }
  ],
  "topItems": [
    { "itemLabel": "Bread", "quantity": 20, "orders": 2 },
    { "itemLabel": "Honey Bottle", "quantity": 8, "orders": 1 }
  ],
  "recent": [
    { "itemLabel": "Bread", "buyerName": "Alex", "merchantName": "Bakery", "quantity": 4, "currency": "playerpoints", "symbol": "Points", "totalPriceCents": "2400", "createdAtMs": 1767222000000 },
    { "itemLabel": "Honey Bottle", "buyerName": "Sam", "merchantName": "Farm", "quantity": 8, "currency": "vault", "symbol": "Coins", "totalPriceCents": "5050", "createdAtMs": 1767200400000 },
    { "itemLabel": "Bread", "buyerName": "Alex", "merchantName": "Bakery", "quantity": 16, "currency": "vault", "symbol": "Coins", "totalPriceCents": "10000", "createdAtMs": 1767150000000 }
  ]
}
```

## Read the numbers

- **Money.** `revenueCents` and `totalPriceCents` are whole hundredths of a currency unit, sent as strings. `"15050"` is 150.50 Coins, and `"2400"` is 24 Points. Parse them as big integers or decimals, not as floating-point numbers.
- **Currencies.** `currency` is `vault`, `playerpoints` or `coinsengine:<id>`. Use it as the key, because `symbol` is only a display name. Never add amounts from different currencies.
- **Counts.** `orders` counts purchases. `quantity` counts single items, so one purchase of 16 bread adds 1 to `orders` and 16 to `quantity`.
- **Best sellers.** `topItems` has up to 10 item names by `quantity`, across all shops and currencies. Different items with the same name are counted together.
- **Recent sales.** `recent` has the latest 20 sales, newest first. There are no more pages, so take totals from `currencies`.
- **Period.** Times are UTC milliseconds. The period is `days` × 24 hours before the request, not calendar days. It includes `fromMs` and excludes `toMs`.

With no sales, all three lists are empty. Reports cover only the sales that FikaMerchant [still keeps](../../merchant/commands/#limit-sales-history).

Periods overlap between requests. Replace the previous report instead of adding to it.

## Handle errors

Errors have an `error` code and a `message`. Check the code, not the text.

```json
{ "error": "capability_missing", "message": "Server lacks capability merchant.sales", "reason": "merchant.sales" }
```

| HTTP | `error` | Cause |
| --- | --- | --- |
| 400 | `invalid_request` | `days` or the server ID is wrong. `issues` names the field |
| 401 | `unauthorized` | The token is wrong, or missing on a dashboard with a password |
| 403 | `forbidden` | The token lacks `merchant.sales.view` or this server, or the request has an `Origin` header |
| 404 | `not_found` | The dashboard does not know the server, or reports are off on the dashboard server |
| 409 | `capability_missing` | Reports are off on the server with the shops |
| 429 | `rate_limited` | Too many requests or too many wrong tokens |
| 503 | `unavailable` | The shop server is busy, disconnected or did not answer in time |

For 429 and 503, wait for the seconds in `Retry-After`. Each shop server builds at most two reports at once, including those for the dashboard, so request them one after another.
