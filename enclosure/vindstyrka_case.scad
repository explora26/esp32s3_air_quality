// =====================================================================
//  vindstyrka_case.scad — 直立式空氣品質監測器外殼（緊貼螢幕邊框）
//  Waveshare ESP32-S3-Touch-LCD-2.8B + Sensirion SEN63C
//
//  由前到後：正面板 → 螢幕/主板 → 隔熱夾層 → SEN63C（開口面朝後）→ 背蓋
//
//  零件：
//    body()        主殼體（正面螢幕窗、USB-C 孔、側按鍵孔、散熱槽、背蓋螺絲柱）
//    divider()     隔熱夾層（雙層牆 + 封閉空氣層；鎖在外殼螺絲柱上，主板再鎖在夾層上）
//    back_cover()  背蓋（感測器座、進/出氣孔）
//    base()        傾斜底座（底部淨空給 USB-C 彎頭線與進氣）
//    assembly()    組裝預覽（含開發板與感測器模型）
//
//  本檔只定義 module，不產生幾何；請開 parts/*.scad 或 assembly.scad。
// =====================================================================

include <params.scad>
use <board_esp32s3_lcd28b.scad>

// ---------------------------------------------------------------------
//  衍生尺寸
// ---------------------------------------------------------------------
cav_r   = 0.6;                       // 內腔圓角（小於公差，主板方角才放得進去）
inner_w = board_w + 2*glass_tol;
inner_h = board_h + 2*glass_tol;
outer_w = inner_w + 2*wall;
outer_h = inner_h + 2*wall;

bx0 = wall + glass_tol;              // 主板左下角（殼體座標）
bz0 = wall + glass_tol;
by0 = 0;                             // 玻璃正面 = 外殼正面（齊平）
board_cx = bx0 + board_w/2;
board_cz = bz0 + board_h/2;

y_pcb1  = lcd_t + pcb_t;             // PCB 背面
y_comp1 = y_pcb1 + comp_h;           // 最高元件
y_div0  = y_comp1 + div_gap;         // 夾層前面
y_div1  = y_div0 + div_t;            // 夾層背面
y_sen0  = y_div1 + sen_rear_gap;     // 感測器連接器面（朝夾層，中間 1 mm 泡棉）
y_face  = y_sen0 + sen_t;            // 感測器進/出氣面（朝背蓋）
outer_d = y_face + sen_face_gap;     // 殼體深（不含背蓋）
total_d = outer_d + back_t;

sen_cx = outer_w/2 + sen_off_x;
sen_x0 = sen_cx - sen_w/2;
sen_z0 = wall + 1.5;                 // 感測器底部
sen_zc = sen_z0 + sen_l/2;
// STEP 座標 (x, z) → 殼體 (X, Z)：STEP x → +Z、z → -X、y → +Y
function sen_pt(x, z) = [sen_cx - z, sen_zc + x];
in_round_c  = sen_pt(sen_in_round[0],  sen_in_round[1]);
in_square_c = sen_pt(sen_in_square[0], sen_in_square[1]);
out_c       = sen_pt(sen_out_c[0],     sen_out_c[1]);
groove_z = [sen_pt(sen_groove_x[0], 0)[1], sen_pt(sen_groove_x[1], 0)[1]];

// PCB 座標 → 殼體座標
function pcb_pt(p) = [bx0 + pcb_off_x + p[0], bz0 + pcb_off_z + p[1]];

usb_x = bx0 + pcb_off_x + usb_pcb_x;
usb_y = y_pcb1 + usb_rec_h/2;

// 背蓋螺絲柱：左右側壁各兩個，只在最後 boss_depth 深度內
bc = wall + boss_d/2 - 0.2;
boss_z = [outer_h*0.28, outer_h*0.72];
screw_pts = [for (z = boss_z) each [[bc, z], [outer_w - bc, z]]];
notch = wall + boss_d + tol;         // 夾層讓開螺絲柱的缺口深度（從外緣量）


// 底座抬升量
base_lift = base_floor + total_d*sin(base_tilt) + base_clear*cos(base_tilt);

// ---------------------------------------------------------------------
//  Helpers
// ---------------------------------------------------------------------
module rrect2d(w, h, r) {
    rr = min(r, w/2 - 0.01, h/2 - 0.01);
    translate([rr, rr]) offset(r = rr) square([w - 2*rr, h - 2*rr]);
}

// XZ 平面圓角矩形，沿 +Y 從 y0 擠出 d
module xz_prism(w, h, r, d, y0 = 0) {
    translate([0, y0 + d, 0]) rotate([90, 0, 0]) linear_extrude(d) rrect2d(w, h, r);
}

