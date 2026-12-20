import std;
import transfer_manifest from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let docs = [
        "",
        "a|10|deadbeef",
        "a|10|deadbeef\nb|20|cafebabe",
        "a|10|deadbeef\na|10|deadbeef",
        "/abs|10|deadbeef",
        "a|10|nothex!!",
    ];
    let cnts = [0, 1, 2, -1, -1, -1];
    let tots = [0, 10, 30, 0, 0, 0];
    for di in 6 {
        for lim in 1..4 {
            let r = transfer_manifest::read_manifest(docs[di], lim);
            let exp = cnts[di] >= 0 && cnts[di] <= lim;
            let post = if exp {
                r.rc == 0 && r.entry_count == cnts[di] && r.total_bytes == tots[di]
            } else {
                r.rc != 0 && r.entry_count == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
