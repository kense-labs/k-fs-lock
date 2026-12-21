import std;
import fs_lock from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let root = str("model-lock-", random_seed()); assert(make_dir(root)); var k = 0;
    for mask in 256 {
        var a = fs_lock::Lock { .. }; var b = fs_lock::Lock { .. }; var owner = 0; var ok = true; var want = false; var actual = false;
        for step in 4 {
            let op = (mask >> (step * 2)) & 3; let who = 1 + op % 2;
            want = if op < 2 { owner == 0 } else { owner == who };
            var rc = 0;
            if op == 0 { rc = fs_lock::try_lock(root, "x", a); } else if op == 1 { rc = fs_lock::try_lock(root, "x", b); } else if op == 2 { rc = fs_lock::unlock(a); } else { rc = fs_lock::unlock(b); }
            actual = rc == 0; if want { owner = if op < 2 { who } else { 0 }; }
            let path = str(root, "/x.lock"); let held = stat_kind(path, false) != 0;
            if actual != want || held != (owner != 0) || (a.token.len > 0) != (owner == 1) || (b.token.len > 0) != (owner == 2) { ok = false; }
        }
        law(k, want, actual, ok); k += 1;
        let p = str(root, "/x.lock"); if stat_kind(p, false) != 0 { delete_file(p); }
    }
    var h = fs_lock::Lock { .. };
    let rc_acq = fs_lock::try_lock(root, "chk", h);
    let post_chk = fs_lock::is_locked(h) && fs_lock::is_occupied(root, "chk") && fs_lock::verify_owner(h) && fs_lock::unlock(h) == 0 && !fs_lock::is_locked(h) && !fs_lock::is_occupied(root, "chk");
    law(k, true, rc_acq == 0, post_chk);
    assert(delete_dir(root));
}