// 沿 Y 的圓柱
module y_cyl(x, z, d, y0, l) {
    translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d = d, h = l);
}

// 一排沿 X 分布、沿 Y 延伸的槽（穿過底壁或頂壁）
module slot_row(x0, x1, y0, y1, z0, h) {
    n = max(1, floor((x1 - x0 - slot_w) / slot_pitch) + 1);
    span = (n - 1)*slot_pitch + slot_w;
    xs = (x0 + x1)/2 - span/2;
    for (i = [0 : n - 1])
        translate([xs + i*slot_pitch, y0, z0]) cube([slot_w, y1 - y0, h]);
}

// ---------------------------------------------------------------------
//  Body
// ---------------------------------------------------------------------
module cavity() {
    // 正面開口：玻璃外形 + 公差，玻璃角為圓角
    translate([wall, 0, wall]) xz_prism(inner_w, inner_h, glass_r + glass_tol, outer_d + 1, -1);
}

// 玻璃承台：玻璃背面 + 膠的位置，左右向內凸出 ledge_w_x、上下 ledge_w
y_ledge0 = glass_t + tape_t;
module glass_ledge() {
    difference() {
        translate([wall, 0, wall]) xz_prism(inner_w, inner_h, glass_r + glass_tol, ledge_t, y_ledge0);
        translate([wall + glass_tol + ledge_w_x, 0, wall + glass_tol + ledge_w])
            xz_prism(board_w - 2*ledge_w_x, board_h - 2*ledge_w, 0.5, ledge_t + 2, y_ledge0 - 1);
        // 電源開關撥桿讓位缺口：主板模組從正面放入時撥桿末端要通過承台（OFF ~ ON 範圍都讓開），
        // 只挖承台內緣一小段，在玻璃黑邊後面，正面看不到
        let (z0 = pcb_pt([0, sw_knob_z])[1] - sw_knob_w/2 - 0.3, z1 = pcb_pt([0, sw_knob_z])[1] + sw_travel + sw_knob_w/2 + 0.3)
            translate([outer_w/2, y_ledge0 - 1, z0]) cube([knob_tip_x + 0.2 - outer_w/2, ledge_t + 2, z1 - z0]);
    }
}

// 外形：正面外緣倒角
module outer_shell_solid() {
    c = front_chamfer;
    hull() {
        translate([c, 0, c]) xz_prism(outer_w - 2*c, outer_h - 2*c, corner_r - c, 0.01, 0);
        xz_prism(outer_w, outer_h, corner_r, outer_d - c, c);
    }
}

// USB-C 凹槽在殼內的薄壁盒（凹槽底 + 四周，完整封閉）
module usb_pocket_shell() {
    pw = usb_pocket[0]; pd = usb_pocket[1]; t = usb_pocket_wall; zf = usb_pocket_floor;
    // LCD 模組背面在 y = lcd_t - lcd_back_gap，薄壁盒前緣在其後方，整個盒子可以完整封住
    translate([usb_x - pw/2 - t, usb_y - pd/2 - t, wall - 0.01]) cube([pw + 2*t, pd + 2*t, zf + t - wall + 0.01]);
}

module usb_cutout() {
    pw = usb_pocket[0]; pd = usb_pocket[1]; zf = usb_pocket_floor;
    translate([usb_x - pw/2, usb_y - pd/2, -1]) cube([pw, pd, zf + 1]);
    translate([usb_x - usb_hole_w/2, usb_y - usb_hole_h/2, -1]) cube([usb_hole_w, usb_hole_h, zf + usb_pocket_wall + 2]);
}

// 右側壁：RESET / BOOT 迴紋針孔、電源開關槽
// RESET / BOOT 鍵帽（組裝位置，軸向 +X）
pcb_side_edge_x = bx0 + pcb_off_x + pcb_w - pcb_edge_notch;   // PCB 右緣內縮段（側按鍵、開關、SD 所在）
btn_face_x = pcb_side_edge_x + btn_face_out;   // 側按鍵按壓面
btn_wall_in = outer_w - wall;                          // 側壁內側面
// RESET / BOOT 一體式彈片按鍵
btn_flex_pts = [for (z = [btn_reset_z, btn_boot_z]) [y_pcb1 + side_y, pcb_pt([0, z])[1]]];   // [y 凸點, z]
module button_flex_cut() {
    for (p = btn_flex_pts) {
        zc = p[1]; w = btn_flex_w; g = btn_flex_gap; y0 = btn_flex_y[0]; y1 = btn_flex_y[1];
        // U 形縫（左右兩側 + 自由端），貫穿側壁
        difference() {
            translate([btn_wall_in - 1, y0, zc - w/2 - g]) cube([wall + 2, y1 - y0 + g, w + 2*g]);
            translate([btn_wall_in - 2, y0 - 1, zc - w/2]) cube([wall + 4, y1 - y0 + 1, w]);
        }
        // 彈片從內側削薄
        translate([btn_wall_in - 1, y0, zc - w/2]) cube([wall - btn_flex_t + 1, y1 - y0, w]);
    }
}
module button_nubs() {
    for (p = btn_flex_pts)
        translate([btn_face_x + btn_pretravel, p[0], p[1]]) rotate([0, 90, 0])
            cylinder(d = btn_nub_d, h = outer_w - btn_flex_t - btn_face_x - btn_pretravel + 0.01);
}


