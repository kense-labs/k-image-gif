namespace image_gif_core;

import std;

inline fn u16_le(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; return b0 | (b1 << 8);
}

inline fn push_u16_le(out: u8[>..]&, v: i64) {
    out.push((v & 255) as u8);
    out.push(((v >> 8) & 255) as u8);
}

inline fn gct_bytes(packed: i64) -> i64 {
    if packed < 128 {
        return 0;
    }
    let bits = (packed & 7) + 1;
    return (1 << bits) * 3;
}

inline fn build_gif(width: i64, height: i64, frame_count: i64, delay_cs: i64, has_gct: bool, include_trailer: bool) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("GIF89a");
    push_u16_le(out, width);
    push_u16_le(out, height);
    let packed: i64 = if has_gct { 128 + 1 } else { 0 };
    out.push(packed as u8);
    out.push(0);
    out.push(0);
    if has_gct {
        for _ in 0..12 {
            out.push(0);
        }
    }
    for _ in 0..frame_count {
        out.push(33);
        out.push(249);
        out.push(4);
        out.push(0);
        push_u16_le(out, delay_cs);
        out.push(0);
        out.push(0);
        out.push(44);
        push_u16_le(out, 0);
        push_u16_le(out, 0);
        push_u16_le(out, width);
        push_u16_le(out, height);
        out.push(0);
        out.push(2);
        out.push(0);
    }
    if include_trailer {
        out.push(59);
    }
    return out;
}
