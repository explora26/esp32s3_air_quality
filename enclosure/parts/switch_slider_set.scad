// 電源開關撥桿套測試組：一次印 5 種叉口槽深，挑撥起來最順、不晃的那支
// 平放列印（PETG），0.1–0.12 mm 層高；上齒表面刻編號 1–5
//   編號 : 槽底相對預設的位移（+ 槽較深、撥桿套可往內多退；− 槽較淺、頂撥桿末端較緊）
//   1 : −0.30   2 : −0.15   3 : 0（= switch_slider.stl）   4 : +0.15   5 : +0.30
// 挑好後把 params.scad 的 sw_knob_out 加上對應位移（例：選 4 → 2.05 + 0.15 = 2.20）
include <../vindstyrka_case.scad>
adjs = [-0.30, -0.15, 0, 0.15, 0.30];
for (i = [0 : len(adjs) - 1])
    translate([0, i * 10, 0]) difference() {
        translate([-btn_wall_in, 0, 0]) linear_extrude(sl_stem) switch_slider_2d(adjs[i]);
        // 編號刻在上齒（叉口粗塊）頂面，深 0.3
        translate([pcb_side_edge_x + sl_pcb_gap - btn_wall_in + 1.5 - sl_plate_t/2,
                   sw_knob_w/2 + 0.15 + (sl_half_len - sw_knob_w/2 - 0.15)/2, sl_stem - 0.3])
            linear_extrude(1) text(str(i + 1), size = 1.5, halign = "center", valign = "center",
                                   font = "Liberation Sans:style=Bold");
    }
