// =====================================================================
//  board_esp32s3_lcd28b.scad — Waveshare ESP32-S3-Touch-LCD-2.8B 模型
//
//  外形、可視區、安裝孔、側按鍵高度依官方尺寸圖；
//  背面元件位置由尺寸圖照片比例估計（[MEASURE]），用於干涉檢查與預覽。
//
//  原點：模組（觸控玻璃）左下角、玻璃正面。X 右、Y 往後、Z 上（皆為正面視角）。
//  注意：官方背面圖是左右鏡像，背面圖左側的 RESET/BOOT/電源開關 = 正面看的右側。
// =====================================================================

include <params.scad>

// 背面元件（PCB 座標，正面視角）：[名稱, x, z, 寬X, 高Z, 厚Y, 顏色]
board_parts = [
    ["ESP32-S3",        18.7, 46.0,  7.0,  7.0, 0.9, "DimGray"],
    ["2x12 female hdr J7", header_pcb[0], header_pcb[1], header_pcb[2], header_pcb[3], comp_h, "Black"],
    ["chip antenna",    32.5, 63.0,  7.0,  2.5, 1.0, "Firebrick"],
    ["LCD FPC conn",    12.7, 28.0, 19.0,  3.4, 2.0, "Ivory"],
    ["touch FPC conn",  37.0, 30.0,  5.0,  4.0, 1.5, "Ivory"],
    ["buzzer/mic",      41.2, 34.0,  5.0,  5.0, 3.0, "Black"],
    ["BAT MX1.25",       2.4, 10.7,  6.0,  5.2, 4.0, "Ivory"],
    ["RTC MX1.25",       2.4, 20.0,  5.0,  5.0, 4.0, "Ivory"],
    ["I2C SH1.0",       32.5,  0.0,  7.8,  4.3, 3.0, "Ivory"],
    ["UART SH1.0",       7.4,  0.0,  7.5,  4.3, 3.0, "Ivory"],
    ["RESET (side)",    pcb_w - pcb_edge_notch - 3.5 + btn_face_out, btn_reset_z - 1.75, 3.5, 3.5, 3.5, "Silver"],
    ["BOOT (side)",     pcb_w - pcb_edge_notch - 3.5 + btn_face_out, btn_boot_z  - 1.75, 3.5, 3.5, 3.5, "Silver"],
    ["PWR switch",      pcb_w - pcb_edge_notch - sw_body_inset - 3.5, sw_body_z[0], 3.5, sw_body_z[1] - sw_body_z[0], 3.0, "Silver"],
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
        }
        for (p = board_parts)
            color(p[6]) translate([p[1], lcd_t + pcb_t, p[2]]) cube([p[3], p[5], p[4]]);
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
        color("Silver") translate([usb_pcb_x - usb_rec_w/2, lcd_t + pcb_t, -0.4])
            cube([usb_rec_w, usb_rec_h, usb_rec_l]);
    }
}

esp32s3_lcd28b();
