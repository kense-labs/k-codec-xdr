# k-codec-xdr

K0273 · 外部数据表示 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 4506 XDR 外部数据表示解包器，解析大端 32 位整数与 4 字节对齐变长不透明块，强制校验填充字节为零。

## 架构与安装

根门面 [`codec_xdr.k`](codec_xdr.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_xdr;`：

```sh
k add kense-labs/k-codec-xdr --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_xdr.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖不同数据长度 0..5、合法零填充与非零脏填充字节、以及截断缓冲共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
