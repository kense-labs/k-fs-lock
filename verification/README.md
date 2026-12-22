# 有限域契约验证

- 实现提交 `0a5a047ce2cc7e99b4f988d4dbc0641f92d86744`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为协作式进程锁，在可信私有目录原子创建带所有者标识的符号链接，释放核对进程和标识。with_lock 遇 K 异常时通过 defer 清理。依赖 POSIX 链接语义、每个持有者独占句柄且目录不受外部篡改。非内核建议锁，强制终止会遗留锁，不自动抢占。
- [独立判据及枚举](model.k) 生成 257 个观察值，期望为真的有 87 个，为假的有 170 个。
- 输入边界为两个句柄的获取或释放全部四步序列，用独立所有者状态机核对每步返回、锁项和持有状态。端到端另启动 K 子进程竞争，检查空文件、外来链接、陈旧副本、异常清理和非 root 只读目录。未枚举系统调用内部交错。
- 契约文件 SHA-256 为 `ade831d1bf6657cde36ed58c73d87bd12842e840010f49e4312f1d697cecf8d5`。

## 结果

```text
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
states: 515 generated, 258 distinct, 0 left on queue, depth 2
actions (times enabled): Done=257 Evaluate=257
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `handle.pid = 0;
    return 0;` 改为 `handle.pid = 0;
    return 3;` 后，第 8 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
