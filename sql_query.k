namespace sql_query;
import std;
import .internal.query_db;
struct Query { sql: u8[..320] = "", name: u8[..57] = "", after: i64 = 0, until: i64 = 0, limit: i64 = 0, all_events: bool = false, }
fn query_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid key"; } if rc == 2 { return "invalid revision range"; } if rc == 3 { return "invalid limit"; } if rc == 4 { return "unrecognized statement"; } return "invalid snapshot";
}
// Bindings are separate from SQL: name, exclusive lower bound, inclusive upper bound, limit.
fn build_query(name: const u8[:], after: i64, until: i64, limit: i64, all_events: bool, out: Query&) -> i64 {
    if name.len == 0 || name.len > 57 { return 1; } for c in name { if c < 32 || c > 126 { return 1; } }
    if after < 0 || until < after { return 2; } if limit < 1 || limit > 64 { return 3; }
    let sql = str("SELECT id,name,created,deleted,create_revision,prev_revision,lease,value,old_value FROM kine WHERE name = ? AND id > ? AND id <= ?", if all_events { "" } else { " AND deleted = 0" }, " ORDER BY id LIMIT ?");
    out = Query { sql, name, after, until, limit, all_events }; return 0;
}
// Return ordered rowids in a validated, immutable k-sql-tx snapshot.
fn select_ids(q: const Query&, data: const u8[:], ids: i64[>..]&) -> i64 {
    var check = Query { .. }; let rc = build_query(q.name, q.after, q.until, q.limit, q.all_events, check);
    if rc != 0 { return rc; } if q.sql[..] != check.sql[..] { return 4; }
    if !query_db::inspect(data) { return 5; }
    let count = query_db::get16(data, 4099); var matches: i64[>..] = [];
    for i in count {
        if i + 1 <= q.after { continue; } if i + 1 > q.until || matches.len >= q.limit { break; }
        let r = query_db::offset(data, i); let end = r + 10 + query_db::size(data[r + 2]);
        if data[r + 10..end] == q.name[..] && (q.all_events || data[end + 1] == 0) { matches.push(i + 1); }
    }
    ids.clear(); for id in matches { ids.push(id); } return 0;
}
