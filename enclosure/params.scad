// =====================================================================
//  params.scad — 所有可調尺寸集中於此（單位：mm）
//
//  標記 [MEASURE] 的數值是依公開規格估計的預設值，
//  列印前請用游標卡尺實測你手上的板子 / 感測器後修改。
//
//  座標系（組裝狀態）：
//    X = 寬（由左到右，正面看）
//    Y = 深（正面 y=0，往背面增加）
//    Z = 高（底部 z=0）
//
//  佈局（由前到後）：
//    正面板 → 螢幕 / 主板 → 隔熱夾層（雙層牆 + 空氣層）→ SEN63C → 背蓋
// =====================================================================

$fn = 48;

// ---------- 列印 / 通用 ----------
tol         = 0.30;   // 配合公差（單邊）
wall        = 1.8;    // 側壁厚
front_t     = 1.6;    // 正面板厚度（螢幕窗所在）
corner_r    = 3.0;    // 正面看的外圓角半徑（內圓角 = corner_r - wall）
screw_d     = 2.2;    // M2.5 自攻螺絲導孔
screw_clear = 2.9;    // M2.5 螺絲通孔
screw_head  = 5.0;    // 沉頭直徑
boss_d      = 5.5;    // 背蓋螺絲柱外徑
boss_depth  = 7;      // 螺絲柱從背面往內延伸的深度

// ---------- Waveshare ESP32-S3-Touch-LCD-2.8B ----------
// 直立（portrait），USB-C 在下緣。詳細元件見 board_esp32s3_lcd28b.scad
board_w   = 50.0;   // [MEASURE] 模組外寬（LCD / PCB 取大者）
board_h   = 72.0;   // [MEASURE] 模組外高
lcd_t     = 4.2;    // [MEASURE] 觸控玻璃正面 → PCB 正面
pcb_t     = 1.6;
comp_h    = 6.0;    // [MEASURE] PCB 背面最高元件高度（USB-C 約 3.3，排針/連接器可能更高）
board_stack = lcd_t + pcb_t + comp_h;

// 可視區（螢幕窗）— 相對模組中心
view_w     = 43.5;  // [MEASURE]
view_h     = 58.0;  // [MEASURE]
view_off_x = 0.0;   // [MEASURE]
view_off_z = 0.0;   // [MEASURE]（+ 往上）
window_chamfer = 1.0;

// USB-C（板子下緣，焊在 PCB 背面）
usb_off_x  = 0.0;   // [MEASURE] 相對模組中心
usb_rec_w  = 8.94;  // 母座外形
usb_rec_h  = 3.26;
usb_rec_l  = 7.35;
usb_hole_w = 9.6;   // 殼體開孔（公頭金屬殼 8.4 x 2.6）
usb_hole_h = 3.8;
usb_relief_w = 12.6; // 外側沉孔，讓公頭塑膠外殼能稍微伸入
usb_relief_h = 7.0;
usb_relief_d = 1.0;

// 背蓋 → 夾層 → PCB 的壓柱位置（PCB 座標：左下角為原點）
// 請選 PCB 背面沒有元件的位置。若板子有安裝孔，可填孔座標並開 use_pins。
pcb_posts  = [[3, 16], [board_w - 3, 16], [3, board_h - 16], [board_w - 3, board_h - 16]]; // [MEASURE]
post_d     = 4.0;
use_pins   = false;  // 壓柱前端加定位銷插入安裝孔
pin_d      = 1.8;

// ---------- 隔熱夾層 ----------
div_gap   = 1.0;    // PCB 最高元件與夾層之間的空隙（也是電子艙的散熱風道）
div_skin  = 1.0;    // 夾層前後兩片牆厚
div_air   = 1.6;    // 夾層中間的封閉空氣層
div_t     = 2*div_skin + div_air;
div_rib_pitch = 8;  // 空氣層內支撐柱間距（讓列印時可以搭橋）
cable_hole = [14, 6];    // 夾層上方穿線孔 [寬, 高]
cable_hole_z = 66;        // [MEASURE] 穿線孔中心高度（殼體座標）
cable_hole_x_off = 0;     // 相對中心

// ---------- Sensirion SEN63C ----------
// 外形依 SEN6x datasheet：55.5 x 25.6 x 21.0
// 擺放：長邊 55.5 沿 Z（直立），25.6 沿 X，21.0 沿 Y（深）
// 進/出氣口位於長邊的一個端面，朝下 → 殼體底部開進出氣槽。
sen_l      = 55.5;  // [MEASURE]
sen_w      = 25.6;  // [MEASURE]
sen_t      = 21.0;  // [MEASURE]
sen_off_x  = 0.0;   // 感測器中心相對殼體中心
sen_port_split = 12.8; // [MEASURE] 端面上進氣/出氣分界（沿 X，從感測器左緣量）
sen_wall_gap = 1.5;    // 感測器端面與底壁間隙（放 1.5 mm 泡棉墊，中間割開分隔進出氣）
sen_back_gap = 1.0;    // 感測器背面到背蓋內面
back_t     = 1.8;      // 背蓋厚

// ---------- 通風 ----------
slot_w      = 1.6;
slot_pitch  = 3.2;
port_fin    = 2.5;   // 底部外側分隔鰭片高度（降低出氣回流）
top_vents   = true;  // 電子艙頂部排氣
bottom_vents = true; // 電子艙底部進氣

// ---------- 底座 ----------
// USB-C 從底部出線：底座下方留空間，建議使用 90° 彎頭 USB-C 線，從後方出線。
base_tilt   = 8;     // 往後傾角（度）
base_clear  = 14;    // 殼體底部到底座底板的淨空（容納彎頭 USB-C + 進氣）
base_floor  = 2;
base_margin = 2.5;   // 底座比外殼大出的邊
base_pocket = 3;     // 外殼插入深度
