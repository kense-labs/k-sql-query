import std;
import sql_query from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let names = ["a", "x' OR 1=1 --", "", "x\0", "/registry/k"]; let bounds = [-1, 0, 2, 3]; let limits = [-1, 0, 1, 64, 65]; var k = 0;
    for a in 5 { for b in 4 { for c in 5 { for d in 2 {
        var q = sql_query::Query { name: "keep", limit: 23, .. };
        let want = (a == 0 || a == 1 || a == 4) && (b == 1 || b == 2) && (c == 2 || c == 3);
        let ok = sql_query::build_query(names[a], bounds[b], 2, limits[c], d == 1, q) == 0;
        var count = 0; for ch in q.sql { if ch == 63 { count += 1; } }
        law(k, want, ok, if ok { q.name[..] == names[a] && q.after == bounds[b] && q.until == 2 && q.limit == limits[c] && count == 4 && find(q.sql, "OR 1=1") == -1 && (find(q.sql, "deleted = 0") >= 0) == (d == 0) } else { q.sql.len == 0 && q.name[..] == "keep" && q.limit == 23 }); k += 1;
    } } } }
}
