// 列印方向：背面（朝感測器那面）朝下，壓柱朝上；空氣層頂面由支撐柱搭橋
include <../vindstyrka_case.scad>
translate([0, 0, y_div1]) rotate([-90, 0, 0]) divider();
