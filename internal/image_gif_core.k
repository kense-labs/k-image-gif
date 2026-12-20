namespace image_gif_core;

import std;

fn u16_le(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) + (b[off + 1] as i64) * 256;
}

fn push_u16_le(out: u8[>..]&, v: i64) {
    out.push((v % 256) as u8);
    out.push(((v / 256) % 256) as u8);
}

fn gct_bytes(packed: i64) -> i64 {
    if packed < 128 {
        return 0;
    }
    let bits = (packed % 8) + 1;
    var entries: i64 = 1;
    for _ in 0..bits {
        entries *= 2;
    }
    return entries * 3;
}

fn build_gif(width: i64, height: i64, frame_count: i64, delay_cs: i64, has_gct: bool, include_trailer: bool) -> u8[>..] {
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
