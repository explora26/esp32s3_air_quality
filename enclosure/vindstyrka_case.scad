// =====================================================================
//  vindstyrka_case.scad — 直立塔式空氣品質監測器外殼
//  Waveshare ESP32-S3-Touch-LCD-2.8B + Sensirion SEN63C
//
//  零件：
//    body()        主殼體（含正面螢幕窗、感測器艙、隔板、螺絲柱）
//    back_cover()  背蓋（壓住主板與感測器、散熱槽）
//    base()        傾斜底座（可選）
//    assembly()    組裝預覽（含主板 / 感測器的示意方塊）
//
//  本檔只定義 module，不產生幾何；請開 parts/*.scad 或 assembly.scad。
// =====================================================================

include <params.scad>

total_d = outer_d + back_t;

// ---- 衍生位置 ----
board_cx = outer_w/2;                         // 模組中心 X
board_y0 = front_t;                           // 玻璃正面貼正面板內側
board_x0 = board_cx - board_w/2;
board_z0 = z_board_c - board_h/2;

sen_x0 = wall + sen_wall_gap;
sen_y0 = front_t + 0.5;
sen_z0 = z_sens0 + tol;
sen_split_y = sen_y0 + sen_port_split;

// 側邊進出氣槽的 Z 範圍
vent_z0 = sen_z0 + 3;
vent_z1 = sen_z0 + sen_h - 3;

// 背蓋螺絲位置 [x, z]：上方兩角 + 隔板高度兩側
boss_inset = wall + boss_d/2 - 0.5;
screw_pts = [
    [boss_inset,           outer_h - boss_inset],
    [outer_w - boss_inset, outer_h - boss_inset],
    [boss_inset,           z_part + partition_t/2],
    [outer_w - boss_inset, z_part + partition_t/2],
];

// 背蓋壓柱（壓在 PCB 背面四角）
post_gap = 0.5;
post_pts = [
    for (sx = [-1, 1], sz = [-1, 1])
        [board_cx + sx*(board_w/2 - 4), z_board_c + sz*(board_h/2 - 4)]
];

// ---------------------------------------------------------------------
//  Helpers
// ---------------------------------------------------------------------
module rrect2d(w, h, r) {
    rr = min(r, w/2 - 0.01, h/2 - 0.01);
    translate([rr, rr]) offset(r = rr) square([w - 2*rr, h - 2*rr]);
}

// 在 XZ 平面畫圓角矩形，沿 +Y 擠出 d（y 從 y0 到 y0+d）
module xz_prism(w, h, r, d, y0 = 0) {
    translate([0, y0 + d, 0]) rotate([90, 0, 0])
        linear_extrude(d) rrect2d(w, h, r);
}

// 沿 Y 方向的圓柱，起點 y0、長度 l
module y_cyl(x, z, d, y0, l) {
    translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d = d, h = l);
}

// ---------------------------------------------------------------------
//  Body
// ---------------------------------------------------------------------
module inner_cavity(extra_back = 1) {
    translate([wall, 0, wall])
        xz_prism(inner_w, outer_h - 2*wall, max(corner_r - wall, 0.5),
                 inner_d + extra_back, front_t);
}

module screen_window() {
    cx = board_cx + view_off_x;
    cz = z_board_c + view_off_z;
    c  = window_chamfer;
    hull() {
        translate([cx - view_w/2 - c, -0.01, cz - view_h/2 - c])
            cube([view_w + 2*c, 0.01, view_h + 2*c]);
        translate([cx - view_w/2, c, cz - view_h/2])
            cube([view_w, front_t - c + 0.5, view_h]);
    }
}

module usb_cutout() {
    uy = board_y0 + usb_depth;
    if (usb_side == "right")
        translate([outer_w - wall - 1, uy - usb_h/2, z_board_c + usb_pos - usb_w/2])
            cube([wall + 2, usb_h, usb_w]);
    else if (usb_side == "left")
        translate([-1, uy - usb_h/2, z_board_c + usb_pos - usb_w/2])
            cube([wall + 2, usb_h, usb_w]);
    else if (usb_side == "top")
        translate([board_cx + usb_pos - usb_w/2, uy - usb_h/2, outer_h - wall - 1])
            cube([usb_w, usb_h, wall + 2]);
}

