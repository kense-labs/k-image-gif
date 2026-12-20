import std;
import image_gif from "..";

fn main() {
    let raw = image_gif::build_gif_fixture(16, 16, 3, 10, true, true);
    let r = image_gif::decode_frames(raw[..]);
    assert(r.ok && r.rc == 0 && r.frame_count == 3 && r.total_delay_cs == 30 && r.gct_size == 12);

    let empty = image_gif::build_gif_fixture(16, 16, 0, 10, false, true);
    let e = image_gif::decode_frames(empty[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_gif::gif_diagnostic(e.rc) == "empty_or_unterminated_gif");

    let one = image_gif::build_gif_fixture(8, 8, 1, 5, false, true);
    let r2 = image_gif::decode_frames(one[..]);
    assert(r2.ok && r2.frame_count == 1 && r2.total_delay_cs == 5 && r2.gct_size == 0);
    assert(image_gif::gif_diagnostic(0) == "ok");
    assert(image_gif::gif_diagnostic(1) == "invalid_gif_signature");
    assert(image_gif::gif_diagnostic(2) == "invalid_screen_dimensions");
    assert(image_gif::gif_diagnostic(3) == "truncated_gif_stream");
    assert(image_gif::gif_diagnostic(4) == "empty_or_unterminated_gif");
    assert(image_gif::gif_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_gif::decode_frames("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_z = image_gif::build_gif_fixture(0, 16, 1, 10, false, true);
    let cov_e2 = image_gif::decode_frames(cov_z[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    let cov_gct = image_gif::build_gif_fixture(16, 16, 1, 10, true, true);
    let cov_e3a = image_gif::decode_frames(cov_gct[0..14]);
    assert(!cov_e3a.ok && cov_e3a.rc == 3);
    var cov_ext: u8[>..] = [];
    cov_ext.append("GIF89a");
    cov_ext.push(8); cov_ext.push(0); cov_ext.push(8); cov_ext.push(0);
    cov_ext.push(0); cov_ext.push(0); cov_ext.push(0);
    cov_ext.push(33); cov_ext.push(254); cov_ext.push(1); cov_ext.push(65); cov_ext.push(0);
    cov_ext.push(44); for _ in 0..9 { cov_ext.push(0); }
    cov_ext.push(2); cov_ext.push(1); cov_ext.push(0); cov_ext.push(0);
    cov_ext.push(59);
    let cov_re = image_gif::decode_frames(cov_ext[..]);
    assert(cov_re.ok && cov_re.frame_count == 1);
    var cov_unk: u8[>..] = [];
    cov_unk.append("GIF89a");
    cov_unk.push(8); cov_unk.push(0); cov_unk.push(8); cov_unk.push(0);
    cov_unk.push(0); cov_unk.push(0); cov_unk.push(0); cov_unk.push(99);
    let cov_e3b = image_gif::decode_frames(cov_unk[..]);
    assert(!cov_e3b.ok && cov_e3b.rc == 3);
    print("E2E OK");
}
