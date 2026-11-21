// 側邊 / 底部開孔測試框：主殼體最前面 fit_depth mm（不含夾層螺絲柱，免支撐）
// 包含：玻璃開口與承台、RESET / BOOT 鍵帽孔、microSD 卡窗、電源開關滑槽、底部 USB-C 孔與散熱槽
// 列印方向：正面朝下（與主殼體相同）
// 測試：主板從正面放入 → 確認 USB-C 線插得進去、鍵帽能按到按鍵、撥桿套能撥動開關、SD 卡能插拔
include <../vindstyrka_case.scad>
fit_depth = 14;    // 含底部 USB-C 凹槽薄壁（到 y ≈ 13.3）
rotate([90, 0, 0])
    intersection() {
        body(with_divider_bosses = false);
        translate([-1, -1, -1]) cube([outer_w + 2, fit_depth + 1, outer_h + 2]);
    }