// 左壁感測器進 / 出氣槽（垂直長槽，沿 Y 排列）
module sensor_vents() {
    groups = [
        [sen_y0 + 1.5,       sen_split_y - 1.5],          // 進氣
        [sen_split_y + 1.5,  sen_y0 + sen_d - 1.5],       // 出氣
    ];
    for (g = groups) {
        n = floor((g[1] - g[0] - slot_w) / slot_pitch) + 1;
        span = (n - 1) * slot_pitch + slot_w;
        ys = (g[0] + g[1])/2 - span/2;
        for (i = [0 : n - 1])
            translate([-1, ys + i*slot_pitch, vent_z0])
                cube([wall + 2, slot_w, vent_z1 - vent_z0]);
    }
}

// 頂部散熱槽（沿 Y 的長槽，沿 X 排列）
module top_vents() {
    n = 9;
    span = (n - 1) * slot_pitch;
    for (i = [0 : n - 1])
        translate([outer_w/2 - span/2 + i*slot_pitch - slot_w/2,
                   front_t + 4, outer_h - wall - 1])
            cube([slot_w, inner_d - 9, wall + 2]);
}

// 主板定位框（貼正面板內側，四邊各一段，留角落缺口方便走線）
module board_frame() {
    fw = 1.2; fh = 3.0; gap = tol;
    x0 = board_x0 - gap; x1 = board_x0 + board_w + gap;
    z0 = board_z0 - gap; z1 = board_z0 + board_h + gap;
    seg = 0.6;   // 每邊長度比例
    // 左右
    for (x = [x0 - fw, x1])
        translate([x, front_t - 0.01, (z0 + z1)/2 - (z1 - z0)*seg/2])
            cube([fw, fh, (z1 - z0)*seg]);
    // 上下
    for (z = [z0 - fw, z1])
        translate([(x0 + x1)/2 - (x1 - x0)*seg/2, front_t - 0.01, z])
            cube([(x1 - x0)*seg, fh, fw]);
}

module partition() {
    hole_w = 12; hole_d = 7;
    intersection() {
        inner_cavity(0);
        difference() {
            translate([0, front_t - 0.01, z_part])
                cube([outer_w, inner_d + 0.02, partition_t]);
            // 感測器線材孔：靠右後方
            translate([outer_w - wall - 2 - hole_w,
                       outer_d - hole_d - 2, z_part - 1])
                cube([hole_w, hole_d, partition_t + 2]);
        }
    }
}

module screw_bosses() {
    for (p = screw_pts)
        intersection() {
        xz_prism(outer_w, outer_h, corner_r, outer_d, 0);   // 不可超出外殼
        difference() {
            hull() {
                y_cyl(p[0], p[1], boss_d, outer_d - boss_depth, boss_depth);
                // 連到最近的側壁，增加強度
                y_cyl(p[0] < outer_w/2 ? wall/2 : outer_w - wall/2, p[1],
                      boss_d, outer_d - boss_depth, boss_depth);
            }
            y_cyl(p[0], p[1], screw_d, outer_d - boss_depth - 1, boss_depth + 2);
        }
        }
}

module sensor_cradle() {
    // 右端擋塊（兩個小柱，中間留給線材）
    for (y = [sen_y0, sen_y0 + sen_d - 3])
        translate([sen_x0 + sen_l + tol, y, z_sens0 - 0.01])
            cube([2, 3, 6]);
    // 底部兩條支撐肋（讓感測器底部離地，方便放泡棉）
    for (y = [sen_y0 + 3, sen_y0 + sen_d - 5])
        translate([sen_x0 + 4, y, z_sens0 - 0.01])
            cube([sen_l - 8, 2, tol + 0.01]);
    // 內側分隔肋：在左壁與感測器端面之間，分開進氣與出氣
    translate([wall - 0.01, sen_split_y - 0.6, vent_z0 - 2])
        cube([sen_wall_gap - 0.2 + 0.01, 1.2, vent_z1 - vent_z0 + 4]);
}

module divider_fin() {
    // 左壁外側鰭片，避免出氣直接被進氣吸回
    translate([-divider_fin, sen_split_y - 0.8, vent_z0 - 1])
        cube([divider_fin + 0.01, 1.6, vent_z1 - vent_z0 + 2]);
}

module body() {
    difference() {
        union() {
            difference() {
                xz_prism(outer_w, outer_h, corner_r, outer_d, 0);
                inner_cavity();
            }
            partition();
            screw_bosses();
            board_frame();
            sensor_cradle();
            divider_fin();
        }
        screen_window();
        usb_cutout();
        sensor_vents();
        if (top_vents) top_vents();
    }
}

