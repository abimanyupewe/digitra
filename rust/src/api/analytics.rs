const DAY_MS: i64 = 86_400_000;
const SESSION_GAP_MS: i64 = 30_000;

#[derive(Clone, Copy, Debug)]
struct Interval {
    start: i64,
    end: i64,
}

#[derive(Clone, Debug)]
struct AppRecord {
    package_name: String,
    start: i64,
    end: i64,
}

pub struct UsageRecordInput {
    pub package_name: String,
    pub start_millis: i64,
    pub end_millis: i64,
}

pub struct AppUsageResult {
    pub package_name: String,
    pub total_seconds: i64,
}

pub struct PeriodUsageResult {
    pub period_start_millis: i64,
    pub period_end_millis: i64,
    pub total_seconds: i64,
}

pub struct SessionResult {
    pub package_name: String,
    pub start_millis: i64,
    pub end_millis: i64,
    pub duration_seconds: i64,
}

pub struct UsageAnalyticsResult {
    pub total_seconds: i64,
    pub app_usage: Vec<AppUsageResult>,
    pub daily: Vec<PeriodUsageResult>,
    pub weekly: Vec<PeriodUsageResult>,
    pub sessions: Vec<SessionResult>,
    pub session_count: i64,
    pub total_session_seconds: i64,
    pub average_session_seconds: i64,
    pub longest_session_seconds: i64,
}

/// Aggregates normalized foreground intervals into totals, rankings, daily and
/// weekly buckets, and sessions. Intervals are in UTC epoch milliseconds;
/// `utc_offset_minutes` fixes the local day boundary (DST is not modelled).
pub fn analyze_usage(
    records: Vec<UsageRecordInput>,
    utc_offset_minutes: i32,
) -> UsageAnalyticsResult {
    let offset_ms = i64::from(utc_offset_minutes.clamp(-14 * 60, 14 * 60)) * 60_000;
    let valid: Vec<AppRecord> = records
        .into_iter()
        .filter_map(|record| {
            let package_name = record.package_name.trim().to_string();
            if package_name.is_empty() || record.end_millis <= record.start_millis {
                return None;
            }
            Some(AppRecord {
                package_name,
                start: record.start_millis,
                end: record.end_millis,
            })
        })
        .collect();

    if valid.is_empty() {
        return UsageAnalyticsResult {
            total_seconds: 0,
            app_usage: Vec::new(),
            daily: Vec::new(),
            weekly: Vec::new(),
            sessions: Vec::new(),
            session_count: 0,
            total_session_seconds: 0,
            average_session_seconds: 0,
            longest_session_seconds: 0,
        };
    }

    let all_intervals: Vec<Interval> = valid
        .iter()
        .map(|record| Interval {
            start: record.start,
            end: record.end,
        })
        .collect();
    // The global total is a union across apps; per-app totals stay independent
    // so overlapping multi-window usage is only counted once in screen time.
    let merged_all = merge_intervals(all_intervals);
    let total_ms: i64 = merged_all
        .iter()
        .map(|interval| interval.end - interval.start)
        .sum();

    let mut by_app: std::collections::BTreeMap<String, Vec<Interval>> =
        std::collections::BTreeMap::new();
    for record in &valid {
        by_app
            .entry(record.package_name.clone())
            .or_default()
            .push(Interval {
                start: record.start,
                end: record.end,
            });
    }

    let mut app_usage = Vec::new();
    let mut sessions = Vec::new();
    for (package_name, intervals) in by_app {
        let merged = merge_intervals(intervals.clone());
        let app_ms: i64 = merged
            .iter()
            .map(|interval| interval.end - interval.start)
            .sum();
        if app_ms >= 1_000 {
            app_usage.push(AppUsageResult {
                package_name: package_name.clone(),
                total_seconds: app_ms / 1_000,
            });
        }

        for session in merge_intervals_with_gap(intervals, SESSION_GAP_MS) {
            for segment in split_by_day(session, offset_ms) {
                let duration_ms = segment.end - segment.start;
                if duration_ms < 1_000 {
                    continue;
                }
                sessions.push(SessionResult {
                    package_name: package_name.clone(),
                    start_millis: segment.start,
                    end_millis: segment.end,
                    duration_seconds: duration_ms / 1_000,
                });
            }
        }
    }
    app_usage.sort_by(|left, right| {
        right
            .total_seconds
            .cmp(&left.total_seconds)
            .then_with(|| left.package_name.cmp(&right.package_name))
    });
    sessions.sort_by(|left, right| {
        left.start_millis
            .cmp(&right.start_millis)
            .then_with(|| left.package_name.cmp(&right.package_name))
    });

    let first_day = day_start(merged_all[0].start, offset_ms);
    let last_day = day_start(merged_all[merged_all.len() - 1].end - 1, offset_ms);

    let mut daily_ms: std::collections::BTreeMap<i64, i64> = std::collections::BTreeMap::new();
    for interval in &merged_all {
        for segment in split_by_day(*interval, offset_ms) {
            *daily_ms
                .entry(day_start(segment.start, offset_ms))
                .or_default() += segment.end - segment.start;
        }
    }

    let mut daily = Vec::new();
    let mut day = first_day;
    while day <= last_day {
        daily.push(PeriodUsageResult {
            period_start_millis: day,
            period_end_millis: day + DAY_MS,
            total_seconds: daily_ms.get(&day).copied().unwrap_or(0) / 1_000,
        });
        day += DAY_MS;
    }

    let mut weekly_ms: std::collections::BTreeMap<i64, i64> = std::collections::BTreeMap::new();
    for (day, total) in &daily_ms {
        *weekly_ms.entry(week_start(*day, offset_ms)).or_default() += *total;
    }

    let first_week = week_start(first_day, offset_ms);
    let last_week = week_start(last_day, offset_ms);
    let mut weekly = Vec::new();
    let mut week = first_week;
    while week <= last_week {
        weekly.push(PeriodUsageResult {
            period_start_millis: week,
            period_end_millis: week + 7 * DAY_MS,
            total_seconds: weekly_ms.get(&week).copied().unwrap_or(0) / 1_000,
        });
        week += 7 * DAY_MS;
    }

    let session_count = sessions.len() as i64;
    let session_total: i64 = sessions
        .iter()
        .map(|session| session.duration_seconds)
        .sum();
    let longest_session_seconds = sessions
        .iter()
        .map(|session| session.duration_seconds)
        .max()
        .unwrap_or(0);
    let average_session_seconds = if session_count == 0 {
        0
    } else {
        session_total / session_count
    };

    UsageAnalyticsResult {
        total_seconds: total_ms / 1_000,
        app_usage,
        daily,
        weekly,
        sessions,
        session_count,
        total_session_seconds: session_total,
        average_session_seconds,
        longest_session_seconds,
    }
}

