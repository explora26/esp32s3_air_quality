// 電源開關撥桿套：平放列印（PETG），0.1–0.12 mm 層高
include <../vindstyrka_case.scad>
translate([-btn_wall_in, 0, 0]) linear_extrude(sl_stem) switch_slider_2d();