// SD 區側壁往內加厚：從側壁內面延伸到 PCB 內縮邊緣前 sd_bump_gap
sd_bump_x0 = pcb_side_edge_x + sd_bump_gap;
sd_floor_x = pcb_side_edge_x + sd_card_out - sd_floor_gap;   // 外側凹槽底
module sd_wall_bump() {
    sd_zc = pcb_pt([0, sd_z])[1];
    hz = sd_pocket_w/2 + (btn_wall_in - sd_floor_x) + 1.0;   // 涵蓋凹槽斜邊在牆內的範圍
    // Z 範圍：下端涵蓋凹槽斜邊；上端一路補到 BOOT 彈片 U 形縫下緣，
    // 否則凹槽喇叭口與彈片縫之間只剩約 1 mm 的薄肋（切片只有兩條線，容易破）
    z0 = sd_zc - hz;
    z1 = max(sd_zc + hz, pcb_pt([0, btn_boot_z])[1] - btn_flex_w/2 - btn_flex_gap);
    // 卡片那一層（PCB 正面之前）：貼近 PCB 內縮邊緣
    translate([sd_bump_x0, sd_bump_y[0], z0])
        cube([btn_wall_in - sd_bump_x0 + 0.01, y_pcb1 - sd_bump_y[0], z1 - z0]);
    // PCB 背面之後：只到 PCB 完整邊緣外 0.2 mm（讓開邊緣附近的蜂鳴器等元件）
    xb = bx0 + pcb_off_x + pcb_w + sd_bump_gap;
    translate([xb, y_pcb1 - 0.01, z0])
        cube([btn_wall_in - xb + 0.01, sd_bump_y[1] - y_pcb1 + 0.01, z1 - z0]);
}

module side_access() {
    y = y_pcb1 + side_y;
    // microSD：外側凹槽（Z 方向斜邊）挖到卡片端面前 sd_floor_gap，凹槽底開卡片插槽
    sd_zc = pcb_pt([0, sd_z])[1];
    fx = sd_floor_x;
    wi = btn_wall_in;   // 側壁內面
    // 凹槽上緣距 BOOT 彈片 U 形縫至少 1.5 mm（避免兩者之間只剩薄肋）
    zcap = pcb_pt([0, btn_boot_z])[1] - btn_flex_w/2 - btn_flex_gap - 1.5;
    intersection() {
    translate([-1, -1, -1]) cube([outer_w + 3, outer_d + 2, zcap + 1]);
    union() {
    // 深槽：凹槽底 → 側壁內面（在加厚區內，Y 不加寬，Z 方向 45° 斜邊）
    hull() {
        translate([fx, sd_pocket_y[0], sd_zc - sd_pocket_w/2]) cube([0.01, sd_pocket_y[1] - sd_pocket_y[0], sd_pocket_w]);
        translate([wi, sd_pocket_y[0], sd_zc - sd_pocket_w/2 - (wi - fx)])
            cube([0.01, sd_pocket_y[1] - sd_pocket_y[0], sd_pocket_w + 2*(wi - fx)]);
    }
    // 前方延伸段：往螢幕方向多 sd_pocket_front，底面停在 LCD 面板邊緣外（留 sd_front_wall 牆），不通到殼內
    py0 = sd_pocket_y[0] - sd_pocket_front;
    ffx = bx0 + (board_w + panel_w)/2 + 0.1 + sd_front_wall;
    hull() {
        translate([ffx, py0, sd_zc - sd_pocket_w/2 - (ffx - fx)]) cube([0.01, sd_pocket_y[0] - py0 + 0.01, sd_pocket_w + 2*(ffx - fx)]);
        translate([wi, py0, sd_zc - sd_pocket_w/2 - (wi - fx)])
            cube([0.01, sd_pocket_y[0] - py0 + 0.01, sd_pocket_w + 2*(wi - fx)]);
    }
    // 喇叭口：側壁內面 → 外表面（Y、Z 都加寬）
    hull() {
        translate([wi, py0, sd_zc - sd_pocket_w/2 - (wi - fx)])
            cube([0.01, sd_pocket_y[1] - py0, sd_pocket_w + 2*(wi - fx)]);
        translate([outer_w + 0.01, py0 - sd_flare[0], sd_zc - sd_pocket_w/2 - (outer_w - fx)])
            cube([1, sd_pocket_y[1] - py0 + sd_flare[0] + sd_flare[1], sd_pocket_w + 2*(outer_w - fx)]);
    }
    }
    }
    translate([sd_bump_x0 - 1, 0, 0])
        hull() for (s = [-1, 1])
            translate([0, lcd_t - lcd_back_gap/2, sd_zc + s*(sd_slot_hole[0] - sd_slot_hole[1])/2]) rotate([0, 90, 0])
                cylinder(d = sd_slot_hole[1], h = fx - sd_bump_x0 + 1.05);
    // 電源開關撥桿套的滑槽
    zc = pcb_pt([0, sw_knob_z])[1];
    translate([outer_w - wall - 1, y - sl_stem/2 - 0.2, zc - sl_stem/2 - 0.2])
        cube([wall + 2, sl_stem + 0.4, sw_travel + sl_stem + 0.4]);
}

