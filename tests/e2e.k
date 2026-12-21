import std;
import codec_xdr from "..";

fn main() {
    var v = codec_xdr::XdrOpaque { .. };
    // len=3 ("abc") + 1 zero pad = 8 bytes
    let good: u8[8] = [0, 0, 0, 3, 97, 98, 99, 0];
    assert(codec_xdr::unpack_value(good, v) == 0 && v.data_len == 3 && v.pad_len == 1 && v.total_bytes == 8);

    // Non-zero pad byte MUST be rejected
    let dirty: u8[8] = [0, 0, 0, 3, 97, 98, 99, 1];
    let rc_d = codec_xdr::unpack_value(dirty, v);
    assert(rc_d == 2 && codec_xdr::xdr_diagnostic(rc_d) == "nonzero_padding" && v.total_bytes == 0);

    // Truncated buffer rejected
    let short_buf: u8[6] = [0, 0, 0, 3, 97, 98];
    assert(codec_xdr::unpack_value(short_buf, v) == 1);

    // Too-short header and oversized length rejected
    let tiny: u8[2] = [0, 1];
    assert(codec_xdr::unpack_value(tiny, v) == 1);
    let huge: u8[4] = [0, 2, 0, 0];
    assert(codec_xdr::unpack_value(huge, v) == 1);

    // New APIs: pad4_len, pack_opaque, pack_u32/unpack_u32, pack_u64/unpack_u64
    assert(codec_xdr::pad4_len(0) == 0 && codec_xdr::pad4_len(1) == 3 && codec_xdr::pad4_len(4) == 0);
    var pbuf: u8[>..] = [];
    let msg: u8[5] = [10, 20, 30, 40, 50];
    assert(codec_xdr::pack_opaque(msg, pbuf) && pbuf.len == 12);
    assert(codec_xdr::unpack_value(pbuf[..], v) == 0 && v.data_len == 5 && v.pad_len == 3 && v.total_bytes == 12);

    var nbuf: u8[>..] = [];
    codec_xdr::pack_u32(0x12345678, nbuf);
    codec_xdr::pack_u64(0x0102030405060708, nbuf);
    var u32v: u32 = 0;
    var u64v: u64 = 0;
    assert(codec_xdr::unpack_u32(nbuf[..], 0, u32v) == 0 && u32v == 0x12345678);
    assert(codec_xdr::unpack_u64(nbuf[..], 4, u64v) == 0 && u64v == 0x0102030405060708);
    assert(codec_xdr::unpack_u64(nbuf[..], 8, u64v) == 1);
    print("E2E OK");
}
