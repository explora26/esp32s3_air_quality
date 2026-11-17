// 剖面預覽：沿中心線切開，看前後疊層（螢幕 / PCB / 夾層 / 感測器 / 背蓋）
include <vindstyrka_case.scad>
cut_x = outer_w/2;
intersection() {
    assembly(with_base = false);
    translate([-1, -50, -50]) cube([cut_x + 1, 200, 200]);
}