// 電源開關撥桿套（組裝位置、OFF 位置）：XZ 平面輪廓沿 Y 擠出 sl_stem，可平放列印
knob_tip_x = pcb_side_edge_x + sw_knob_out;
module switch_slider_2d(reach_adj = 0) {   // reach_adj：齒往開關方向多伸出的長度（+ 較長 / − 較短），做測試件用
    zc = 0;
    gap = sw_knob_w/2 + 0.15;
    // 外露桿（端面小倒角）
    polygon([[btn_wall_in - 0.01, -sl_stem/2], [outer_w + sl_protrude - 0.3, -sl_stem/2],
             [outer_w + sl_protrude, -sl_stem/2 + 0.3], [outer_w + sl_protrude, sl_stem/2 - 0.3],
             [outer_w + sl_protrude - 0.3, sl_stem/2], [btn_wall_in - 0.01, sl_stem/2]]);
    // 內側擋片
    // 下緣：OFF 時比滑槽下緣再低「行程 + 0.8」，撥到 ON（上移 sw_travel）時仍蓋住整個滑槽
    // 上緣：OFF 時比滑槽上緣高 1.0
    pl0 = -sl_stem/2 - 0.2 - sw_travel - sl_cover;
    pl1 =  sl_stem/2 + sw_travel + 1.2;
    translate([btn_wall_in - sl_plate_t, pl0]) square([sl_plate_t, pl1 - pl0]);
    // 叉口：粗塊（Z 總高 2*sl_half_len）中間挖撥桿槽，槽底停在撥桿末端外 sl_tip_gap。
    // 撥桿套往外靠側壁、往內靠槽底頂住撥桿末端，X 方向被夾住，推的時候不會往內退而左右擺。
    // 齒尖位置：PCB 內縮邊緣外 sl_pcb_gap 再往內 reach_adj（齒在 PCB 背面之後，主板從正面放入不會撞到）。
    // 預設齒長依實測（sl_pcb_gap = −0.65）。
    xt = pcb_side_edge_x + sl_pcb_gap - reach_adj;
    difference() {
        translate([xt, -sl_half_len]) square([btn_wall_in - sl_plate_t - xt + 0.01, 2*sl_half_len]);
        translate([xt - 1, -gap]) square([knob_tip_x + sl_tip_gap - xt + 1, 2*gap]);
    }
}

module switch_slider() {
    // 2D 的 (x, y) → 殼體 (X, Z)，沿 Y 擠出
    translate([0, sl_stem/2, 0]) rotate([90, 0, 0]) linear_extrude(sl_stem) switch_slider_2d();
}

module switch_slider_in_case() {
    translate([0, y_pcb1 + side_y, pcb_pt([0, sw_knob_z])[1]]) switch_slider();
}

// 電子艙散熱槽（PCB 背面與夾層之間的風道，底進頂出）
module board_vents() {
    ya = y_pcb1 + 0.5; yb = y_div0 - corner_plate_t - 0.2;   // 後端停在角板前，角板兩端完整接在上下壁
    if (top_vents)
        slot_row(wall + 4, outer_w - wall - 4, ya, yb, outer_h - wall - 1, wall + 2);
    if (bottom_vents) {
        gap = usb_pocket[0]/2 + usb_pocket_wall + 1.5;
        slot_row(wall + 4, usb_x - gap, ya, yb, -1, wall + 2);
        slot_row(usb_x + gap, outer_w - wall - 4, ya, yb, -1, wall + 2);
    }
}

