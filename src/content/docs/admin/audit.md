---
title: Console and audit log
description: Follow the live console, send approved commands and settle operations whose result is unknown.
sidebar: { order: 7 }
---

## Live console

Open **FikaAdmin** → **Live console**. New log lines appear while the page is open. You can search them and choose a level. The page keeps up to 2,000 lines and does not load older ones. After a reconnect, lines from the gap are missing.

![The live console with sample log lines and the command field.](../../../assets/console.png)

FikaAdmin removes IP addresses and values that look like passwords or tokens. Do not rely on this for lines that other plugins write in their own format.

To send a command, type it without a slash. It must be on the server's [allowed commands](../permissions/#allow-a-console-command). The answer appears below the field. Some plugins answer later or only in the log.

## Audit log

Every change made through FikaAdmin is recorded before it runs. If the record cannot be written, the change does not run. **Audit log** shows the action, target, reason, values before and after, and the result.

![The audit log with a sample warning opened.](../../../assets/audit-log.png)

- The log covers only the selected server. Filter it by action, status and time.
- Actions in game or in the server console do not appear, only those from the dashboard or an API token.
- **Performed by** shows **Shared password** for the dashboard, because [staff share one identity](../permissions/). For an [API token](../../analytics/api/#create-an-api-token), it shows `service:` and the token's name.
- Entries are stored in the FikaAnalytics database. FikaAdmin never edits or deletes them. PostgreSQL also blocks changes with triggers. On H2 and MySQL, someone with direct database access could still change them.

## Resolve an uncertain result

If a server stops answering, a change may still have run. The entry then stays **Requested** or becomes **Unknown**, and FikaAdmin blocks new changes to the same target. Do not repeat the action elsewhere yet.

1. Open the entry in **Audit log**. A requested operation must be at least three minutes old.
2. Keep **Ask the agent** selected, write what you checked and select **Confirm outcome**. The game server looks up the operation.
3. If it cannot tell, or the operation is older than 30 days, check in game or in the logs. Then choose **Applied** or **Not applied** and confirm.

This needs `admin.audit.reconcile`. It records the outcome and never runs the action again.
