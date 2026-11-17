// =====================================================================
//  vindstyrka_case.scad — 直立式空氣品質監測器外殼（緊貼螢幕邊框）
//  Waveshare ESP32-S3-Touch-LCD-2.8B + Sensirion SEN63C
//
//  由前到後：正面板 → 螢幕/主板 → 隔熱夾層 → SEN63C → 背蓋
//
//  零件：
//    body()        主殼體（正面螢幕窗、側壁、USB-C 孔、通風槽、背蓋螺絲柱）
//    divider()     隔熱夾層（雙層牆 + 封閉空氣層，前方壓柱壓住 PCB）
//    back_cover()  背蓋（感測器定位框、壓柱壓住夾層）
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
inner_w = board_w + 2*tol;
inner_h = board_h + 2*tol;
outer_w = inner_w + 2*wall;
outer_h = inner_h + 2*wall;

bx0 = wall + tol;                    // 主板左下角（殼體座標）
bz0 = wall + tol;
by0 = front_t;                       // 玻璃正面
board_cx = bx0 + board_w/2;
board_cz = bz0 + board_h/2;

y_pcb1  = front_t + lcd_t + pcb_t;   // PCB 背面
y_comp1 = y_pcb1 + comp_h;           // 最高元件
y_div0  = y_comp1 + div_gap;         // 夾層前面
y_div1  = y_div0 + div_t;            // 夾層背面
y_sen0  = y_div1 + 0.3;              // 感測器前面
outer_d = y_sen0 + sen_t + sen_back_gap;   // 殼體深（不含背蓋）
total_d = outer_d + back_t;

sen_x0 = outer_w/2 + sen_off_x - sen_w/2;
sen_z0 = wall + sen_wall_gap;
sen_split_x = sen_x0 + sen_port_split;

usb_x = board_cx + usb_off_x;
usb_y = y_pcb1 + usb_rec_h/2;

// 背蓋螺絲柱（四個內角，只在最後 boss_depth 深度內）
bc = wall + boss_d/2 - 0.2;
screw_pts = [[bc, bc], [outer_w - bc, bc], [bc, outer_h - bc], [outer_w - bc, outer_h - bc]];
notch = wall + boss_d + tol;         // 夾層四角讓開螺絲柱的缺角（從外緣量）

// 背蓋 → 夾層 的壓柱（感測器左右兩側）
cover_posts = [[(wall + sen_x0)/2, outer_h/2], [(sen_x0 + sen_w + outer_w - wall)/2, outer_h/2]];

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
    translate([wall, 0, wall]) xz_prism(inner_w, inner_h, cav_r, outer_d, front_t);
}

module screen_window() {
    cx = board_cx + view_off_x;
    cz = board_cz + view_off_z;
    c  = window_chamfer;
    hull() {
        translate([cx - view_w/2 - c, -0.01, cz - view_h/2 - c]) cube([view_w + 2*c, 0.01, view_h + 2*c]);
        translate([cx - view_w/2, c, cz - view_h/2]) cube([view_w, front_t - c + 0.5, view_h]);
    }
}

module usb_cutout() {
    translate([usb_x - usb_hole_w/2, usb_y - usb_hole_h/2, -1]) cube([usb_hole_w, usb_hole_h, wall + 2]);
    translate([usb_x - usb_relief_w/2, usb_y - usb_relief_h/2, -1]) cube([usb_relief_w, usb_relief_h, usb_relief_d + 1]);
}

// 感測器進/出氣槽（底壁，感測器端面正下方）
module port_vents() {
    ya = y_sen0 + 2; yb = y_sen0 + sen_t - 2;
    slot_row(sen_x0 + 1, sen_split_x - 1.2, ya, yb, -1, wall + 2);            // 進氣
    slot_row(sen_split_x + 1.2, sen_x0 + sen_w - 1, ya, yb, -1, wall + 2);    // 出氣
}

// 電子艙散熱槽（PCB 背面與夾層之間的風道，底進頂出）
module board_vents() {
    ya = y_pcb1 + 0.5; yb = y_div0 - 0.3;
    if (top_vents)
        slot_row(wall + 4, outer_w - wall - 4, ya, yb, outer_h - wall - 1, wall + 2);
    if (bottom_vents) {
        gap = usb_relief_w/2 + 1.5;
        slot_row(wall + 4, usb_x - gap, ya, yb, -1, wall + 2);
        slot_row(usb_x + gap, outer_w - wall - 4, ya, yb, -1, wall + 2);
    }
}