// 感測器艙側壁小通氣孔（壓力平衡；位置避開背蓋上的進/出氣孔）
module sensor_bay_vents() {
    if (sens_vents)
        for (x = [-1, outer_w - wall - 1], z = [outer_h*0.45 : 4 : outer_h*0.45 + 8])
            translate([x, y_sen0 + 3, z]) cube([wall + 2, sen_t - 8, 1.6]);
}

module screw_bosses() {
    intersection() {
        xz_prism(outer_w, outer_h, corner_r, outer_d, 0);
        for (p = screw_pts) let (
            y0  = outer_d - boss_depth,
            wx  = p[0] < outer_w/2 ? 0 : outer_w - wall - 0.5,
            ext = p[0] < outer_w/2 ? p[0] + boss_d/2 - wall : outer_w - wall - (p[0] - boss_d/2)
        ) difference() {
            union() {
                hull() {
                    y_cyl(p[0], p[1], boss_d, y0, boss_depth);
                    translate([wx, y0, p[1] - boss_d/2]) cube([wall + 0.5, boss_depth, boss_d]);
                }
                // 45° 斜撐：正面朝下列印時，螺絲柱前端不會懸空（落在夾層缺口範圍內）
                hull() {
                    y_cyl(p[0], p[1], boss_d, y0, 0.01);
                    translate([wx, y0, p[1] - boss_d/2]) cube([wall + 0.5, 0.01, boss_d]);
                    translate([wx, y0 - ext, p[1] - boss_d/2]) cube([wall + 0.5, 0.01, boss_d]);
                }
            }
            y_cyl(p[0], p[1], screw_d, outer_d - boss_depth - 1, boss_depth + 2);
        }
    }
}

// 外殼鎖銅柱的角板：每個角一條 45° 斜橋（兩端接側壁與上 / 下壁，正面朝下列印時是直線橋接，免支撐），
// 中間橫過銅柱正後方，開 M2 通孔。角板後面 = 夾層前面，前面離銅柱頂 pad_pull_gap。
y_plate0 = y_div0 - corner_plate_t;
module corner_plates() {
    for (h = mount_holes) let (p = pcb_pt(h),
            sx = p[0] < outer_w/2 ? -1 : 1, sz = p[1] < outer_h/2 ? -1 : 1,
            wx = sx < 0 ? wall - 0.3 : outer_w - wall + 0.3,     // 側壁內面（埋進 0.3）
            wz = sz < 0 ? wall - 0.3 : outer_h - wall + 0.3,
            dx = abs(wx - p[0]), dz = abs(wz - p[1]),
            a = [wx, p[1] - sz*dx], b = [p[0] - sx*dz, wz])
        difference() {
            hull() {
                y_cyl(a[0], a[1], corner_plate_w, y_plate0, corner_plate_t);
                y_cyl(b[0], b[1], corner_plate_w, y_plate0, corner_plate_t);
            }
            y_cyl(p[0], p[1], div_screw_clear, y_plate0 - 1, corner_plate_t + 2);
        }
}

module body(with_corner_plates = true) {
    union() {
    difference() {
        union() {
            difference() {
                outer_shell_solid();
                cavity();
            }
            glass_ledge();
            screw_bosses();
            usb_pocket_shell();
            sd_wall_bump();
            if (with_corner_plates) intersection() { corner_plates(); outer_shell_solid(); }
        }
        usb_cutout();
        side_access();
        board_vents();
        sensor_bay_vents();
        button_flex_cut();
    }
    button_nubs();
    }
}

// ---------------------------------------------------------------------
//  Divider（隔熱夾層）
// ---------------------------------------------------------------------
module divider_outline(y0, d, inset = 0) {
    x0 = wall + tol + inset; x1 = outer_w - wall - tol - inset;
    z0 = wall + tol + inset; z1 = outer_h - wall - tol - inset;
    difference() {
        translate([x0, 0, z0]) xz_prism(x1 - x0, z1 - z0, max(glass_r - inset, 0.3), d, y0);
        // 讓開底部 USB-C 凹槽薄壁
        translate([usb_x - usb_pocket[0]/2 - usb_pocket_wall - 0.4, y0 - 1, -1])
            cube([usb_pocket[0] + 2*usb_pocket_wall + 0.8, d + 2, usb_pocket_floor + usb_pocket_wall + 0.4 + 1 - inset]);
        // 讓開背蓋螺絲柱
        for (p = screw_pts)
            translate([p[0] < outer_w/2 ? -1 : outer_w - notch - inset, y0 - 1,
                       p[1] - boss_d/2 - tol - 0.3 - inset])
                cube([notch + 1 + inset, d + 2, boss_d + 2*tol + 0.6 + 2*inset]);
    }
}

