import std;
import image_gif from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for fc in 0..4 {
        for gct in 0..2 {
            for tr in 0..2 {
                for bad_w in 0..2 {
                    let w: i64 = if bad_w == 1 { 0 } else { 16 };
                    let h: i64 = 16;
                    let buf = image_gif::build_gif_fixture(w, h, fc, 7, gct == 1, tr == 1);
                    let res = image_gif::decode_frames(buf[..]);
                    let exp = (bad_w == 0) && (fc > 0) && (tr == 1);
                    let post = if exp {
                        res.rc == 0 && res.frame_count == fc && res.total_delay_cs == fc * 7
                    } else {
                        res.rc > 0 && res.frame_count == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