module screw_bosses() {
    intersection() {
        xz_prism(outer_w, outer_h, corner_r, outer_d, 0);
        for (p = screw_pts) difference() {
            hull() {
                y_cyl(p[0], p[1], boss_d, outer_d - boss_depth, boss_depth);
                translate([p[0] < outer_w/2 ? 0 : outer_w - wall - 0.5, outer_d - boss_depth,
                           p[1] < outer_h/2 ? 0 : outer_h - wall - 0.5])
                    cube([wall + 0.5, boss_depth, wall + 0.5]);
            }
            y_cyl(p[0], p[1], screw_d, outer_d - boss_depth - 1, boss_depth + 2);
        }
    }
}

// 底部外側分隔鰭片：把進氣與出氣分開
module port_fin() {
    translate([sen_split_x - 0.6, y_sen0 + 1, -port_fin]) cube([1.2, sen_t - 2, port_fin + 0.01]);
}

module body() {
    difference() {
        union() {
            difference() {
                xz_prism(outer_w, outer_h, corner_r, outer_d, 0);
                cavity();
            }
            screw_bosses();
            port_fin();
        }
        screen_window();
        usb_cutout();
        port_vents();
        board_vents();
    }
}

// ---------------------------------------------------------------------
//  Divider（隔熱夾層）
// ---------------------------------------------------------------------
module divider_outline(y0, d, inset = 0) {
    x0 = wall + tol + inset; x1 = outer_w - wall - tol - inset;
    z0 = wall + tol + inset; z1 = outer_h - wall - tol - inset;
    difference() {
        translate([x0, y0, z0]) cube([x1 - x0, d, z1 - z0]);
        // 讓開背蓋螺絲柱
        for (p = screw_pts)
            translate([p[0] < outer_w/2 ? -1 : outer_w - notch - inset, y0 - 1,
                       p[1] < outer_h/2 ? -1 : outer_h - notch - inset])
                cube([notch + 1 + inset, d + 2, notch + 1 + inset]);
    }
}

module cable_hole_shape(grow = 0, y0 = 0, d = 100) {
    translate([outer_w/2 + cable_hole_x_off - cable_hole[0]/2 - grow, y0,
               cable_hole_z - cable_hole[1]/2 - grow])
        cube([cable_hole[0] + 2*grow, d, cable_hole[1] + 2*grow]);
}

module divider() {
    difference() {
        union() {
            divider_outline(y_div0, div_t);
            // 前方壓柱：壓住 PCB 背面
            for (p = pcb_posts) {
                y_cyl(bx0 + p[0], bz0 + p[1], post_d, y_pcb1, y_div0 - y_pcb1 + 0.01);
                if (use_pins) y_cyl(bx0 + p[0], bz0 + p[1], pin_d, y_pcb1 - 1.5, 1.6);
            }
        }
        // 封閉空氣層（保留支撐柱、邊框與穿線孔周圍）
        difference() {
            divider_outline(y_div0 + div_skin, div_air, 2.5);
            for (x = [wall + 6 : div_rib_pitch : outer_w - wall - 4],
                 z = [wall + 6 : div_rib_pitch : outer_h - wall - 4])
                translate([x - 1, y_div0, z - 1]) cube([2, div_t, 2]);
            cable_hole_shape(2, y_div0 - 1, div_t + 2);
            for (p = pcb_posts) y_cyl(bx0 + p[0], bz0 + p[1], post_d + 1, y_div0 - 1, div_t + 2);
            for (p = cover_posts) y_cyl(p[0], p[1], 6, y_div0 - 1, div_t + 2);
        }
        cable_hole_shape(0, y_div0 - 1, div_t + 2);
    }
}

