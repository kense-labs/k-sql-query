# k-sql-query

K0606 · 参数化查询构造 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Kine 九列事件历史查询。固定投影与四个位置参数，按 ASCII 键精确匹配，修订下开上闭，升序，限制 1 至 64 条。可过滤删除事件，过滤不等于求最新存活状态。支持在 k-sql-tx 双页快照中执行并返回行号，拒绝语句文本改写。未实现任意 SQL、索引、WAL 与在线 Kine。

## 使用与验证

在消费项目运行 `k add kense-labs/k-sql-query` 和 `k lock`，然后在源码中使用 `import sql_query;`。

[实现](sql_query.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种键、四个下界、五个行数上限与两种删除过滤策略。检查占位符、参数分离和失败保留。临时库另测空表、带引号的键、NULL、删除、重开、关闭与回滚。未穷举所有 SQL 文本和并发调度。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
