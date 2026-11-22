// =====================================================================
//  params.scad — 所有可調尺寸集中於此（單位：mm）
//
//  開發板尺寸來自 Waveshare 官方尺寸圖；SEN6x 來自 Sensirion STEP 模型。
//  標記 [MEASURE] 的是尺寸圖 / STEP 沒有提供、仍需實測的值。
//
//  座標系（組裝狀態）：X = 寬（正面看左→右）、Y = 深（正面 y=0 往後）、Z = 高（底 z=0）
//  佈局（由前到後）：正面板 → 螢幕 / 主板 → 隔熱夾層 → SEN63C（開口朝後）→ 背蓋
// =====================================================================

$fn = 48;

// ---------- 列印 / 通用 ----------
tol         = 0.30;   // 配合公差（單邊）
wall        = 1.8;    // 側壁厚
corner_r    = 3.0;    // 外圓角（正面看）
front_chamfer = 0.5;  // 正面外緣倒角
screw_d     = 2.1;    // M2.5 機械螺絲直接攻牙導孔（PETG/ASA；若太緊可擴到 2.2）
screw_clear = 2.9;
screw_head  = 5.0;
boss_d      = 5.5;
boss_depth  = 7;

// ---------- Waveshare ESP32-S3-Touch-LCD-2.8B（官方尺寸圖） ----------
board_w   = 52.90;  // 觸控玻璃外形（正面）
board_h   = 71.30;
pcb_w     = 47.80;  // PCB（背面，實測）
// PCB 右緣（正面看）在上下兩個銅柱之間內縮 1.2 mm（實測）；RESET / BOOT / SD / 電源開關都在這段內縮的邊上
pcb_edge_notch   = 1.2;
pcb_edge_notch_z = [6.9, 60.3];   // [MEASURE] 內縮範圍（從 PCB 下緣起算，由照片推得）
pcb_h     = 66.70;
pcb_off_x = (board_w - pcb_w)/2;   // [MEASURE] 尺寸圖看起來 PCB 置中
pcb_off_z = (board_h - pcb_h)/2;   // [MEASURE]
module_t  = 6.9;    // 實測：觸控玻璃正面 → PCB 背面（玻璃 + 螢幕 + 電路板，不含背面元件）
pcb_t     = 1.6;    // 實測
lcd_t     = module_t - pcb_t;   // 觸控玻璃正面 → PCB 正面（= 5.3）
standoff_h = 4.2;   // 實測：PCB 背面四個 M2 銅柱高度
comp_h    = 4.2;    // PCB 背面最高元件：銅柱 4.2（實測）、2x12 排母 J7 4.0（實測）、MX1.25 約 4
// 2x12 排母 J7位置（PCB 座標，正面看）[x, z, 寬, 高]
header_pcb = [3.6, 27.0, 5.1, 31.0];
board_stack = lcd_t + pcb_t + comp_h;

// 可視區 43.20 x 57.60；左右置中，上邊框約 4.6、下邊框約 9.1
view_w     = 43.20;
view_h     = 57.60;
view_off_x = 0.0;
view_off_z = 2.3;   // [MEASURE] 由尺寸圖比例推得（+ 往上）

// ---------- iPad 式平貼安裝 ----------
// 觸控玻璃正面與外殼邊框齊平，玻璃背面邊緣以雙面膠黏在內側的一圈承台上。
glass_t  = 1.4;     // 觸控玻璃厚度（實測）
glass_r  = 2.5;     // 玻璃四角圓角（實測：R2.5 + glass_tol 0.15 測試框密合，定案）
glass_tol = 0.15;   // 玻璃開口單邊公差（實測定案；0.3 太鬆）
tape_t   = 0.2;     // 雙面膠厚度（例如 3M VHB / 背膠 0.2 mm）
ledge_t  = 1.2;     // 承台厚度
ledge_w  = 0.8;     // [MEASURE] 承台寬度 = 玻璃超出 LCD 面板的邊寬（玻璃背面可黏貼的黑邊）
panel_w  = board_w - 2*ledge_w - 2*tol;   // LCD 面板（玻璃後方）需小於承台開口
panel_h  = board_h - 2*ledge_w - 2*tol;

// USB-C（下緣，PCB 背面）。PCB 座標：從正面看 PCB 左下角起算
usb_pcb_x  = pcb_w/2;  // 依尺寸圖底邊：USB-C 在兩個 SH1.0 連接器正中間，與 PCB 中心重合
usb_rec_w  = 8.94;
usb_rec_h  = 3.26;
usb_rec_l  = 7.35;
usb_hole_w = 10.4;  // 母座開孔（含 USB 位置誤差餘量）
usb_hole_h = 3.8;
// USB-C 凹槽：底壁局部往內凹，讓公頭塑膠外殼能伸進去，金屬頭才插得到底
// （原本母座端面距底面 3.85 mm，公頭只伸進 1 mm，只插入約 3.8 mm，插不到底）
usb_pocket       = [13.6, 8.0];  // 凹槽 [寬 X, 前後 Y]（公頭外殼約 12.5 x 7）
usb_pocket_floor = 3.0;          // 凹槽深度（從底面量）：再深會碰到 LCD 模組下緣（z 3.05）
usb_pocket_wall  = 0.8;          // 凹槽在殼內的薄壁

