namespace codec_xdr;

import std;
import .internal.codec_xdr_core;

struct XdrOpaque {
    data_len:    i64 = 0,
    pad_len:     i64 = 0,
    total_bytes: i64 = 0,
}

inline fn xdr_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_buffer"; }
    return "nonzero_padding";
}

inline fn pad4_len(n: i64) -> i64 {
    return codec_xdr_core::pad4(n);
}

inline fn unpack_value(buf: const u8[:], out: XdrOpaque&) -> i64 {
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

inline fn pack_u32(val: u32, out: u8[>..]&) {
    out.push(((val >> 24) & 0xff) as u8);
    out.push(((val >> 16) & 0xff) as u8);
    out.push(((val >> 8) & 0xff) as u8);
    out.push((val & 0xff) as u8);
}

inline fn unpack_u32(buf: const u8[:], offset: i64, out: u32&) -> i64 {
    out = 0;
    if offset < 0 || offset + 4 > buf.len {
        return 1;
    }
    out = ((buf[offset] as u32) << 24)
        | ((buf[offset + 1] as u32) << 16)
        | ((buf[offset + 2] as u32) << 8)
        | buf[offset + 3];
    return 0;
}

inline fn pack_u64(val: u64, out: u8[>..]&) {
    out.push(((val >> 56) & 0xff) as u8);
    out.push(((val >> 48) & 0xff) as u8);
    out.push(((val >> 40) & 0xff) as u8);
    out.push(((val >> 32) & 0xff) as u8);
    out.push(((val >> 24) & 0xff) as u8);
    out.push(((val >> 16) & 0xff) as u8);
    out.push(((val >> 8) & 0xff) as u8);
    out.push((val & 0xff) as u8);
}

inline fn unpack_u64(buf: const u8[:], offset: i64, out: u64&) -> i64 {
    out = 0;
    if offset < 0 || offset + 8 > buf.len {
        return 1;
    }
    out = ((buf[offset] as u64) << 56)
        | ((buf[offset + 1] as u64) << 48)
        | ((buf[offset + 2] as u64) << 40)
        | ((buf[offset + 3] as u64) << 32)
        | ((buf[offset + 4] as u64) << 24)
        | ((buf[offset + 5] as u64) << 16)
        | ((buf[offset + 6] as u64) << 8)
        | buf[offset + 7];
    return 0;
}

inline fn pack_opaque(data: const u8[:], out: u8[>..]&) -> bool {
    let dlen = data.len;
    if dlen < 0 || dlen > 65536 {
        return false;
    }
    pack_u32(dlen as u32, out);
    for i in dlen {
        out.push(data[i]);
    }
    let pad_n = codec_xdr_core::pad4(dlen);
    for i in pad_n {
        out.push(0);
    }
    return true;
}
