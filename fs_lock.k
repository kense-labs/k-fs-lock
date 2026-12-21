namespace fs_lock;
import std;
import os;
// Cooperative POSIX lock. The atomic symlink creation is the only acquisition point.
// Use a private directory and a unique, non-shared handle per owner.
struct Lock { path: u8[..4095] = "", token: u8[..127] = "", pid: i64 = 0 }
inline fn lock_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid path"; } if rc == 2 { return "occupied"; } if rc == 3 { return "not owner"; } return "filesystem failure"; }
inline fn try_lock(root: const u8[:], name: const u8[:], handle: Lock&) -> i64 {
    if handle.token.len != 0 { return 2; }
    if root.len == 0 || root.len > 3800 || contains(root, 0) || stat_kind(root, false) != 2 { return 1; }
    if name.len == 0 || name.len > 250 || name == "." || name == ".." || contains(name, 0) || contains(name, 47) { return 1; }
    var path = str(""); if !realpath(root, path) || path.len > 3800 { return 1; }
    format(path, "/", name, ".lock");
    let token = str("owner-", getpid(), "-", random_seed(), "-", random_seed());
    if !symlink(token, path) { return if stat_kind(path, false) != 0 { 2 } else { 4 }; }
    handle.path = path; handle.token = token; handle.pid = getpid(); return 0;
}
inline fn unlock(handle: Lock&) -> i64 {
    if handle.pid != getpid() || handle.token.len == 0 { return 3; }
    var actual = str(""); if !readlink(handle.path[..], actual) || actual[..] != handle.token[..] { return 3; }
    if !delete_file(handle.path[..]) { return 4; }
    handle.path = ""; handle.token = ""; handle.pid = 0; return 0;
}
inline fn with_lock<Body>(root: const u8[:], name: const u8[:]) -> i64 {
    var h = Lock { .. }; let rc = try_lock(root, name, h); if rc != 0 { return rc; }
    defer { if h.token.len != 0 { unlock(h); } }
    Body(); return unlock(h);
}
