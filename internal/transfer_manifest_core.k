namespace transfer_manifest_core;
import std;

inline fn safe_rel_path(p: const u8[:]) -> bool {
    if p.len == 0 || p[0] == 47 { return false; }
    for i in p.len {
        if p[i] == 0 { return false; }
        if i + 1 < p.len && p[i] == 46 && p[i + 1] == 46 { return false; }
    }
    return true;
}

inline fn parse_size(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 1000000000 { return -1; }
    }
    return v;
}

inline fn is_hex_digest(s: const u8[:]) -> bool {
    if s.len < 8 || s.len > 64 { return false; }
    for i in s.len {
        let c = s[i];
        let ok = (c >= 48 && c <= 57) || (c >= 97 && c <= 102) || (c >= 65 && c <= 70);
        if !ok { return false; }
    }
    return true;
}

inline fn hash_path(p: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in p.len { h = (h ^ (p[i] as u64)) * 1099511628211; }
    return h;
}
