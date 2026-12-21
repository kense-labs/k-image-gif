namespace image_gif;

import std;
import .internal.image_gif_core;

struct GifSummary {
    ok:             bool = false,
    rc:             i64  = 0,
    width:          i64  = 0,
    height:         i64  = 0,
    frame_count:    i64  = 0,
    total_delay_cs: i64  = 0,
    gct_size:       i64  = 0,
}

inline fn gif_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_gif_signature"; }
    if rc == 2 { return "invalid_screen_dimensions"; }
    if rc == 3 { return "truncated_gif_stream"; }
    if rc == 4 { return "empty_or_unterminated_gif"; }
    return "unknown_error";
}

inline fn build_gif_fixture(width: i64, height: i64, frame_count: i64, delay_cs: i64, has_gct: bool, include_trailer: bool) -> u8[>..] {
    return image_gif_core::build_gif(width, height, frame_count, delay_cs, has_gct, include_trailer);
}

inline fn decode_frames(data: const u8[:]) -> GifSummary {
    if data.len < 13 || data[0] != 71 || data[1] != 73 || data[2] != 70 || data[3] != 56 || (data[4] != 55 && data[4] != 57) || data[5] != 97 {
        return GifSummary { ok: false, rc: 1, .. };
    }
    let w = image_gif_core::u16_le(data, 6);
    let h = image_gif_core::u16_le(data, 8);
    if w <= 0 || h <= 0 || w > 8192 || h > 8192 {
        return GifSummary { ok: false, rc: 2, .. };
    }
    let gct = image_gif_core::gct_bytes(data[10] as i64);
    var pos: i64 = 13 + gct;
    if pos > data.len {
        return GifSummary { ok: false, rc: 3, .. };
    }
    var frames:      i64 = 0;
    var total_delay: i64 = 0;
    var saw_trailer = false;

    while pos >= 0 && pos < data.len {
        let tag = data[pos] as i64;
        pos += 1;
        if tag == 59 {
            saw_trailer = true;
            break;
        } else if tag == 33 {
            if pos >= data.len { return GifSummary { ok: false, rc: 3, .. }; }
            let label = data[pos] as i64;
            pos += 1;
            if label == 249 {
                if pos + 6 > data.len || data[pos] != 4 { return GifSummary { ok: false, rc: 3, .. }; }
                total_delay += image_gif_core::u16_le(data, pos + 2);
                pos += 6;
            } else {
                while pos >= 0 && pos < data.len {
                    let sub = data[pos] as i64;
                    pos += 1;
                    if sub == 0 { break; }
                    pos += sub;
                }
            }
        } else if tag == 44 {
            if pos + 10 > data.len { return GifSummary { ok: false, rc: 3, .. }; }
            let lct = image_gif_core::gct_bytes(data[pos + 8] as i64);
            pos += 9 + lct;
            if pos >= data.len { return GifSummary { ok: false, rc: 3, .. }; }
            pos += 1;
            while pos >= 0 && pos < data.len {
                let sub = data[pos] as i64;
                pos += 1;
                if sub == 0 { break; }
                pos += sub;
            }
            frames += 1;
        } else {
            return GifSummary { ok: false, rc: 3, .. };
        }
    }
    if frames == 0 || !saw_trailer {
        return GifSummary { ok: false, rc: 4, .. };
    }
    return GifSummary {
        ok:             true,
        rc:             0,
        width:          w,
        height:         h,
        frame_count:    frames,
        total_delay_cs: total_delay,
        gct_size:       gct,
    };
}
