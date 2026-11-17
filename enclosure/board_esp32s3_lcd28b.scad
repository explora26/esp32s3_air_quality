// =====================================================================
//  board_esp32s3_lcd28b.scad — Waveshare ESP32-S3-Touch-LCD-2.8B 示意模型
//
//  用途：外殼干涉檢查與組裝預覽，不是精確 CAD。
//  元件位置皆為 [MEASURE] 佔位值，請依實物修改下方 board_parts 表。
//
//  原點：模組左下角、觸控玻璃正面。X 右、Y 往後（PCB 背面方向）、Z 上。
//  尺寸參數（board_w / board_h / lcd_t / pcb_t / comp_h / view_* / usb_*）
//  來自 params.scad。
// =====================================================================

include <params.scad>

// 背面元件：[名稱, x, z, 寬(X), 高(Z), 厚(Y, 從 PCB 背面起算), 顏色]
// x/z 為元件左下角（PCB 座標）。全部為 [MEASURE] 佔位。
board_parts = [
    ["ESP32-S3R8",      board_w/2 - 3.5, 30,   7,   7,   0.9, "Black"],
    ["Flash 16MB",      board_w/2 + 6,   31,   6,   5,   1.2, "Black"],
    ["Antenna",         board_w/2 - 8,   board_h - 9, 16, 6, 0.5, "Goldenrod"],
    ["TF slot",         board_w/2 - 7,   42,  14,  15,   1.8, "Silver"],
    ["LDO / PMU",       8,               26,   4,   4,   1.0, "Black"],
    ["I2C SH1.0 4P",    5,               46,   6,   4.3, 4.3, "Ivory"],
    ["UART SH1.0 4P",   board_w - 11,    46,   6,   4.3, 4.3, "Ivory"],
    ["BAT MX1.25 2P",   5,               56,   6.5, 4.5, 4.0, "Ivory"],
    ["Speaker 2P",      board_w - 11.5,  56,   6.5, 4.5, 4.0, "Ivory"],
    ["BOOT key",        board_w/2 - 13,  1.0,  4,   3,   2.0, "DimGray"],
    ["RESET key",       board_w/2 + 9,   1.0,  4,   3,   2.0, "DimGray"],
];

module esp32s3_lcd28b() {
    // LCD + 觸控玻璃
    color("Black") cube([board_w, lcd_t, board_h]);
    // 可視區
    color("DeepSkyBlue")
        translate([board_w/2 + view_off_x - view_w/2, -0.05, board_h/2 + view_off_z - view_h/2])
            cube([view_w, 0.1, view_h]);
    // PCB
    color("DarkGreen") translate([0, lcd_t, 0]) cube([board_w, pcb_t, board_h]);
    // 背面元件
    for (p = board_parts)
        color(p[6]) translate([p[1], lcd_t + pcb_t, p[2]]) cube([p[3], p[5], p[4]]);
    // USB-C 母座（下緣，略凸出 PCB 邊 0.4 mm）
    color("Silver")
        translate([board_w/2 + usb_off_x - usb_rec_w/2, lcd_t + pcb_t, -0.4])
            cube([usb_rec_w, usb_rec_h, usb_rec_l]);
    // 壓柱位置標記
    for (p = pcb_posts)
        color("Red") translate([p[0], lcd_t + pcb_t + comp_h - 0.1, p[1]])
            rotate([-90, 0, 0]) cylinder(d = post_d, h = 0.2);
}

// 單獨開啟此檔時顯示模型
esp32s3_lcd28b();
