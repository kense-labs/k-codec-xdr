namespace codec_xdr_core;

import std;

inline fn read_be_u32(buf: const u8[:], off: i64) -> i64 {
    return ((buf[off] as i64) << 24)
        | ((buf[off + 1] as i64) << 16)
        | ((buf[off + 2] as i64) << 8)
        | (buf[off + 3]);
}

inline fn pad4(n: i64) -> i64 {
    let rem = n & 3;
    return if rem == 0 { 0 } else { 4 - rem };
}
