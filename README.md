# k-fs-quota

K0119 · 存储额度查询 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

存储额度核算器，追踪硬限额、软限额、已用与预留字节，计算剩余可用额度并报告超软限与超硬限状态。

## 架构与安装

根门面 [`fs_quota.k`](fs_quota.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_quota;`：

```sh
k add kense-labs/k-fs-quota --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_quota.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：硬限 100、软限 60 下枚举已用与预留字节组合，校验预留计入硬限边界与无下溢剩余字节计算。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
