namespace codec_xdr;

import std;
import .internal.codec_xdr_core;

struct XdrOpaque {
    data_len:    i64 = 0,
    pad_len:     i64 = 0,
    total_bytes: i64 = 0,
}

fn xdr_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_buffer"; }
    return "nonzero_padding";
}

fn unpack_value(buf: const u8[:], out: XdrOpaque&) -> i64 {
    out = XdrOpaque { .. };
    if buf.len < 4 {
        return 1;
    }
    let dlen = codec_xdr_core::read_be_u32(buf, 0);
    if dlen < 0 || dlen > 65536 {
        return 1;
    }
    let pad_n = codec_xdr_core::pad4(dlen);
    let total = 4 + dlen + pad_n;
    if total > buf.len {
        return 1;
    }
    for i in pad_n {
        if buf[4 + dlen + i] != 0 {
            return 2;
        }
    }
    out = XdrOpaque { data_len: dlen, pad_len: pad_n, total_bytes: total };
    return 0;
}
