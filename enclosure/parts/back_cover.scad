// 列印方向：外側面朝下，壓柱朝上
include <../vindstyrka_case.scad>
translate([0, 0, outer_d + back_t]) rotate([-90, 0, 0]) back_cover();
