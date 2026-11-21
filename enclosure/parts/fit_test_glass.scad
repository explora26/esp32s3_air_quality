// 玻璃密合度測試框：只取主殼體最前面 fit_depth mm（正面開口、玻璃圓角、承台）
// 列印方向：正面朝下（與主殼體相同），約 20 分鐘
// 測試項目：
//   1. 玻璃放進開口：四周間隙是否均勻、不會卡死也不會晃（間隙 = tol，預設單邊 0.3 mm）
//   2. 玻璃落在承台上（先不貼膠）：玻璃正面與框正面是否齊平；
//      貼上 0.2 mm 雙面膠後應剛好齊平（承台深度 = glass_t + tape_t）
//   3. 承台是否頂到玻璃後面的 LCD 面板（若頂到，玻璃會凸出 → 把 ledge_w 改小）
include <../vindstyrka_case.scad>
fit_depth = 4;
rotate([90, 0, 0])
    intersection() {
        body();
        translate([-1, -1, -1]) cube([outer_w + 2, fit_depth + 1, outer_h + 2]);
    }
