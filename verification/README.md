# 有限域契约验证

- 实现提交 `29a8029d5d2022c675c67752087240a5140b4850`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Kine 九列事件历史查询。固定投影与四个位置参数，按 ASCII 键精确匹配，修订下开上闭，升序，限制 1 至 64 条。可过滤删除事件，过滤不等于求最新存活状态。支持在 k-sql-tx 双页快照中执行并返回行号，拒绝语句文本改写。未实现任意 SQL、索引、WAL 与在线 Kine。
- [独立判据及枚举](model.k) 生成 200 个观察值，期望为真的有 24 个，为假的有 176 个。
- 输入边界为五种键、四个下界、五个行数上限与两种删除过滤策略。检查占位符、参数分离和失败保留。临时库另测空表、带引号的键、NULL、删除、重开、关闭与回滚。未穷举所有 SQL 文本和并发调度。
- 契约文件 SHA-256 为 `0bdf31342aae392de9c6573433342d3ea315a06480780adb6895f6e6624a14b2`。

## 结果

```text
states: 399 generated, 200 distinct, 0 left on queue, depth 2
actions (times enabled): Done=199 Evaluate=199
VERDICT: PASS
states: 401 generated, 201 distinct, 0 left on queue, depth 2
actions (times enabled): Done=200 Evaluate=200
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `limit < 1 || limit > 64` 改为 `limit < 1 || limit >= 64` 后，第 16 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
