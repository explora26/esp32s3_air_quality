// 電源開關撥桿套測試組 2：更長的齒（實測第 1 組 5 號 +0.75 仍有間隙）
// 平放列印（PETG），0.1–0.12 mm 層高；上齒表面刻編號 6–8
//   6 : +0.85   7 : +0.95   8 : +1.05（齒往開關方向的長度變化，相對 switch_slider.stl）
// 註：依圖面尺寸這三支齒尖會碰到開關本體，若實際裝不進去即代表過長
include <../vindstyrka_case.scad>
adjs = [0.85, 0.95, 1.05];
for (i = [0 : len(adjs) - 1])
    translate([0, i * 10, 0]) difference() {
        translate([-btn_wall_in, 0, 0]) linear_extrude(sl_stem) switch_slider_2d(adjs[i]);
        translate([-sl_plate_t - 1.2, sw_knob_w/2 + 0.15 + (sl_half_len - sw_knob_w/2 - 0.15)/2, sl_stem - 0.3])
            linear_extrude(1) text(str(i + 6), size = 1.5, halign = "center", valign = "center",
                                   font = "Liberation Sans:style=Bold");
    }
