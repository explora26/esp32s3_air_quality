// 電源開關撥桿套測試組：一次印 5 種齒長（往開關那端），挑撥起來最順、不晃的那支
// 平放列印（PETG），0.1–0.12 mm 層高；上齒表面刻編號 1–5
//   編號 : 齒往開關方向的長度變化（相對 switch_slider.stl）
//   1 : −0.40（較短）  2 : 0（= switch_slider.stl）  3 : +0.25  4 : +0.50  5 : +0.75（齒尖距開關本體側面 0.15，最長）
// 挑好後告訴我編號，改 params.scad 的 sl_pcb_gap（= 0.2 − 位移）
include <../vindstyrka_case.scad>
adjs = [-0.40, 0, 0.25, 0.50, 0.75];
for (i = [0 : len(adjs) - 1])
    translate([0, i * 10, 0]) difference() {
        translate([-btn_wall_in, 0, 0]) linear_extrude(sl_stem) switch_slider_2d(adjs[i]);
        // 編號刻在上齒頂面靠擋片那側，深 0.3
        translate([-sl_plate_t - 1.2, sw_knob_w/2 + 0.15 + (sl_half_len - sw_knob_w/2 - 0.15)/2, sl_stem - 0.3])
            linear_extrude(1) text(str(i + 1), size = 1.5, halign = "center", valign = "center",
                                   font = "Liberation Sans:style=Bold");
    }
