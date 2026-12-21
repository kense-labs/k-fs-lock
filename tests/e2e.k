import std;
import fs_lock from "..";
import os;
import exception;
fn child(root: const u8[:]) -> i32 {
    let argv = str("k\x00run\x00tests/child.k\x00--\x00", root, "\x00\x00"); let id = proc_spawn_ex(argv, "", "", true, "", false, false); assert(id > 0);
    let code = proc_wait(id); proc_close(id); return code;
}
fn main() {
    let root = str("lock-", random_seed()); assert(make_dir(root)); let p = str(root, "/shared.lock");
    var h = fs_lock::Lock { .. }; assert(!fs_lock::is_locked(h) && !fs_lock::is_occupied(root, "shared"));
    assert(fs_lock::try_lock(root, "shared", h) == 0 && fs_lock::is_locked(h) && fs_lock::is_occupied(root, "shared") && fs_lock::verify_owner(h) && child(root) == 23);
    var stale = h; assert(fs_lock::unlock(h) == 0 && child(root) == 0);
    assert(fs_lock::try_lock(root, "shared", h) == 0 && fs_lock::unlock(stale) == 3 && fs_lock::unlock(h) == 0);
    assert(write_file(p, "") && fs_lock::try_lock(root, "shared", h) == 2 && stat_size(p, false) == 0 && delete_file(p));
    assert(symlink("other", p) && fs_lock::try_lock(root, "shared", h) == 2 && delete_file(p));
    if getuid() != 0 { assert(chmod(root, 365)); let rc = fs_lock::try_lock(root, "shared", h); assert(chmod(root, 448)); assert(rc == 4 && stat_kind(p, false) == 0); }
    fn interrupted() { exception::throw(7); }
    fn run() { fs_lock::with_lock(root, "shared", interrupted); }
    var caught = false; exception::try<i64>(run) { e => caught = e == 7; };
    assert(caught && stat_kind(p, false) == 0 && child(root) == 0);
    assert(fs_lock::lock_diagnostic(fs_lock::try_lock(root, "../a", h)) == "invalid path" && delete_dir(root));
    print("E2E OK");
}
