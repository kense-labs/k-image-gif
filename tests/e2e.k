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
    print("E2E OK");
}