fn merge_intervals(mut intervals: Vec<Interval>) -> Vec<Interval> {
    intervals.sort_by_key(|interval| (interval.start, interval.end));
    let mut merged: Vec<Interval> = Vec::new();
    for interval in intervals {
        if let Some(last) = merged.last_mut() {
            if interval.start <= last.end {
                last.end = last.end.max(interval.end);
                continue;
            }
        }
        merged.push(interval);
    }
    merged
}

fn merge_intervals_with_gap(mut intervals: Vec<Interval>, gap_ms: i64) -> Vec<Interval> {
    intervals.sort_by_key(|interval| (interval.start, interval.end));
    let mut merged: Vec<Interval> = Vec::new();
    for interval in intervals {
        if let Some(last) = merged.last_mut() {
            if interval.start <= last.end + gap_ms {
                last.end = last.end.max(interval.end);
                continue;
            }
        }
        merged.push(interval);
    }
    merged
}

fn day_start(timestamp_ms: i64, offset_ms: i64) -> i64 {
    (timestamp_ms + offset_ms).div_euclid(DAY_MS) * DAY_MS - offset_ms
}

fn week_start(day_start_ms: i64, offset_ms: i64) -> i64 {
    let local_day = (day_start_ms + offset_ms).div_euclid(DAY_MS);
    let monday = local_day - (local_day + 3).rem_euclid(7);
    monday * DAY_MS - offset_ms
}

fn split_by_day(interval: Interval, offset_ms: i64) -> Vec<Interval> {
    let mut segments = Vec::new();
    let mut cursor = interval.start;
    while cursor < interval.end {
        let boundary = day_start(cursor, offset_ms) + DAY_MS;
        let end = interval.end.min(boundary);
        segments.push(Interval { start: cursor, end });
        cursor = end;
    }
    segments
}

#[cfg(test)]
mod tests {
    use super::*;

    const MINUTE: i64 = 60_000;
    const HOUR: i64 = 3_600_000;

    fn record(package_name: &str, start: i64, end: i64) -> UsageRecordInput {
        UsageRecordInput {
            package_name: package_name.to_string(),
            start_millis: start,
            end_millis: end,
        }
    }

