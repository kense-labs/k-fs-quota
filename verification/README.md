# 有限域契约验证

- 实现提交 `e31878f5550aba1c558f90e5eb186d14cdcee43a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为存储额度核算器，追踪硬限额、软限额、已用与预留字节，计算剩余可用额度并报告超软限与超硬限状态。
- [独立判据及枚举](model.k) 生成 37 个观察值，期望为真的有 16 个，为假的有 21 个。
- 输入边界为硬限 100、软限 60 下枚举已用与预留字节组合，校验预留计入硬限边界与无下溢剩余字节计算。
- 契约文件 SHA-256 为 `b6aac9693888acbf07bfbb448cc76b7c6c5f824cd139b3934266312a4f242889`。

## 结果

```text
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
states: 75 generated, 38 distinct, 0 left on queue, depth 2
actions (times enabled): Done=37 Evaluate=37
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if committed > q.hard_limit` 改为 `if q.used > q.hard_limit` 后，第 5 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