// ---------------------------------------------------------------------
//  Back cover
// ---------------------------------------------------------------------
module back_vents() {
    vz = [
        [z_elec0 + 4,  z_elec0 + 14],           // 低處進氣
        [outer_h - wall - 16, outer_h - wall - 6] // 高處排氣
    ];
    for (r = vz) {
        n = floor((r[1] - r[0] - slot_w) / slot_pitch) + 1;
        for (i = [0 : n - 1])
            translate([board_cx - board_w/2 + 8, outer_d - 1, r[0] + i*slot_pitch])
                cube([board_w - 16, back_t + 2, slot_w]);
    }
}

module back_cover() {
    lip = 1.2; lip_d = 2.0;
    difference() {
        union() {
            xz_prism(outer_w, outer_h, corner_r, back_t, outer_d);
            // 定位唇：插入殼體內側
            difference() {
                translate([wall + tol, 0, wall + tol])
                    xz_prism(inner_w - 2*tol, outer_h - 2*wall - 2*tol,
                             max(corner_r - wall - tol, 0.5), lip_d + 0.01,
                             outer_d - lip_d);
                translate([wall + tol + lip, 0, wall + tol + lip])
                    xz_prism(inner_w - 2*tol - 2*lip,
                             outer_h - 2*wall - 2*tol - 2*lip,
                             max(corner_r - wall - tol - lip, 0.5), lip_d + 1,
                             outer_d - lip_d - 0.5);
                // 讓開螺絲柱
                for (p = screw_pts)
                    y_cyl(p[0], p[1], boss_d + 2*tol + 1, outer_d - lip_d - 1, lip_d + 2);
            }
            // 主板壓柱
            for (p = post_pts) {
                y0 = board_y0 + board_stack + post_gap;
                y_cyl(p[0], p[1], 4, y0, outer_d - y0 + 0.01);
            }
            // 感測器壓片
            sy0 = sen_y0 + sen_d + tol;
            translate([sen_x0 + sen_l/2 - 10, sy0, sen_z0 + sen_h/2 - 4])
                cube([20, outer_d - sy0 + 0.01, 8]);
        }
        // 螺絲孔 + 沉頭
        for (p = screw_pts) {
            y_cyl(p[0], p[1], screw_clear, outer_d - 1, back_t + 2);
            translate([p[0], outer_d + back_t + 0.01, p[1]]) rotate([90, 0, 0])
                cylinder(d1 = screw_head, d2 = screw_clear, h = (screw_head - screw_clear)/2);
        }
        if (back_vents) back_vents();
    }
}

// ---------------------------------------------------------------------
//  Base（傾斜底座）
// ---------------------------------------------------------------------
module base_transform() {
    translate([0, 0, base_h + (total_d + tol) * sin(base_tilt)])
        rotate([-base_tilt, 0, 0]) children();
}

module base() {
    m = base_margin;
    intersection() {
        translate([-base_margin - 1, -base_margin - 1, 0])
            cube([outer_w + 2*base_margin + 2, total_d + 2*base_margin + 2, base_h + base_pocket + total_d]);
        base_transform() difference() {
            translate([-m, -m, -60])
                linear_extrude(60 + base_pocket)
                    rrect2d(outer_w + 2*m, total_d + 2*m, m + 2);
            // 外殼插槽（貼合外殼圓角）
            translate([-tol, 0, -tol])
                xz_prism(outer_w + 2*tol, outer_h + 2*tol, corner_r + tol,
                         total_d + 2*tol, -tol);
        }
    }
}

// ---------------------------------------------------------------------
//  示意用元件
// ---------------------------------------------------------------------
module board_dummy() {
    color("DimGray") translate([board_x0, board_y0, board_z0])
        cube([board_w, board_stack, board_h]);
    color("DeepSkyBlue")
        translate([board_cx + view_off_x - view_w/2, board_y0 - 0.05,
                   z_board_c + view_off_z - view_h/2])
            cube([view_w, 0.1, view_h]);
}

module sensor_dummy() {
    color("WhiteSmoke") translate([sen_x0, sen_y0, sen_z0])
        cube([sen_l, sen_d, sen_h]);
}

module assembly(explode = 0, with_base = true) {
    module case_parts() {
        color("Ivory") body();
        color("Tan") translate([0, explode, 0]) back_cover();
        board_dummy();
        sensor_dummy();
    }
    if (with_base) {
        color("BurlyWood") base();
        base_transform() translate([0, 0, explode/2]) case_parts();
    } else {
        case_parts();
    }
}