    #[test]
    fn empty_input_returns_empty_result() {
        let result = analyze_usage(Vec::new(), 0);
        assert_eq!(result.total_seconds, 0);
        assert!(result.app_usage.is_empty());
        assert!(result.daily.is_empty());
        assert!(result.weekly.is_empty());
        assert!(result.sessions.is_empty());
    }

    #[test]
    fn overlapping_apps_are_not_double_counted_in_total() {
        let result = analyze_usage(
            vec![
                record("app.a", 0, 10 * MINUTE),
                record("app.b", 5 * MINUTE, 15 * MINUTE),
            ],
            0,
        );
        assert_eq!(result.total_seconds, 15 * 60);
        assert_eq!(result.app_usage[0].total_seconds, 10 * 60);
        assert_eq!(result.app_usage[1].total_seconds, 10 * 60);
        assert_eq!(result.daily[0].total_seconds, 15 * 60);
    }

    #[test]
    fn invalid_records_are_ignored() {
        let result = analyze_usage(
            vec![
                record("app.a", 10_000, 10_000),
                record("  ", 0, 10 * MINUTE),
                record("app.b", 0, 10 * MINUTE),
            ],
            0,
        );
        assert_eq!(result.total_seconds, 10 * 60);
        assert_eq!(result.app_usage.len(), 1);
        assert_eq!(result.app_usage[0].package_name, "app.b");
    }

    #[test]
    fn cross_midnight_interval_is_split_between_days() {
        let start = 1_767_571_200_000 + 23 * HOUR + 50 * MINUTE;
        let end = start + 20 * MINUTE;
        let result = analyze_usage(vec![record("app.a", start, end)], 0);

        assert_eq!(result.total_seconds, 20 * 60);
        assert_eq!(result.daily.len(), 2);
        assert_eq!(result.daily[0].total_seconds, 10 * 60);
        assert_eq!(result.daily[1].total_seconds, 10 * 60);
    }

    #[test]
    fn local_offset_sets_the_day_boundary() {
        let start = 1_767_571_200_000 + 17 * HOUR;
        let result = analyze_usage(vec![record("app.a", start, start + 2 * HOUR)], 7 * 60);

        assert_eq!(result.daily.len(), 1);
        assert_eq!(result.daily[0].period_start_millis, start);
        assert_eq!(result.daily[0].total_seconds, 2 * 60 * 60);
    }

    #[test]
    fn sessions_merge_short_gaps_and_split_long_gaps() {
        let result = analyze_usage(
            vec![
                record("app.a", 0, 5 * MINUTE),
                record("app.a", 5 * MINUTE + 20_000, 10 * MINUTE),
                record("app.a", 10 * MINUTE + 31_000, 12 * MINUTE),
            ],
            0,
        );

        assert_eq!(result.session_count, 2);
        assert_eq!(result.total_session_seconds, 689);
        assert_eq!(result.sessions[0].duration_seconds, (10 * MINUTE / 1_000));
        assert_eq!(result.longest_session_seconds, 10 * 60);
        assert_eq!(result.average_session_seconds, 344);
    }

    #[test]
    fn weekly_buckets_start_on_monday() {
        let monday = 1_767_571_200_000;
        let sunday = monday + 6 * DAY_MS;
        let next_monday = monday + 7 * DAY_MS;
        let result = analyze_usage(
            vec![
                record("app.a", monday + 10 * HOUR, monday + 11 * HOUR),
                record(
                    "app.a",
                    sunday + 23 * HOUR,
                    sunday + 23 * HOUR + 30 * MINUTE,
                ),
                record("app.a", next_monday, next_monday + 30 * MINUTE),
            ],
            0,
        );

        assert_eq!(result.weekly.len(), 2);
        assert_eq!(result.weekly[0].period_start_millis, monday);
        assert_eq!(result.weekly[0].total_seconds, 90 * 60);
        assert_eq!(result.weekly[1].period_start_millis, next_monday);
        assert_eq!(result.weekly[1].total_seconds, 30 * 60);
    }

    #[test]
    fn ranking_orders_by_duration_then_package() {
        let result = analyze_usage(
            vec![
                record("app.b", 0, 10 * MINUTE),
                record("app.a", 0, 20 * MINUTE),
                record("app.c", 0, 15 * MINUTE),
            ],
            0,
        );
        let names: Vec<&str> = result
            .app_usage
            .iter()
            .map(|app| app.package_name.as_str())
            .collect();
        assert_eq!(names, vec!["app.a", "app.c", "app.b"]);
    }
}
