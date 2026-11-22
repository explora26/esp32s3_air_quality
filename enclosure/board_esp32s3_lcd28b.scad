// =====================================================================
//  board_esp32s3_lcd28b.scad — Waveshare ESP32-S3-Touch-LCD-2.8B 模型
//
//  依官方尺寸圖 ESP32-S3-Touch-LCD-2.8B-20241031 與實測：
//    外形、可視區、M2 銅柱、側按鍵 / 開關 / USB-C / SH1.0 連接器 / 排母 / 主要 IC 位置
//    皆以 600 dpi 圖面逐像素量測（比例以銅柱中心距 59.70 mm 校正），厚度類尺寸以實測為準。
//
//  原點：模組（觸控玻璃）左下角、玻璃正面。X 右、Y 往後、Z 上（皆為正面視角）。
//  注意：官方背面圖是左右鏡像，背面圖左側的 RESET/BOOT/電源開關 = 正面看的右側。
// =====================================================================

include <params.scad>

// 背面元件（PCB 座標，正面視角，左下角為原點）：[名稱, x, z, 寬X, 高Z, 厚Y, 顏色]
board_parts = [
    ["ESP32-S3R8",          18.8, 45.6,  7.0,  7.0, 0.9, "DimGray"],
    ["Flash (SOIC-8)",      15.2, 39.4,  3.9,  4.9, 1.5, "DimGray"],
    ["IO expander (TSSOP)", 26.3, 38.3,  3.9,  5.1, 1.2, "DimGray"],
    ["IMU QMI8658 (LGA)",   20.5, 34.8,  2.6,  3.3, 0.9, "DimGray"],
    ["IC",                  37.0, 42.7,  2.9,  2.7, 0.9, "DimGray"],
    ["PMU / LDO",           17.9, 12.3,  2.5,  2.5, 0.9, "DimGray"],
    ["IC",                  17.4,  8.5,  3.0,  3.2, 0.9, "DimGray"],
    ["2x12 female hdr J7",  header_pcb[0], header_pcb[1], header_pcb[2], header_pcb[3], comp_h, "Black"],
    ["chip antenna",        24.2, 63.4,  7.5,  2.0, 1.0, "Firebrick"],
    ["IPEX (u.FL)",         10.5, 62.4,  2.9,  2.9, 1.25, "Gold"],
    ["LCD FPC conn (45P)",  16.5, 27.1, 14.5,  4.1, 2.0, "Ivory"],
    ["touch FPC conn (8P)", 34.2, 26.2,  9.6,  4.4, 2.0, "Ivory"],
    ["LCD FPC ribbon",      17.0, 16.3, 13.5, 10.8, 0.2, "Goldenrod"],
    ["touch FPC ribbon",    37.6, 16.3,  4.5,  9.9, 0.2, "Black"],
    ["buzzer",              40.6, 33.4,  5.3,  5.4, 3.0, "Black"],
    ["RTC MX1.25 2P",        2.2, 21.2,  5.3,  4.4, 4.0, "Ivory"],
    ["BAT MX1.25 2P",        2.2,  9.8,  5.3,  7.8, 4.0, "Ivory"],
    ["I2C SH1.0 4P",        33.3,  0.0,  6.4,  4.0, 3.0, "Ivory"],
    ["UART SH1.0 4P",        8.1,  0.0,  6.3,  4.0, 3.0, "Ivory"],
    // 側按鍵本體（貼 PCB 內縮邊緣，按壓頭另外畫）
    ["RESET body",          pcb_w - pcb_edge_notch - 2.4, btn_reset_z - 2.35, 2.4, 4.7, 3.5, "Silver"],
    ["BOOT body",           pcb_w - pcb_edge_notch - 2.4, btn_boot_z  - 2.35, 2.4, 4.7, 3.5, "Silver"],
    ["PWR switch body",     pcb_w - pcb_edge_notch - sw_body_inset - 3.0, sw_body_z[0], 3.0, sw_body_z[1] - sw_body_z[0], 3.0, "Silver"],
];

module esp32s3_lcd28b(show_holes = true) {
    // 觸控玻璃（含黑色印刷邊框）
    color("Black") translate([0, glass_t, 0]) rotate([90, 0, 0]) linear_extrude(glass_t)
        translate([glass_r, glass_r]) offset(r = glass_r) square([board_w - 2*glass_r, board_h - 2*glass_r]);
    // LCD 面板（玻璃後方，比玻璃小一圈，承台黏在玻璃黑邊上）；背面與 PCB 之間有 lcd_back_gap 空隙（SD 卡槽在此）
    color("DimGray") translate([(board_w - panel_w)/2, glass_t, (board_h - panel_h)/2])
        cube([panel_w, lcd_t - glass_t - lcd_back_gap, panel_h]);
    color("DeepSkyBlue")
        translate([board_w/2 + view_off_x - view_w/2, -0.05, board_h/2 + view_off_z - view_h/2])
            cube([view_w, 0.1, view_h]);
    translate([pcb_off_x, 0, pcb_off_z]) {
        // PCB（含 M2 安裝孔）
        color("SteelBlue") render() difference() {
            translate([0, lcd_t, 0]) cube([pcb_w, pcb_t, pcb_h]);
            // 右緣內縮段
            translate([pcb_w - pcb_edge_notch, lcd_t - 1, pcb_edge_notch_z[0]])
                cube([pcb_edge_notch + 1, pcb_t + 2, pcb_edge_notch_z[1] - pcb_edge_notch_z[0]]);
            if (show_holes) for (h = mount_holes)
                translate([h[0], lcd_t - 1, h[1]]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = pcb_t + 2);
            // FPC 穿線槽（LCD / 觸控排線從正面穿到背面）
            translate([0, lcd_t - 1, 0]) hull() for (x = [10.4 + 1.55, 44.0 - 1.55])
                translate([x, 0, 17.85]) rotate([-90, 0, 0]) cylinder(d = 3.1, h = pcb_t + 2);
        }
        for (p = board_parts)
            color(p[6]) translate([p[1], lcd_t + pcb_t - 0.01, p[2]]) cube([p[3], p[5] + 0.01, p[4]]);
        // 側按鍵按壓頭（從本體伸出內縮邊緣外 btn_face_out）
        for (z = [btn_reset_z, btn_boot_z])
            color("DimGray") translate([pcb_w - pcb_edge_notch - 0.01, lcd_t + pcb_t + side_y - 0.75, z - 0.9])
                cube([btn_face_out + 0.01, 1.5, 1.8]);
        // microSD 卡槽（PCB 正面，開口朝右）
        color("Gainsboro") translate([pcb_w - pcb_edge_notch - sd_slot_l, lcd_t - sd_slot_t, sd_z - sd_slot_w/2])
            cube([sd_slot_l, sd_slot_t, sd_slot_w]);
        // 電源開關撥桿（OFF 位置）
        color("DimGray") translate([pcb_w - pcb_edge_notch - sw_body_inset, lcd_t + pcb_t + side_y - 0.75, sw_knob_z - sw_knob_w/2])
            cube([sw_knob_out + sw_body_inset, 1.5, sw_knob_w]);
        // M2 銅柱（圓柱）
        for (h = mount_holes)
            color("Goldenrod") translate([h[0], lcd_t + pcb_t, h[1]]) rotate([-90, 0, 0])
                cylinder(d = standoff_d, h = standoff_h);
        // USB-C 母座（下緣）
        color("Silver") translate([usb_pcb_x - usb_rec_w/2, lcd_t + pcb_t, -usb_rec_out])
            cube([usb_rec_w, usb_rec_h, usb_rec_l]);
    }
}

esp32s3_lcd28b();
