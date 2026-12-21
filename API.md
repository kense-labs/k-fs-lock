# 跨进程文件锁接口草案

建议导入名为 `fs_lock`。以下为讨论用伪签名，未承诺 K ABI。

```text
lock_diagnostic(rc) -> const u8[:]
is_locked(handle) -> bool
is_occupied(root, name) -> bool
verify_owner(handle) -> bool
try_lock(root, name, handle) -> i64
unlock(handle) -> i64
with_lock<Body>(root, name) -> i64
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 根路径与文件项，首个夹具使用「为跨进程文件锁构造最小有效根路径与文件项，调用 try_lock。对照组覆盖临时目录、空文件与链接」 |
| 成功 | 返回文件操作结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。权限不足不遗留半写入文件 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
