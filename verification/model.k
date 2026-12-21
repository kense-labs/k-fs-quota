import std;
import fs_quota from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let vals: i64[6] = [0, 30, 50, 60, 80, 110];
    for ui in 6 {
        for ri in 6 {
            let u = vals[ui];
            let r = vals[ri];
            var q = fs_quota::Quota { soft_limit: 60, hard_limit: 100, used: u, reserved: r };
            let want = u + r <= 100;
            var avail: i64 = -1;
            var over = false;
            let rc = fs_quota::remaining_bytes(q, avail, over);
            var ok = true;
            if want {
                if rc != 0 || avail != 100 - (u + r) || over != (u + r > 60) { ok = false; }
            } else {
                if rc == 0 || avail != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var q2 = fs_quota::Quota { soft_limit: 60, hard_limit: 100, used: 20, reserved: 30 };
    let rc_c = fs_quota::commit_reserved(q2, 10);
    let rc_r = fs_quota::release_reserved(q2, 10);
    let rc_f = fs_quota::free_bytes(q2, 5);
    let pct = fs_quota::utilization_pct(q2);
    law(k, true, rc_c == 0 && rc_r == 0 && rc_f == 0, q2.used == 25 && q2.reserved == 10 && pct == 35);
}
