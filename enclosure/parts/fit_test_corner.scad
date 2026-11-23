// 玻璃圓角比對片：三個角落小片，開口圓角分別對應玻璃 R2.0 / R2.5 / R3.0
// 外緣的小缺口數量 = 第幾片（1 個缺口 = R2.0、2 個 = R2.5、3 個 = R3.0）
// 列印方向：正面朝下（與主殼體相同），每片約 3 分鐘。把玻璃角放進去，選角落最密合、沒有縫的那片，
// 再把該值填入 params.scad 的 glass_r。
include <../vindstyrka_case.scad>

test_r  = [2.0, 2.5, 3.0];
piece   = 16;      // 角落片大小
depth   = y_ledge0 + ledge_t;   // 含承台

module corner_piece(r, idx) {
    difference() {
        // 外框角落（與正式外殼相同的外圓角）
        intersection() {
            linear_extrude(depth) rrect2d(outer_w, outer_h, corner_r);
            cube([piece, piece, depth]);
        }
        // 玻璃開口（含公差）
        translate([wall, wall, -1]) linear_extrude(y_ledge0 + 1)
            rrect2d(board_w + 2*glass_tol, board_h + 2*glass_tol, r + glass_tol);
        // 承台開口
        translate([wall + glass_tol + ledge_w_x, wall + glass_tol + ledge_w, -1]) linear_extrude(depth + 2)
            rrect2d(board_w - 2*ledge_w_x, board_h - 2*ledge_w, 0.5);
        // 辨識缺口（外緣）
        for (i = [0 : idx]) translate([corner_r + 3 + i*2.5, -0.01, depth - 1]) cube([1.2, 0.8, 1.01]);
    }
}

for (i = [0 : len(test_r) - 1])
    translate([i*(piece + 4), 0, 0]) corner_piece(test_r[i], i);
