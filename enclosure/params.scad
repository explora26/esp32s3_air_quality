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
// =====================================================================

$fn = 48;

// ---------- 列印 / 通用 ----------
tol         = 0.30;   // 配合公差（單邊）
wall        = 2.0;    // 外殼壁厚
front_t     = 2.0;    // 正面板厚度（螢幕窗所在）
corner_r    = 7.0;    // 正面看的外圓角半徑
edge_r      = 1.0;    // （保留）邊緣倒角
screw_d     = 2.2;    // M2.5 自攻螺絲導孔
screw_clear = 2.9;    // M2.5 螺絲通孔
screw_head  = 5.0;    // 螺絲頭直徑（沉頭座）
boss_d      = 6.5;    // 螺絲柱外徑
boss_depth  = 10;     // 螺絲柱從背面往內延伸的深度

// ---------- Waveshare ESP32-S3-Touch-LCD-2.8B ----------
// 直立（portrait）擺放，USB-C 位於板子邊緣。
board_w      = 50.0;  // [MEASURE] 模組外寬（含 LCD 玻璃 / PCB 取大者）
board_h      = 72.0;  // [MEASURE] 模組外高
board_stack  = 12.0;  // [MEASURE] 玻璃正面 → PCB 背面最高零件 的總厚度
pcb_t        = 1.6;

// 可視區（螢幕窗）— 相對模組中心
view_w       = 44.0;  // [MEASURE] 可視區寬
view_h       = 58.0;  // [MEASURE] 可視區高
view_off_x   = 0.0;   // [MEASURE] 可視區中心相對模組中心的偏移
view_off_z   = 0.0;   // [MEASURE]（+ 往上）
window_chamfer = 1.2; // 螢幕窗外側斜角

// USB-C 開孔
// usb_side: "left" | "right" | "top"
//   若板子 USB-C 在下緣，請把板子上下顛倒裝（usb_side="top"），
//   並在韌體把畫面旋轉 180°。
usb_side     = "right";
usb_pos      = 0.0;   // [MEASURE] 沿該邊、相對模組中心的偏移
usb_depth    = 8.0;   // [MEASURE] USB-C 中心距玻璃正面的深度
usb_w        = 10.0;  // 開孔寬（USB-C 插頭外殼約 8.4 x 2.6，留餘量）
usb_h        = 4.5;

// ---------- Sensirion SEN63C ----------
// 外形依 SEN6x datasheet：55.5 x 25.6 x 21.0
// 擺放：長邊沿 X，25.6 沿 Y（深），21.0 沿 Z（高）
sen_l        = 55.5;  // [MEASURE]
sen_d        = 25.6;  // [MEASURE]
sen_h        = 21.0;  // [MEASURE]
// 進/出氣口位於感測器的 -X 端面（貼左側壁）。
// 進氣口與出氣口的分界（沿 Y，從感測器正面量起）[MEASURE]
sen_port_split = 12.8;
sen_wall_gap   = 1.0;  // 感測器端面與左壁的間隙（貼泡棉/矽膠墊）
sen_cable_clear = 10;  // 感測器後側 (+X) 預留給 JST-GH 線材的空間

// ---------- 外殼佈局 ----------
inner_w   = max(board_w, sen_l + sen_wall_gap + sen_cable_clear) + 2*tol + 2;
cable_gap = 8.0;   // 板子背面到背蓋之間的走線空間
inner_d   = max(board_stack + cable_gap, sen_d + 2*tol + 2);

partition_t = 2.0;                       // 感測器艙 / 電子艙隔板
sens_comp_h = sen_h + 2*tol + 3;         // 感測器艙內高
elec_comp_h = board_h + 2*tol + 6;       // 電子艙內高

outer_w = inner_w + 2*wall;
outer_d = front_t + inner_d;             // 背蓋另外加上
outer_h = wall + sens_comp_h + partition_t + elec_comp_h + wall;

back_t  = 2.0;                           // 背蓋厚

// 各區 Z 位置
z_sens0 = wall;                          // 感測器艙底
z_part  = wall + sens_comp_h;            // 隔板底面
z_elec0 = z_part + partition_t;          // 電子艙底
z_board_c = z_elec0 + elec_comp_h/2;     // 模組中心高度

// ---------- 通風 ----------
slot_w      = 1.8;   // 通風槽寬
slot_pitch  = 3.6;
divider_fin = 3.0;   // 左壁外側分隔鰭片，降低出氣回流到進氣
top_vents   = true;  // 頂部散熱槽（電子艙）
back_vents  = true;  // 背蓋散熱槽（電子艙）

// ---------- 底座 ----------
base_tilt   = 10;    // 往後傾角（度），0 = 直立
base_h      = 8;     // 底座最低處高度
base_margin = 4;     // 底座比外殼大出的邊
base_pocket = 5;     // 外殼插入底座的深度
