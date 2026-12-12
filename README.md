# k-fs-lock

K0106 · 跨进程文件锁 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

协作式进程锁，在可信私有目录原子创建带所有者标识的符号链接，释放核对进程和标识。with_lock 遇 K 异常时通过 defer 清理。依赖 POSIX 链接语义、每个持有者独占句柄且目录不受外部篡改。非内核建议锁，强制终止会遗留锁，不自动抢占。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-lock` 和 `k lock`，然后在源码中使用 `import fs_lock;`。

[实现](fs_lock.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两个句柄的获取或释放全部四步序列，用独立所有者状态机核对每步返回、锁项和持有状态。端到端另启动 K 子进程竞争，检查空文件、外来链接、陈旧副本、异常清理和非 root 只读目录。未枚举系统调用内部交错。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
