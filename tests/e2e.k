import std;
import sql_query from "..";
import sql_query.internal.query_db;
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let path = str(dir, "/query-", random_seed());
    var db = query_db::Tx { .. }; assert(query_db::begin_tx(path, db) == 0);
    var st = query_db::Insert { .. }; var q = sql_query::Query { .. }; var ids: i64[>..] = [];
    let key = "a' OR 1=1 --"; assert(sql_query::build_query(key, 0, 100, 64, true, q) == 0 && find(q.sql, key) < 0);
    assert(sql_query::select_ids(q, db.page, ids) == 0 && ids.len == 0);
    assert(query_db::prepare(db, key, 0, false, 0, st) == 0 && query_db::append(db, st, "", true) == 0);
    assert(query_db::prepare(db, "other", 0, false, 0, st) == 0 && query_db::append(db, st, "x", false) == 0);
    assert(query_db::prepare(db, key, 1, true, 0, st) == 0 && query_db::append(db, st, "", true) == 0);
    assert(sql_query::select_ids(q, db.page, ids) == 0 && ids.len == 2 && ids[0] == 1 && ids[1] == 3);
    assert(query_db::commit(db) == 0); defer delete_file(path);
    assert(query_db::begin_tx(path, db) == 0);
    assert(sql_query::build_query(key, 0, 100, 64, false, q) == 0 && sql_query::select_ids(q, db.page, ids) == 0 && ids.len == 1 && ids[0] == 1);
    q.sql = "SELECT * FROM kine"; assert(sql_query::select_ids(q, db.page, ids) == 4 && ids.len == 1);
    query_db::request_close(db); assert(query_db::rollback(db) == 0); assert(sql_query::build_query(key, 0, 1, 1, true, q) == 0 && sql_query::select_ids(q, db.page, ids) == 5 && ids[0] == 1);
    assert(sql_query::query_diagnostic(3) == "invalid limit"); print("E2E OK");
}
