# 3D 列印外殼（OpenSCAD 參數化）

直立塔式外殼，正面上方為 2.8" 觸控螢幕，下方為獨立的 SEN63C 感測器艙。
預設外形約 **73 × 32 × 109 mm**（寬 × 深 × 高，不含底座）。

| 正面 | 背面 | 爆炸圖 |
|---|---|---|
| ![](png/assembly.png) | ![](png/assembly_back.png) | ![](png/assembly_exploded.png) |

## 檔案

| 檔案 | 說明 |
|---|---|
| `params.scad` | **所有尺寸參數**。標 `[MEASURE]` 的請實測後修改 |
| `vindstyrka_case.scad` | 零件 module 定義 |
| `parts/body.scad` | 主殼體（已轉成列印方向） |
| `parts/back_cover.scad` | 背蓋（已轉成列印方向） |
| `parts/base.scad` | 傾斜底座（可選） |
| `assembly.scad` | 組裝預覽；`-D explode=40` 看爆炸圖 |
| `stl/` | 以預設參數匯出的 STL |

## 匯出

```bash
make        # stl/*.stl + png/*.png（無螢幕環境會自動用 xvfb-run）
```

```bash
make stl    # 只匯出 STL
```

需要 OpenSCAD 2021.01 以上。

## 列印前必做：實測尺寸

用游標卡尺量以下數值並修改 `params.scad`：

1. `board_w` / `board_h` / `board_stack` — 模組外形與總厚度（玻璃正面到背面最高零件）
2. `view_w` / `view_h` / `view_off_x` / `view_off_z` — LCD 可視區大小與偏移
3. `usb_side` / `usb_pos` / `usb_depth` — USB-C 在哪一邊、位置、距玻璃正面深度
4. `sen_l` / `sen_d` / `sen_h` / `sen_port_split` — SEN63C 外形與進/出氣口分界

建議先只印正面一小片（在 OpenSCAD 裡把 `body()` 和一個薄方塊做 `intersection`）試配螢幕窗。

## 列印設定

| 零件 | 方向 | 支撐 | 備註 |
|---|---|---|---|
| body | 正面朝下 | 不需要 | 螢幕窗斜角 45°；USB 孔為小跨橋 |
| back_cover | 外側面朝下 | 不需要 | |
| base | 底面朝下 | 不需要 | |

- 材料：**PETG 或 ASA**（電子艙會溫熱，PLA 長期可能變形）；層高 0.2 mm，壁 3 圈，填充 20%。
- 若要「布面網格」的 VINDSTYRKA 質感，可在正面下半部貼上薄布或改用 fuzzy skin。

## 組裝

1. SEN63C 接好 JST-GH 線，端面貼 1 mm 泡棉（中間割開，對應分隔肋），從背面放入感測器艙，
   端面頂住左側壁通風槽。
2. 線材穿過隔板右後方的孔，孔用泡棉塞住。
3. 主板從背面放入，玻璃面貼齊正面板內側，由定位框對位；USB-C 對齊側邊開孔。
4. 接上 SEN63C 線（見 [../docs/hardware.md](../docs/hardware.md)）。
5. 蓋上背蓋：四根壓柱壓住主板，壓片頂住感測器；鎖上 4 顆 M2.5 × 8 mm 自攻螺絲。
6. 放到底座上（可加一點膠或雙面膠固定）。