// 右側邊（正面看）側按鍵 / 開關，高度從 PCB 下緣起算。
// 尺寸圖的 49.85 / 40.00 是按鍵「下緣」、15.53 是開關本體「上緣」；
// 以下中心值由尺寸圖照片比例推得 [MEASURE]
btn_reset_z = 52.5;    // RESET 按壓面中心（實物照片以銅柱校正）
btn_boot_z  = 43.4;    // BOOT 按壓面中心（實物照片以銅柱校正）
sw_body_z   = [6.9, 15.53];  // 電源開關本體
sw_knob_z   = 10.5;    // 撥桿中心（OFF 位置；ON 在上方）
sw_travel   = 2.0;     // [MEASURE] 撥桿行程
sw_knob_w   = 1.5;     // [MEASURE] 撥桿寬（Z）
sw_knob_out = 2.0;     // [MEASURE] 撥桿超出 PCB 內縮邊緣的距離（實物照片）
// 電源開關撥桿套（parts/switch_slider.scad）：從殼內放入，叉口夾住撥桿，外露桿可用手指撥
sl_stem       = 2.0;   // 外露桿 Y × Z 斷面（正方形）
sl_protrude   = 1.2;   // 外露桿凸出外殼
sl_plate_t    = 0.7;   // 內側擋片厚（防止掉出）
sl_tine_t     = 0.8;   // 叉口齒厚
sl_reach      = 2.3;   // 叉口與撥桿重疊深度（實測 0.8 撥不到，叉口腳加長 1.5）
sw_body_inset = 0.5;   // [MEASURE] 開關本體側面比 PCB 內縮邊緣再往內（撥桿從本體伸出；依叉口實測推得）
sl_cover      = 0.8;   // 擋片在 ON / OFF 兩端都蓋過滑槽邊緣的量（避免撥到 ON 時從滑槽下方看到內部）
// microSD 卡槽：在 PCB 正面（朝螢幕）、開口朝右側邊，位於 BOOT 與電源開關之間（依使用者照片推算）
sd_z       = 28.5;   // [MEASURE] 開口中心，從 PCB 下緣起算（實物照片以銅柱校正）
sd_slot_w  = 14.0;   // [MEASURE] 卡槽本體寬（Z）
sd_slot_l  = 15.0;   // [MEASURE] 卡槽本體深（往 PCB 內）
sd_slot_t  = 1.8;    // [MEASURE] 卡槽高度（緊貼 PCB 正面）
// 外殼 SD 卡：側壁外側局部凹進去（斜邊凹槽），凹槽底只開卡片大小的插槽
// SD 區側壁往內加厚到貼近 PCB 內縮邊緣，外側凹槽挖到卡片端面前 0.3 mm，卡片插到底後容易推、拿
lcd_back_gap   = 1.8;           // [MEASURE] LCD 模組背面與 PCB 正面之間的空隙（SD 卡槽在此層）
sd_card_out    = 2.75;          // [MEASURE] 卡片插到底時端面超出 PCB 內縮邊緣的距離（照片推得）
sd_slot_hole   = [12.6, 1.8];   // 插槽 [寬 Z, 高 Y]（卡 11 x 0.8）
sd_pocket_w    = 17;            // 凹槽底寬（Z，卡寬 11）
sd_flare       = [1.6, 1.0];    // 外側 1.8 mm 牆厚內的喇叭口：往前 / 往後加寬（Y），讓指尖伸得進去
sd_bump_y      = [3.6, 11.9];   // 加厚區 / 凹槽前後範圍（Y）：前面讓開 LCD 模組，後面到夾層前（指尖要伸得進去，7.0 太窄）
sd_bump_gap    = 0.2;           // 加厚區內側面與 PCB 內縮邊緣的間隙
sd_floor_gap   = 0.3;           // 凹槽底距卡片端面
// RESET / BOOT 鍵帽（parts/button_cap.scad）：從殼內放入，凸緣卡在側壁內側，按桿頂到側按鍵
btn_hole_d     = 3.0;   // 側壁開孔
btn_stem_d     = 2.6;   // 鍵帽外露桿徑
btn_protrude   = 1.2;   // 鍵帽凸出外殼的高度（0.6 實測太短按不到）
btn_flange_d   = 4.4;   // 內側凸緣（防止鍵帽掉出去）
btn_flange_t   = 0.8;
btn_nub_d      = 1.6;   // 內側按桿
btn_pretravel  = 0.0;   // 按桿與按鍵之間的預留間隙（0 = 靜止時剛好碰到按鍵）
btn_nub_extra  = [0, 0.5, 1.0];  // 鍵帽 STL 三組內側按桿加長量（凸緣上 1 / 2 / 3 個缺口），試裝後選按得最順的一組
btn_face_out   = 1.2;   // [MEASURE] 側按鍵按壓面超出 PCB 內縮邊緣的距離（實物照片）
side_y      = 1.75;  // 按鍵中心距 PCB 背面 [MEASURE]

