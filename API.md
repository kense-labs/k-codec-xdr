# 外部数据表示接口草案

建议导入名为 `codec_xdr`。以下为讨论用伪签名，未承诺 K ABI。

```text
unpack_value(buf: const u8[:], out: XdrOpaque&) -> i64
pack_opaque(data: const u8[:], out: u8[>..]&) -> bool
pack_u32(val: u32, out: u8[>..]&)
unpack_u32(buf: const u8[:], offset: i64, out: u32&) -> i64
pack_u64(val: u64, out: u8[>..]&)
unpack_u64(buf: const u8[:], offset: i64, out: u64&) -> i64
pad4_len(n: i64) -> i64
xdr_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为外部数据表示构造最小有效模式与二进制片段，调用 unpack_value。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
