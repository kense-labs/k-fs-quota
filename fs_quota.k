namespace fs_quota;
import std;
import .internal.fs_quota_core;

struct Quota {
    soft_limit: i64 = 60,
    hard_limit: i64 = 100,
    used:       i64 = 0,
    reserved:   i64 = 0,
}

inline fn quota_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid quota limits or counters"; }
    return "hard storage quota exceeded";
}

inline fn remaining_bytes(q: Quota&, avail: i64&, over_soft: bool&) -> i64 {
    avail = 0;
    over_soft = false;
    if !fs_quota_core::valid_quota_cfg(q.soft_limit, q.hard_limit, q.used, q.reserved) {
        return 1;
    }
    let committed = q.used + q.reserved;
    if committed > q.hard_limit {
        over_soft = true;
        return 2;
    }
    avail = q.hard_limit - committed;
    over_soft = committed > q.soft_limit;
    return 0;
}

inline fn reserve_bytes(q: Quota&, amount: i64) -> i64 {
    if amount < 0 { return 1; }
    var avail: i64 = 0;
    var over = false;
    let rc = remaining_bytes(q, avail, over);
    if rc != 0 { return rc; }
    if amount > avail { return 2; }
    q.reserved += amount;
    return 0;
}

inline fn commit_reserved(q: Quota&, amount: i64) -> i64 {
    if amount < 0 || amount > q.reserved { return 1; }
    q.reserved -= amount;
    q.used += amount;
    return 0;
}

inline fn release_reserved(q: Quota&, amount: i64) -> i64 {
    if amount < 0 || amount > q.reserved { return 1; }
    q.reserved -= amount;
    return 0;
}

inline fn free_bytes(q: Quota&, amount: i64) -> i64 {
    if amount < 0 || amount > q.used { return 1; }
    q.used -= amount;
    return 0;
}

inline fn utilization_pct(q: Quota&) -> i64 {
    if q.hard_limit <= 0 { return 0; }
    return ((q.used + q.reserved) * 100) / q.hard_limit;
}
