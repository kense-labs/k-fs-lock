# k-fs-lock

K0106 · 跨进程文件锁 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

协作式进程锁，在可信私有目录原子创建带所有者标识的符号链接，释放核对进程和标识。with_lock 遇 K 异常时通过 defer 清理。依赖 POSIX 链接语义、每个持有者独占句柄且目录不受外部篡改。非内核建议锁，强制终止会遗留锁，不自动抢占。

## 架构与安装

公开接口与实现位于 [`fs_lock.k`](fs_lock.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_lock;`：

```sh
k add kense-labs/k-fs-lock --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_lock.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两个句柄的获取或释放全部四步序列，用独立所有者状态机核对每步返回、锁项和持有状态。端到端另启动 K 子进程竞争，检查空文件、外来链接、陈旧副本、异常清理和非 root 只读目录。未枚举系统调用内部交错。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