// 夾層穿線槽：對準 2x12 排母 J7
hdr0 = pcb_pt([header_pcb[0], header_pcb[1]]);
module cable_hole_shape(grow = 0, y0 = 0, d = 100) {
    g = grow + cable_slot_margin;
    translate([hdr0[0] - g, y0, hdr0[1] - g])
        cube([header_pcb[2] + 2*g, d, header_pcb[3] + 2*g]);
}

module divider() {
    difference() {
        union() {
            divider_outline(y_div0, div_t);
        }
        // 封閉空氣層（保留支撐柱、邊框與穿線孔周圍）
        difference() {
            divider_outline(y_div0 + div_skin, div_air, 2.5);
            for (x = [wall + 6 : div_rib_pitch : outer_w - wall - 4],
                 z = [wall + 6 : div_rib_pitch : outer_h - wall - 4])
                translate([x - 1, y_div0, z - 1]) cube([2, div_t, 2]);
            cable_hole_shape(2, y_div0 - 1, div_t + 2);
            for (h = mount_holes) let (p = pcb_pt(h)) y_cyl(p[0], p[1], post_d + 1, y_div0 - 1, div_t + 2);
        }
        cable_hole_shape(0, y_div0 - 1, div_t + 2);
        // M2 螺絲孔：從夾層背面穿過外殼角板鎖進銅柱
        for (h = mount_holes) let (p = pcb_pt(h))
            y_cyl(p[0], p[1], div_screw_clear, y_pcb1, y_div1 - y_pcb1 + 1);
    }
}

// ---------------------------------------------------------------------
//  Back cover
// ---------------------------------------------------------------------
// 背蓋上對準感測器的進/出氣孔（形狀仿 Sensirion 指南 Fig.11 的密封墊）
module port_holes(y0, d, grow = 0) {
    y_cyl(in_round_c[0], in_round_c[1], in_round_d + 2*grow, y0, d);
    translate([in_square_c[0] - in_square_s/2 - grow, y0, in_square_c[1] - in_square_s/2 - grow])
        cube([in_square_s + 2*grow, d, in_square_s + 2*grow]);
    y_cyl(out_c[0], out_c[1], out_d + 2*grow, y0, d);
}

module out_bars() {
    if (out_bars > 0) intersection() {
        y_cyl(out_c[0], out_c[1], out_d + 1, outer_d, back_t);
        for (i = [1 : out_bars])
            translate([out_c[0] - out_d/2 - 1, outer_d, out_c[1] - out_d/2 + i*out_d/(out_bars + 1) - 0.5])
                cube([out_d + 2, back_t, 1]);
    }
}

// 密封墊：感測器進/出氣面外形，挖出進氣與出氣孔（可用 TPU 列印或照此裁泡棉）
module gasket() {
    difference() {
        translate([sen_x0, outer_d - sen_face_gap, sen_z0]) cube([sen_w, sen_face_gap, sen_l]);
        port_holes(outer_d - sen_face_gap - 1, sen_face_gap + 2);
    }
}

module back_cover() {
    back_cover_shell();
    out_bars();
}

