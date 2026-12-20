import std;
import fs_quota from "..";

fn main() {
    var q = fs_quota::Quota { soft_limit: 60, hard_limit: 100, used: 40, reserved: 10 };
    var avail: i64 = 0;
    var over = false;
    // 01: remaining accounts for both used and reserved
    assert(fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 50 && !over);
    assert(fs_quota::reserve_bytes(q, 25) == 0 && q.reserved == 35);
    assert(fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 25 && over);

    // 02: exceeding hard limit rejected without mutating reserved
    let rc_ex = fs_quota::reserve_bytes(q, 30);
    assert(rc_ex == 2 && q.reserved == 35 && fs_quota::quota_diagnostic(rc_ex) == "hard storage quota exceeded");

    // 03: exact hard limit leaves 0 remaining
    assert(fs_quota::reserve_bytes(q, 25) == 0 && fs_quota::remaining_bytes(q, avail, over) == 0 && avail == 0);
    print("E2E OK");
}