// M2 安裝孔 / 銅柱位置（PCB 座標），夾層以 M2 螺絲鎖進這四個銅柱
mount_holes = [[3.0, 3.5], [pcb_w - 3.0, 3.5], [3.0, pcb_h - 3.5], [pcb_w - 3.0, pcb_h - 3.5]]; // [MEASURE]
post_d   = 4.5;     // 夾層前方墊柱（對準銅柱）
pad_pull_gap = 0.3; // 墊柱比銅柱頂面短 0.3 mm：鎖 M2 螺絲時把主板往後拉，玻璃壓緊在承台上
standoff_d = 3.9;   // 實測：圓形銅柱外徑（夾層墊柱 Ø4.5 蓋住它）
div_screw_clear = 2.4;  // M2 螺絲通孔：夾層以 4 顆 M2 x 8 鎖在銅柱上（咬合約 3.7 mm）
// 夾層固定螺絲柱：在側壁內側、夾層正前方，夾層用 4 顆 M2 x 8 自攻螺絲從背面鎖入
div_boss_inset = 4.3;   // 螺絲柱中心距外殼外側面
div_boss_z_l   = [14, 62];  // 左側：避開銅柱、排母、MX1.25 連接器
// 右側：原本 z 28 的螺絲柱讓給 SD 凹槽，改到右下角（避開銅柱、夾層墊柱、開關撥桿套）
div_boss_pts_r = [[4.2, 4.2], [4.3, 62]];   // [距外殼右側面, z]
div_boss_d     = 5.0;
div_boss_pilot = 1.6;   // M2 自攻導孔

// ---------- 隔熱夾層 ----------
div_gap   = 1.0;
div_skin  = 1.0;
div_air   = 1.6;
div_t     = 2*div_skin + div_air;
div_rib_pitch = 8;
// 夾層穿線槽：對準整條排母，杜邦公頭插上後可穿過夾層，伸進感測器左側的空間
cable_slot_margin = 0.5;   // 槽比排母每邊大出的量

// ---------- Sensirion SEN6x / SEN63C ----------
// 依 Sensirion STEP 模型與《SEN6x Mechanical Design and Assembly Guidelines》：
//   - 進氣口（圓 Ø5 + 方 6x6，合計 56 mm²）與出氣口（風扇外圈，148 mm²）在同一面；
//   - 連接器在對面（背面），旁邊有走線槽讓線從側面出來。
// STEP 座標：X 長 55.2、Y 厚 21.3（y=0 連接器面、y=21.3 進/出氣面）、Z 寬 25.6
// 擺放（指南 Fig.5「側向」放置）：長邊直立，進/出氣面朝背蓋，連接器面朝夾層；
//   進氣口在下、出氣口在上（暖空氣往上排，不會被進氣吸回）。
sen_l = 55.2;
sen_w = 25.6;
sen_t = 21.3;
sen_off_x = 0.0;
sen_rear_gap = 1.0;   // 連接器面與夾層之間：1 mm 泡棉（減振、降噪）
sen_face_gap = 1.5;   // 進/出氣面與背蓋之間：1.5 mm 密封墊（parts/gasket.scad 可用 TPU 列印）
// 背蓋上的感測器托架：座框四角往前延長成 L 形角柱，前後兩端都定位感測器
sen_guide_t         = 1.2;   // 角柱壁厚
sen_guide_leg       = 6;     // L 形每邊長度（左側兩角剛好避開走線槽出線範圍）
sen_guide_front_gap = 2.0;   // 角柱前端距夾層背面
// 進/出氣面特徵（STEP 座標 x, z）
sen_in_round  = [-21.0,  5.25];  // 圓形進氣口中心，Ø5
sen_in_square = [-21.0, -6.5];   // 方形進氣口中心，6 x 6
sen_out_c     = [ 14.5,  0.0];   // 出氣口（風扇外圈）中心，外徑約 19
sen_out_r     = 9.6;
sen_groove_x  = [-16, 4];        // 連接器凹槽 / 側面走線槽範圍（STEP x）
// 背蓋開孔（不得小於感測器開口：進氣 >= 56 mm²、出氣 >= 148 mm²）
in_round_d  = 6.5;
in_square_s = 7.5;
out_d       = 21.0;
out_bars    = 2;     // 出氣孔裝飾橫條數（0 = 全開）；每條 1 mm 寬
sen_stl = "models/sen6x.stl";

back_t = 1.8;

// ---------- 通風 ----------
slot_w      = 1.6;
slot_pitch  = 3.2;
sens_vents  = true;  // 感測器艙側壁小通氣孔：讓感測器內部與外界等壓（指南 Fig.3），也避免悶熱
top_vents   = true;
bottom_vents = true;

// ---------- 底座 ----------
base_tilt   = 8;
base_clear  = 14;    // 底部淨空：90° 彎頭 USB-C
base_floor  = 2;
base_margin = 2.5;
base_pocket = 3;
