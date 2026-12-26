-- FikaAnalytics read views v1 for MySQL 8.4. Needs the FikaAnalytics storage schema.
-- Contract, grants and compatibility rules: https://fika-plugins.skick.xyz/analytics/api/

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_servers AS
SELECT s.workspace_id,
       s.server_id,
       s.server_name,
       CAST(CASE WHEN s.platform = 'velocity' THEN 'proxy' ELSE 'backend' END AS CHAR(8)) AS server_role,
       s.platform,
       s.platform_version,
       s.minecraft_version,
       s.plugin_version,
       s.registered_at_ms,
       s.first_seen_ms,
       s.latest_recorded_at_ms AS last_vitals_at_ms,
       CAST(s.latest_online AS SIGNED) AS last_online_players,
       s.latest_tps AS last_tps,
       s.latest_mspt_p95 AS last_mspt_p95
FROM fa_servers s;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_server_5m AS
SELECT v.workspace_id,
       v.server_id,
       v.bucket_start_ms,
       CAST(v.samples AS SIGNED) AS samples,
       CAST(v.online_sum AS DOUBLE) / NULLIF(v.samples, 0) AS online_avg,
       CAST(v.online_max AS SIGNED) AS online_max,
       v.online_max_at_ms,
       CAST(v.tick_samples AS SIGNED) AS tick_samples,
       v.tick_count,
       CAST(v.tick_count AS DOUBLE) / NULLIF(v.tick_samples * 10, 0) AS tps_avg,
       v.tick_sum_ms / NULLIF(v.tick_count, 0) AS mspt_avg,
       v.tick_max_ms AS mspt_max,
       v.h7 + v.h8 + v.h9 + v.h10 + v.h11 + v.h12 + v.h13 + v.h14 + v.h15 + v.h16 + v.h17 AS ticks_over_50ms,
       v.h0 AS ticks_0_5ms, v.h1 AS ticks_5_10ms, v.h2 AS ticks_10_20ms, v.h3 AS ticks_20_30ms,
       v.h4 AS ticks_30_40ms, v.h5 AS ticks_40_45ms, v.h6 AS ticks_45_50ms, v.h7 AS ticks_50_55ms,
       v.h8 AS ticks_55_60ms, v.h9 AS ticks_60_70ms, v.h10 AS ticks_70_80ms, v.h11 AS ticks_80_100ms,
       v.h12 AS ticks_100_150ms, v.h13 AS ticks_150_200ms, v.h14 AS ticks_200_300ms, v.h15 AS ticks_300_500ms,
       v.h16 AS ticks_500_1000ms, v.h17 AS ticks_over_1000ms,
       CAST(v.chunks_sum AS DOUBLE) / NULLIF(v.chunks_samples, 0) AS loaded_chunks_avg,
       CAST(v.entity_sum AS DOUBLE) / NULLIF(v.entity_samples, 0) AS entities_avg,
       v.heap_used_max AS heap_used_max_mb,
       v.heap_max_mb,
       v.gc_pause_ms
FROM fa_vitals_5m v;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_server_hourly AS
SELECT v.workspace_id,
       v.server_id,
       v.bucket_start_ms,
       CAST(v.samples AS SIGNED) AS samples,
       CAST(v.online_sum AS DOUBLE) / NULLIF(v.samples, 0) AS online_avg,
       CAST(v.online_max AS SIGNED) AS online_max,
       v.online_max_at_ms,
       CAST(v.tick_samples AS SIGNED) AS tick_samples,
       v.tick_count,
       CAST(v.tick_count AS DOUBLE) / NULLIF(v.tick_samples * 10, 0) AS tps_avg,
       v.tick_sum_ms / NULLIF(v.tick_count, 0) AS mspt_avg,
       v.tick_max_ms AS mspt_max,
       v.h7 + v.h8 + v.h9 + v.h10 + v.h11 + v.h12 + v.h13 + v.h14 + v.h15 + v.h16 + v.h17 AS ticks_over_50ms,
       v.h0 AS ticks_0_5ms, v.h1 AS ticks_5_10ms, v.h2 AS ticks_10_20ms, v.h3 AS ticks_20_30ms,
       v.h4 AS ticks_30_40ms, v.h5 AS ticks_40_45ms, v.h6 AS ticks_45_50ms, v.h7 AS ticks_50_55ms,
       v.h8 AS ticks_55_60ms, v.h9 AS ticks_60_70ms, v.h10 AS ticks_70_80ms, v.h11 AS ticks_80_100ms,
       v.h12 AS ticks_100_150ms, v.h13 AS ticks_150_200ms, v.h14 AS ticks_200_300ms, v.h15 AS ticks_300_500ms,
       v.h16 AS ticks_500_1000ms, v.h17 AS ticks_over_1000ms,
       CAST(v.chunks_sum AS DOUBLE) / NULLIF(v.chunks_samples, 0) AS loaded_chunks_avg,
       CAST(v.entity_sum AS DOUBLE) / NULLIF(v.entity_samples, 0) AS entities_avg,
       v.heap_used_max AS heap_used_max_mb,
       v.heap_max_mb,
       v.gc_pause_ms
