import std;
import codec_xdr from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for dlen in 1..7 {
        for dirty_pad in 2 {
            for trunc in 2 {
                let pad_n = codec_xdr::pad4_len(dlen);
                var buf: u8[>..] = [];
                buf.push(0);
                buf.push(0);
                buf.push(0);
                buf.push(dlen as! u8);
                for j in dlen { buf.push(65); }
                for j in pad_n {
                    buf.push(if dirty_pad == 1 && j == pad_n - 1 { 0x55 } else { 0 });
                }
                let use_len = if trunc == 1 { buf.len - 1 } else { buf.len };
                let expected = trunc == 0 && (pad_n == 0 || dirty_pad == 0);
                var v = codec_xdr::XdrOpaque { .. };
                let rc = codec_xdr::unpack_value(buf[..use_len], v);
                let actual = rc == 0;
                let post = if expected {
                    v.data_len == dlen && v.pad_len == pad_n && v.total_bytes == 4 + dlen + pad_n
                } else {
                    v.total_bytes == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var pbuf: u8[>..] = [];
    let msg: u8[5] = [10, 20, 30, 40, 50];
    let ok = codec_xdr::pack_opaque(msg, pbuf);
    var v = codec_xdr::XdrOpaque { .. };
    let rc = codec_xdr::unpack_value(pbuf[..], v);
    law(idx, true, ok && rc == 0, v.data_len == 5 && v.pad_len == 3 && v.total_bytes == 12);
    idx += 1;
    var nbuf: u8[>..] = [];
    codec_xdr::pack_u32(0x12345678, nbuf);
    codec_xdr::pack_u64(0x0102030405060708, nbuf);
    var u32v: u32 = 0;
    var u64v: u64 = 0;
    let r1 = codec_xdr::unpack_u32(nbuf[..], 0, u32v);
    let r2 = codec_xdr::unpack_u64(nbuf[..], 4, u64v);
    law(idx, true, r1 == 0 && r2 == 0, u32v == 0x12345678 && u64v == 0x0102030405060708);
}
