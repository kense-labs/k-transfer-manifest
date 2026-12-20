import std;
import transfer_manifest from "..";

fn main() {
    // 01: valid multi-entry manifest including zero-byte file
    let doc = "a/file1.bin|120|deadbeef\nb/empty|0|01234567";
    let r1 = transfer_manifest::read_manifest(doc, 4);
    assert(r1.ok && r1.entry_count == 2 && r1.total_bytes == 120);

    // 02: diagnostics for duplicate path, traversal, bad digest, limit exceeded
    let e1 = transfer_manifest::read_manifest("a|10|deadbeef\na|20|cafebabe", 4);
    assert(!e1.ok && e1.rc == 3 && transfer_manifest::manifest_diagnostic(e1.rc) == "duplicate_manifest_path");
    let e2 = transfer_manifest::read_manifest("../bad|10|deadbeef", 4);
    assert(!e2.ok && e2.rc == 2 && transfer_manifest::manifest_diagnostic(e2.rc) == "malformed_manifest_entry");
    let e3 = transfer_manifest::read_manifest("a|10|zzzzzzzz", 4);
    assert(!e3.ok && e3.rc == 2);
    let e4 = transfer_manifest::read_manifest(doc, 1);
    assert(!e4.ok && e4.rc == 4 && transfer_manifest::manifest_diagnostic(e4.rc) == "manifest_entry_limit_exceeded");

    // 03: empty manifest succeeds with 0 entries
    let r0 = transfer_manifest::read_manifest("", 4);
    assert(r0.ok && r0.entry_count == 0 && r0.total_bytes == 0);
    print("E2E OK");
}
