// RESET / BOOT 鍵帽 ×2：削平面朝下橫躺列印（PETG 或 TPU 95A），0.1–0.12 mm 層高
include <../vindstyrka_case.scad>
for (i = [0, 1])
    translate([0, i*8, 0])
        rotate([90, 0, 0]) translate([-btn_face_x, btn_flange_d/2 - 0.3, 0]) button_cap();