module back_cover_shell() {
    lip = 1.2; lip_d = 2.0;
    rt = 1.2;                              // 感測器座框厚
    rh = sen_face_gap + 3;                 // 座框高度（包住感測器側面 3 mm，也圍住密封墊）
    sx0 = sen_x0 - tol; sx1 = sen_x0 + sen_w + tol;
    sz0 = sen_z0 - tol; sz1 = sen_z0 + sen_l + tol;
    difference() {
        union() {
            xz_prism(outer_w, outer_h, corner_r, back_t, outer_d);
            // 定位唇
            difference() {
                // 圓角跟著內腔（內腔圓角 = glass_r + glass_tol）
                translate([wall + tol, 0, wall + tol])
                    xz_prism(inner_w - 2*tol, inner_h - 2*tol, glass_r, lip_d + 0.01, outer_d - lip_d);
                translate([wall + tol + lip, 0, wall + tol + lip])
                    xz_prism(inner_w - 2*tol - 2*lip, inner_h - 2*tol - 2*lip, max(glass_r - lip, 0.3), lip_d + 2, outer_d - lip_d - 1);
                for (p = screw_pts)
                    translate([p[0] < outer_w/2 ? -1 : outer_w - notch, outer_d - lip_d - 1, p[1] - boss_d/2 - tol - 0.5])
                        cube([notch + 1, lip_d + 2, boss_d + 2*tol + 1]);
            }
            // 感測器座框（四周圍住開口面，壓泡棉密封）
            difference() {
                translate([sx0 - rt, outer_d - rh, sz0 - rt]) cube([sx1 - sx0 + 2*rt, rh + 0.01, sz1 - sz0 + 2*rt]);
                translate([sx0, outer_d - rh - 1, sz0]) cube([sx1 - sx0, rh + 2, sz1 - sz0]);
            }
            // 感測器托架：四角 L 形角柱，從背蓋往前延伸到夾層前 sen_guide_front_gap
            gy0 = y_div1 + sen_guide_front_gap;
            gt = sen_guide_t; gl = sen_guide_leg;
            for (cx = [0, 1], cz = [0, 1]) {
                x_out = cx == 0 ? sx0 - gt : sx1;          // 側邊直腳
                z_out = cz == 0 ? sz0 - gt : sz1;          // 上下橫腳
                x_leg = cx == 0 ? sx0 - gt : sx1 + gt - gl;
                z_leg = cz == 0 ? sz0 - gt : sz1 + gt - gl;
                translate([x_out, gy0, z_leg]) cube([gt, outer_d - gy0 + 0.01, gl]);
                translate([x_leg, gy0, z_out]) cube([gl, outer_d - gy0 + 0.01, gt]);
            }
        }
        port_holes(outer_d - 1, back_t + 2);
        // 螺絲孔 + 沉頭
        for (p = screw_pts) {
            y_cyl(p[0], p[1], screw_clear, outer_d - 1, back_t + 2);
            translate([p[0], total_d + 0.01, p[1]]) rotate([90, 0, 0])
                cylinder(d1 = screw_head, d2 = screw_clear, h = (screw_head - screw_clear)/2);
        }
    }
}

// ---------------------------------------------------------------------
//  Base（底部淨空 base_clear：放 USB-C 彎頭線 + 進氣）
// ---------------------------------------------------------------------
// ---------------------------------------------------------------------
//  一體式外殼：底座直接長在外殼底部（U 形裙邊，底面與後方開放：USB 線從下方插入、從後方出線）
// ---------------------------------------------------------------------
// 擺放在桌面的變換：裙邊底面（後端離外殼底面 base_clear）落在 z = 0
stand_lift = total_d*sin(base_tilt) + base_clear*cos(base_tilt);
module stand_transform() {
    translate([0, 0, stand_lift]) rotate([-base_tilt, 0, 0]) children();
}

module stand() {
    st = stand_wall; c = front_chamfer; g = stand_back_gap;
    H = base_clear + total_d*tan(base_tilt) + 5;
    intersection() {
        difference() {
            // 外形：左右、正面切齊外殼（正面左右也有同樣的倒角），往上補滿外殼底部圓角外側
            hull() {
                translate([c, 0, -H]) cube([outer_w - 2*c, 0.01, H + corner_r]);
                translate([0, c, -H]) cube([outer_w, total_d - c, H + corner_r]);
            }
            // 外殼本體所在處全部挖掉（只留外殼外面的部分：底下的裙邊 + 底部圓角外側的補塊）
            outer_shell_solid();
            // 背蓋所在處留 g 間隙，背蓋拆裝不會磨到
            translate([-g, 0, -g]) xz_prism(outer_w + 2*g, outer_h + 2*g, corner_r + g, total_d - outer_d + 1, outer_d - 0.01);
            // 中空、底面與後方開放（後方不做牆：正面朝下列印時那面牆會變成懸空橋；USB 線直接從後方出）
            translate([st, st, -H - 1]) cube([outer_w - 2*st, total_d, H + 1]);
            // 左右橫向進氣縫
            for (z = stand_slot_z)
                translate([-1, base_grille_y, z]) cube([outer_w + 2, total_d - 2*base_grille_y, 2]);
        }
        // 桌面以上
        rotate([base_tilt, 0, 0]) translate([0, 0, -stand_lift]) translate([-50, -50, 0]) cube([outer_w + 100, total_d + 100, 200]);
    }
}

module body_with_stand() {
    union() { body(); stand(); }
}

module base_transform() {
    translate([0, 0, base_lift]) rotate([-base_tilt, 0, 0]) children();
}