// ---------------------------------------------------------------------
//  Back cover
// ---------------------------------------------------------------------
module back_cover() {
    lip = 1.2; lip_d = 2.0;
    g = 6; gt = 1.2; gd = 6;   // 感測器定位框：腳長 / 厚 / 深
    sx0 = sen_x0 - tol; sx1 = sen_x0 + sen_w + tol;
    sz0 = sen_z0;       sz1 = sen_z0 + sen_l + tol;
    difference() {
        union() {
            xz_prism(outer_w, outer_h, corner_r, back_t, outer_d);
            // 定位唇（上、左、右；底部不做，避免擋住感測器端面）
            difference() {
                translate([wall + tol, outer_d - lip_d, wall + 4])
                    cube([inner_w - 2*tol, lip_d + 0.01, inner_h - 4 - tol]);
                translate([wall + tol + lip, outer_d - lip_d - 1, wall + 3])
                    cube([inner_w - 2*tol - 2*lip, lip_d + 2, inner_h - 3 - tol - lip]);
                for (p = screw_pts)
                    y_cyl(p[0], p[1], boss_d + 2*tol + 1, outer_d - lip_d - 1, lip_d + 2);
            }
            // 壓柱：壓住夾層
            for (p = cover_posts) y_cyl(p[0], p[1], 5, y_div1, outer_d - y_div1 + 0.01);
            // 感測器定位框（四角 L 形；下方兩角只做側腳）
            for (x = [sx0 - gt, sx1]) {
                translate([x, outer_d - gd, sz0 + 2]) cube([gt, gd + 0.01, g]);
                translate([x, outer_d - gd, sz1 - g]) cube([gt, gd + 0.01, g + gt]);
            }
            for (x = [sx0, sx1 - g]) translate([x, outer_d - gd, sz1]) cube([g, gd + 0.01, gt]);
            // 感測器背面墊片
            for (x = [sx0 + 5, sx1 - 9], z = [sz0 + 8, sz1 - 12])
                translate([x, outer_d - sen_back_gap + 0.1, z]) cube([4, sen_back_gap, 4]);
        }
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
module base_transform() {
    translate([0, 0, base_lift]) rotate([-base_tilt, 0, 0]) children();
}

module base() {
    m = base_margin;
    zb = -(base_clear + base_floor + 30);
    intersection() {
        translate([-m - 1, -m - 1, 0]) cube([outer_w + 2*m + 2, total_d + 2*m + 20, base_lift + base_pocket + 5]);
        base_transform() difference() {
            translate([-m, -m, zb]) linear_extrude(-zb + base_pocket) rrect2d(outer_w + 2*m, total_d + 2*m, corner_r + m);
            // 外殼插槽
            translate([-tol, 0, -tol]) xz_prism(outer_w + 2*tol, outer_h + 2*tol, corner_r + tol, total_d + 2*tol, -tol);
            // 下方腔室
            translate([wall, 1.5, -base_clear]) cube([outer_w - 2*wall, total_d - 3, base_clear + 0.01]);
            // 後方出線口
            translate([outer_w/2 - 9, total_d/2, -base_clear]) cube([18, total_d, base_clear - 2.5]);
            // 正面與兩側進氣口
            translate([5, -m - 1, -base_clear + 2]) cube([outer_w - 10, total_d/2, base_clear - 5]);
            translate([-m - 1, 6, -base_clear + 2]) cube([outer_w + 2*m + 2, total_d - 12, base_clear - 5]);
        }
    }
}

// ---------------------------------------------------------------------
//  示意模型
// ---------------------------------------------------------------------
module board_in_case() { translate([bx0, by0, bz0]) esp32s3_lcd28b(); }

module sensor_dummy() {
    color("WhiteSmoke") translate([sen_x0, y_sen0, sen_z0]) cube([sen_w, sen_t, sen_l]);
    // 進/出氣口位置示意
    color("OrangeRed")  translate([sen_x0 + 1, y_sen0 + 2, sen_z0 - 0.1]) cube([sen_port_split - 2, sen_t - 4, 0.2]);
    color("RoyalBlue")  translate([sen_split_x + 1, y_sen0 + 2, sen_z0 - 0.1]) cube([sen_w - sen_port_split - 2, sen_t - 4, 0.2]);
}

module assembly(explode = 0, with_base = true, show_body = true) {
    module case_parts() {
        if (show_body) color("Ivory") body();
        translate([0, explode*0.5, 0]) color("LightSteelBlue") divider();
        translate([0, explode*1.0, 0]) sensor_dummy();
        translate([0, explode*1.6, 0]) color("Tan") back_cover();
        translate([0, -explode*0.6, 0]) board_in_case();
    }
    if (with_base) {
        color("BurlyWood") translate([0, 0, -explode*0.5]) base();
        base_transform() case_parts();
    } else {
        case_parts();
    }
}
