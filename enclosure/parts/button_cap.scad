// RESET / BOOT 鍵帽：三組不同按桿長度，每組 2 顆（凸緣外緣 1 / 2 / 3 個小缺口 = 按桿加長 0 / 0.5 / 1.0 mm）
// 試裝後選按得最順（不按時不會壓住按鍵、按下有段落感）的那組，並把該值填入 params.scad 的 btn_pretravel（負值 = 加長）
// 列印：削平面朝下橫躺（PETG），0.1–0.12 mm 層高
include <../vindstyrka_case.scad>
for (k = [0 : len(btn_nub_extra) - 1], i = [0, 1])
    translate([k*9, i*8, 0])
        rotate([90, 0, 0]) translate([-(btn_face_x - btn_nub_extra[k]), btn_flange_d/2 - 0.3, 0])
            button_cap(btn_nub_extra[k], k + 1);
