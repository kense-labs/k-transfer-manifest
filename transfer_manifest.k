namespace transfer_manifest;
import std;
import .internal.transfer_manifest_core;

struct ManifestSummary {
    ok:          bool = false,
    rc:          i64  = 0,
    entry_count: i64  = 0,
    total_bytes: i64  = 0,
}

inline fn manifest_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_max_entries"; }
    if rc == 2 { return "malformed_manifest_entry"; }
    if rc == 3 { return "duplicate_manifest_path"; }
    if rc == 4 { return "manifest_entry_limit_exceeded"; }
    return "unknown_manifest_error";
}

// Line format: "rel/path|size|hex_digest"
fn read_manifest(doc: const u8[:], max_entries: i64) -> ManifestSummary {
    if max_entries < 1 || max_entries > 32 {
        return ManifestSummary { ok: false, rc: 1, .. };
    }
    var seen:    u64[32] = [0; 32];
    var entries: i64     = 0;
    var total_b: i64     = 0;
    var start:   i64     = 0;

    for i in 0..doc.len + 1 {
        if i == doc.len || doc[i] == 10 {
            if i > start {
                let line = doc[start..i];
                var b1: i64 = -1; var b2: i64 = -1;
                for j in line.len {
                    if line[j] == 124 {
                        if b1 < 0 { b1 = j; }
                        else if b2 < 0 { b2 = j; }
                        else { return ManifestSummary { ok: false, rc: 2, .. }; }
                    }
                }
                if b1 <= 0 || b2 <= b1 + 1 || b2 + 1 >= line.len {
                    return ManifestSummary { ok: false, rc: 2, .. };
                }
                let path = line[..b1];
                let sz = transfer_manifest_core::parse_size(line[b1 + 1..b2]);
                let dig = line[b2 + 1..];
                if !transfer_manifest_core::safe_rel_path(path) || sz < 0 || !transfer_manifest_core::is_hex_digest(dig) {
                    return ManifestSummary { ok: false, rc: 2, .. };
                }
                if entries >= max_entries {
                    return ManifestSummary { ok: false, rc: 4, .. };
                }
                let ph = transfer_manifest_core::hash_path(path);
                for k in entries {
                    if seen[k] == ph {
                        return ManifestSummary { ok: false, rc: 3, .. };
                    }
                }
                seen[entries] = ph;
                entries += 1;
                total_b += sz;
            }
            start = i + 1;
        }
    }
    return ManifestSummary { ok: true, rc: 0, entry_count: entries, total_bytes: total_b };
}