FROM fa_vitals_1h v;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_server_daily AS
SELECT v.workspace_id,
       v.server_id,
       v.stat_date,
       CAST(v.samples AS SIGNED) AS samples,
       CAST(v.online_sum AS DOUBLE) / NULLIF(v.samples, 0) AS online_avg,
       CAST(v.online_max AS SIGNED) AS online_max,
       v.online_max_at_ms,
       CAST(v.tick_samples AS SIGNED) AS tick_samples,
       v.tick_count,
       CAST(v.tick_count AS DOUBLE) / NULLIF(v.tick_samples * 10, 0) AS tps_avg,
       v.tick_sum_ms / NULLIF(v.tick_count, 0) AS mspt_avg,
       v.tick_max_ms AS mspt_max,
       v.h7 + v.h8 + v.h9 + v.h10 + v.h11 + v.h12 + v.h13 + v.h14 + v.h15 + v.h16 + v.h17 AS ticks_over_50ms,
       v.h0 AS ticks_0_5ms, v.h1 AS ticks_5_10ms, v.h2 AS ticks_10_20ms, v.h3 AS ticks_20_30ms,
       v.h4 AS ticks_30_40ms, v.h5 AS ticks_40_45ms, v.h6 AS ticks_45_50ms, v.h7 AS ticks_50_55ms,
       v.h8 AS ticks_55_60ms, v.h9 AS ticks_60_70ms, v.h10 AS ticks_70_80ms, v.h11 AS ticks_80_100ms,
       v.h12 AS ticks_100_150ms, v.h13 AS ticks_150_200ms, v.h14 AS ticks_200_300ms, v.h15 AS ticks_300_500ms,
       v.h16 AS ticks_500_1000ms, v.h17 AS ticks_over_1000ms,
       CAST(v.chunks_sum AS DOUBLE) / NULLIF(v.chunks_samples, 0) AS loaded_chunks_avg,
       CAST(v.entity_sum AS DOUBLE) / NULLIF(v.entity_samples, 0) AS entities_avg,
       v.heap_used_max AS heap_used_max_mb,
       v.heap_max_mb,
       v.gc_pause_ms
FROM fa_server_daily v;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_server_players AS
SELECT p.workspace_id,
       p.server_id,
       CAST(BIN_TO_UUID(p.player_uuid) AS CHAR(36)) AS player_uuid,
       p.player_name,
       p.first_seen_ms,
       p.last_seen_ms
FROM fa_server_players p;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_sessions AS
SELECT s.workspace_id,
       s.server_id,
       CAST(BIN_TO_UUID(s.session_id) AS CHAR(36)) AS session_id,
       CAST(CASE WHEN s.kind = 'network' THEN 'proxy' ELSE 'backend' END AS CHAR(8)) AS session_kind,
       CAST(BIN_TO_UUID(s.player_uuid) AS CHAR(36)) AS player_uuid,
       s.player_name,
       s.world_name,
       s.started_at_ms,
       s.ended_at_ms,
       s.last_seen_ms,
       s.online_ms,
       s.afk_ms,
       s.online_ms - s.afk_ms AS active_ms
FROM fa_sessions s;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_player_hourly AS
SELECT a.workspace_id,
       a.server_id,
       CAST(BIN_TO_UUID(a.player_uuid) AS CHAR(36)) AS player_uuid,
       a.hour_start_ms AS bucket_start_ms,
       a.online_ms,
       a.afk_ms,
       a.online_ms - a.afk_ms AS active_ms,
       CAST(a.sessions_started AS SIGNED) AS sessions_started
FROM fa_player_hourly a;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_player_daily AS
SELECT a.workspace_id,
       a.server_id,
       CAST(BIN_TO_UUID(a.player_uuid) AS CHAR(36)) AS player_uuid,
       a.stat_date,
       a.online_ms,
       a.afk_ms,
       a.online_ms - a.afk_ms AS active_ms,
       CAST(a.sessions_started AS SIGNED) AS sessions_started
FROM fa_player_daily a;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_metric_keys AS
SELECT k.workspace_id,
       k.metric_key,
       k.kind AS metric_kind,
       k.first_seen_ms,
       k.last_seen_ms
FROM fa_metric_keys k;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_metric_server_buckets AS
SELECT r.workspace_id,
       r.server_id,
       r.metric_key,
       k.kind AS metric_kind,
       NULLIF(r.dimension, '') AS dimension,
       r.bucket_kind AS bucket_grain,
       r.bucket_start_ms,
       CAST(r.samples AS SIGNED) AS samples,
       r.value_sum,
       r.value_min,
       r.value_max,
       r.value_last,
       r.last_at_ms
FROM fa_metric_rollup r
JOIN fa_metric_keys k ON k.workspace_id = r.workspace_id AND k.metric_key = r.metric_key
WHERE r.player_uuid = 0x00000000000000000000000000000000;

CREATE OR REPLACE ALGORITHM = MERGE DEFINER = CURRENT_USER SQL SECURITY DEFINER VIEW fa_v1_player_counter_buckets AS
SELECT r.workspace_id,
       r.server_id,
       CAST(BIN_TO_UUID(r.player_uuid) AS CHAR(36)) AS player_uuid,
       r.metric_key,
       NULLIF(r.dimension, '') AS dimension,
       r.bucket_kind AS bucket_grain,
       r.bucket_start_ms,
       CAST(r.samples AS SIGNED) AS samples,
       r.value_sum
FROM fa_metric_rollup r
JOIN fa_metric_keys k ON k.workspace_id = r.workspace_id AND k.metric_key = r.metric_key AND k.kind = 'counter'
WHERE r.player_uuid <> 0x00000000000000000000000000000000;
