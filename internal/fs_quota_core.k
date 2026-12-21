namespace fs_quota_core;
import std;

inline fn valid_quota_cfg(soft: i64, hard: i64, used: i64, reserved: i64) -> bool {
    return soft >= 0 && hard >= soft && used >= 0 && reserved >= 0;
}
