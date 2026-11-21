// 右側視圖：RESET / BOOT 鍵帽、microSD 卡孔、電源開關撥桿套
include <vindstyrka_case.scad>
color("Ivory") render() body();
board_in_case();
color("Red") button_caps_in_case();
color("Red") switch_slider_in_case();
