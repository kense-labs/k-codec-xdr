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
                let pad_n = if dlen % 4 == 0 { 0 } else { 4 - (dlen % 4) };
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
}
