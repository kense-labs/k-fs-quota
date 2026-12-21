import std;
import fs_quota from "..";

fn main() {
    var q = fs_quota::Quota { soft_limit: 60, hard_limit: 100, used: 40, reserved: 10 };
    var avail: i64 = 0;
    var over = false;
    // 01: remaining accounts for both used and reserved
    assert(fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 50 && !over);
    assert(fs_quota::utilization_pct(q) == 50);
    assert(fs_quota::reserve_bytes(q, 25) == 0 && q.reserved == 35);
    assert(fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 25 && over);

    // 02: commit_reserved, release_reserved, free_bytes
    assert(fs_quota::commit_reserved(q, 20) == 0 && q.used == 60 && q.reserved == 15);
    assert(fs_quota::release_reserved(q, 5) == 0 && q.reserved == 10);
    assert(fs_quota::free_bytes(q, 10) == 0 && q.used == 50);
    assert(fs_quota::commit_reserved(q, 99) == 1 && fs_quota::release_reserved(q, -1) == 1 && fs_quota::free_bytes(q, 99) == 1);

    // 03: exceeding hard limit rejected without mutating reserved
    let rc_ex = fs_quota::reserve_bytes(q, 50);
    assert(rc_ex == 2 && q.reserved == 10 && fs_quota::quota_diagnostic(rc_ex) == "hard storage quota exceeded");

    // 04: exact hard limit leaves 0 remaining
    assert(fs_quota::reserve_bytes(q, 40) == 0 && fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 0);

    // 05: invalid quota config & already-exceeded hard limit diagnostics
    var bad_q = fs_quota::Quota { soft_limit: 100, hard_limit: 50, used: 0, reserved: 0 };
    let rc_cfg = fs_quota::remaining_bytes(bad_q, avail, over);
    assert(rc_cfg == 1 && fs_quota::quota_diagnostic(rc_cfg) == "invalid quota limits or counters");
    var over_q = fs_quota::Quota { soft_limit: 60, hard_limit: 100, used: 80, reserved: 30 };
    assert(fs_quota::remaining_bytes(over_q, avail, over) == 2 && over);
    assert(fs_quota::quota_diagnostic(0) == "ok");
    print("E2E OK");
}
