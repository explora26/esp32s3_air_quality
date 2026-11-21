// 組裝預覽（F5）。explode = 1 為完整爆炸圖，0–1 之間可看組裝過程。
include <vindstyrka_case.scad>
explode = 0;
assembly(explode = explode, with_base = true);
