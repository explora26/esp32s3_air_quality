// 測試件組裝預覽：側邊 / 底部測試框 + 開發板 + RESET/BOOT 鍵帽 + 電源開關撥桿套
// （組裝位置，不是列印方向）
include <vindstyrka_case.scad>
fit_depth = 14;
explode_side = 0;   // > 0：鍵帽與撥桿套往外拉開檢視

color("WhiteSmoke") render() intersection() {
    body(with_divider_bosses = false);
    translate([-1, -1, -1]) cube([outer_w + 2, fit_depth + 1, outer_h + 2]);
}
board_in_case();
translate([explode_side, 0, 0]) {
    color("DarkOrange") button_caps_in_case();
    color("DarkOrange") switch_slider_in_case();
}