module base() {
    m = base_margin;
    zb = -(base_clear + base_floor + 30);
    H = max(base_pocket, base_side_h);
    // 後方降低段：感測器進氣口左右各留 3 mm
    bx0 = min(in_round_c[0] - in_round_d/2, in_square_c[0] - in_square_s/2) - 3;
    bx1 = max(in_round_c[0] + in_round_d/2, in_square_c[0] + in_square_s/2) + 3;
    ux = outer_w/2;
    intersection() {
        translate([-m - 1, -m - 1, 0]) cube([outer_w + 2*m + 2, total_d + 2*m + 20, base_lift + H + 15]);
        base_transform() difference() {
            translate([-m, -m, zb]) linear_extrude(-zb + H) rrect2d(outer_w + 2*m, total_d + 2*m, corner_r + m);
            // 外殼插槽
            translate([-tol, 0, -tol]) xz_prism(outer_w + 2*tol, outer_h + 2*tol, corner_r + tol, total_d + 2*tol, -tol);
            // 正面維持 base_pocket 高，左右圍牆以 45° 斜坡升高（列印不懸空）
            translate([-m - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(outer_w + 2*m + 2)
                polygon([[-m - 2, base_pocket], [base_ramp_y, base_pocket],
                         [base_ramp_y + H + 1 - base_pocket, H + 1], [-m - 2, H + 1]]);
            // 後方圍牆在感測器進氣口下方降低（兩側 45° 斜邊）
            if (base_back_low < H)
                translate([0, total_d + m + 1, 0]) rotate([90, 0, 0]) linear_extrude(m + 2)
                    polygon([[bx0, base_back_low], [bx1, base_back_low],
                             [bx1 + H + 1 - base_back_low, H + 1], [bx0 - (H + 1 - base_back_low), H + 1]]);
            // 下方腔室（上方由外殼底面蓋住，不懸空）
            translate([wall, 1.5, -base_clear]) cube([outer_w - 2*wall, total_d - 3, base_clear + 0.01]);
            // 左右進氣格柵：直立窄縫，平頂（2 mm 寬的橋接，一般印表機可直接印）
            let (gl = total_d - 2*base_grille_y,
                 n  = floor((gl - base_grille_slot) / base_grille_pitch) + 1,
                 y0 = total_d/2 - ((n - 1)*base_grille_pitch + base_grille_slot)/2)
                for (i = [0 : n - 1])
                    translate([-m - 1, y0 + i*base_grille_pitch, -base_clear + 2])
                        cube([outer_w + 2*m + 2, base_grille_slot, base_clear - 5]);
            // 後方出線口：平頂矩形（頂部需要支撐）
            translate([ux - 9, total_d/2, -base_clear]) cube([18, total_d, base_clear - 2.5]);
        }
    }
}

// ---------------------------------------------------------------------
//  示意模型
// ---------------------------------------------------------------------
module board_in_case() { translate([bx0, by0, bz0]) esp32s3_lcd28b(); }

// SEN6x STEP → 殼體座標：STEP x → -Z、y → -Y（開口面朝後）、z → -X
module sensor_place() {
    multmatrix([[0, 0, -1, sen_cx], [0, 1, 0, y_sen0], [1, 0, 0, sen_zc], [0, 0, 0, 1]])
        children();
}

module sensor_model() { color("SlateGray") sensor_place() import(sen_stl); }

// 干涉檢查用外形方塊
module sensor_box() { translate([sen_x0, y_sen0, sen_z0]) cube([sen_w, sen_t, sen_l]); }

module sensor_dummy() { sensor_model(); }

// explode = 0：組好；explode = 1：完整爆炸圖（各零件沿 Y 依組裝順序拉開，單位 mm）
// 開發板從正面裝入；夾層、感測器、密封墊、背蓋從背面依序裝入
ex_board   = -50;
ex_divider =  45;
ex_sensor  =  70;
ex_gasket  =  92;
ex_cover   = 118;
ex_base    = -35;
ex_side    =  22;   // 鍵帽與開關撥桿套往右拉出

module assembly(explode = 0, with_base = true, show_body = true, integrated = false) {
    module case_parts() {
        if (show_body) color("Ivory") render() if (integrated) body_with_stand(); else body();
        translate([0, explode*ex_board,   0]) board_in_case();
        translate([0, explode*ex_divider, 0]) color("LightSteelBlue") render() divider();
        translate([0, explode*ex_sensor,  0]) sensor_dummy();
        translate([0, explode*ex_gasket,  0]) color("Gold") render() gasket();
        translate([0, explode*ex_cover,   0]) color("Tan") render() back_cover();
        translate([explode*ex_side, 0, 0]) color("DarkOrange") switch_slider_in_case();
    }
    if (integrated) {
        stand_transform() case_parts();
    } else if (with_base) {
        color("BurlyWood") translate([0, 0, explode*ex_base]) render() base();
        base_transform() case_parts();
    } else {
        case_parts();
    }
}
