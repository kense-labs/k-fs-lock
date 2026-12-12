import std;
import os;
import fs_lock from "..";
fn main() {
    var root = str(""); arg(1, root); var h = fs_lock::Lock { .. };
    let rc = fs_lock::try_lock(root, "shared", h);
    if rc == 2 { exit(23); } assert(rc == 0 && fs_lock::unlock(h) == 0);
}
