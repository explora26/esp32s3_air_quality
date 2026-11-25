// =====================================================================
//  custom_test.scad — 自行調整的測試模型（OpenSCAD Customizer）
//
//  用法：
//    1. 用 OpenSCAD（2021.01 以上）打開這個檔案
//    2. 選單「視窗 / Window」→ 勾選「Customizer」，右側會出現下列參數的輸入框 / 滑桿
//    3. 選要印的測試件、調參數 → F6 算圖 → F7（或「檔案 → 匯出 → STL」）存檔
//    4. 調好的一組值可以在 Customizer 上方按「+」存成預設組，下次直接切換
//  這裡的值只影響用這個檔案匯出的模型，不會改到 params.scad。
//  試出滿意的值後，把它告訴我（或自己改進 params.scad），正式零件才會跟著變。
// =====================================================================

include <vindstyrka_case.scad>

/* [測試件] */
// 要匯出的測試件
piece = "side"; // [side:側邊 / 底部開孔測試框, glass:玻璃框（承台）, slider:開關撥桿套, divider:隔熱夾層, body:完整外殼]
// 測試框從正面往後取多深（mm）：side 預設 14（含四角角板與 USB 凹槽），glass 用 4
fit_depth_custom = 14; // [3:0.5:41]

/* [玻璃與承台] */
// 玻璃開口單邊公差
glass_tol = 0.15; // [0:0.05:0.6]
// 玻璃四角圓角
glass_r = 2.5; // [1.5:0.25:4]
// 承台寬度（左右兩邊）
ledge_w_x = 2.0; // [0.5:0.1:3]
// 承台寬度（上下兩邊）
ledge_w = 0.8; // [0.4:0.1:2]

/* [microSD] */
// SD 開口中心高度（從 PCB 下緣起算）
sd_z = 28.5; // [24:0.25:34]
// 卡片插到底時端面超出 PCB 內縮邊緣
sd_card_out = 2.75; // [1.5:0.05:4]
// 外側凹槽底與卡片端面的間隙
sd_floor_gap = 0.3; // [0:0.05:1]
// 卡片插槽 [寬（高度方向，卡寬 11）, 高（前後方向，卡厚 0.8）]
sd_slot_hole = [13.0, 2.5]; // [0.8:0.1:16]
// 外側凹槽底寬（高度方向；往上有 BOOT 彈片限制）
sd_pocket_w = 15; // [11:0.5:20]
// 外側凹槽 [前緣, 後緣]（從外殼正面量；前緣越小越靠螢幕）
sd_pocket_y = [3.8, 11.0]; // [2:0.1:11.5]
// 凹槽再往螢幕方向延伸（較淺的一階）
sd_pocket_front = 1.5; // [0:0.1:2.5]
// 喇叭口在外表面 [往前, 往後] 加寬
sd_flare = [1.0, 1.0]; // [0:0.1:2]

/* [RESET / BOOT 彈片按鍵] */
// 凸點與按鍵之間的預留間隙（負值 = 預壓）
btn_pretravel = 0.1; // [-0.5:0.05:0.5]
// 彈片厚（越薄越軟）
btn_flex_t = 1.2; // [0.6:0.1:1.6]

/* [電源開關撥桿套] */
// 撥桿超出 PCB 內縮邊緣（決定叉口槽底位置）
sw_knob_out = 2.05; // [1.5:0.05:2.6]
// 齒尖相對 PCB 內縮邊緣（負值 = 伸進邊緣內，越負齒越長）
sl_pcb_gap = -0.65; // [-1.5:0.05:0.5]
// 撥桿外露桿凸出外殼
sl_protrude = 3.2; // [0.5:0.1:5]
// OFF 位置撥桿中心（從 PCB 下緣起算）
sw_knob_z = 9.6; // [8:0.05:12]
// 撥桿行程（OFF → ON）
sw_travel = 2.6; // [1.5:0.05:3.5]

/* [USB-C] */
// 底部凹槽深度（從底面量）
usb_pocket_floor = 3.0; // [1.5:0.1:3.4]

if (piece == "side" || piece == "glass")
    rotate([90, 0, 0])
        intersection() {
            body();
            translate([-1, -1, -1]) cube([outer_w + 2, (piece == "glass" ? min(fit_depth_custom, 4) : fit_depth_custom) + 1, outer_h + 2]);
        }
else if (piece == "slider")
    translate([-btn_wall_in, 0, 0]) linear_extrude(sl_stem) switch_slider_2d();
else if (piece == "divider")
    translate([0, 0, y_div1]) rotate([-90, 0, 0]) divider();
else if (piece == "body")
    rotate([90, 0, 0]) body();
