# ESP32-S3 Air Quality Monitor

仿 IKEA VINDSTYRKA 的桌上型空氣品質監測器：

- **Waveshare ESP32-S3-Touch-LCD-2.8B** — 主控 + 2.8" 觸控螢幕
- **Sensirion SEN63C** — PM1.0 / 2.5 / 4.0 / 10、CO₂、溫度、濕度
- **3D 列印外殼** — OpenSCAD 參數化設計，iPad 式平貼螢幕、緊貼邊框（約 57 × 41 × 76 mm），感測器在電路板背後，以隔熱夾層隔開
- **韌體** — Zephyr RTOS + LVGL，MQTT 上報 Home Assistant（另行開發）

![assembly](enclosure/png/assembly.png)

## 目錄

| 路徑 | 內容 |
|---|---|
| [`enclosure/`](enclosure/) | 外殼 OpenSCAD 原始檔、開發板模型、STL、預覽圖、列印與組裝說明 |
| [`docs/hardware.md`](docs/hardware.md) | 接線、I²C 規劃、電源與熱設計注意事項 |
| [`docs/firmware-spec.md`](docs/firmware-spec.md) | 韌體規格：資料取樣、UI 頁面、空品分級、MQTT / HA discovery |

## 快速開始

1. 實測板子與感測器尺寸，修改 [`enclosure/params.scad`](enclosure/params.scad) 中標 `[MEASURE]` 的參數。
2. `make -C enclosure` 匯出 STL 並列印（PETG / ASA）。
3. 依 [`docs/hardware.md`](docs/hardware.md) 接線（SEN63C 0x6B 直接接板上 I²C：J7 pin 17 SCL / pin 19 SDA；IMU 在 0x6A，不衝突）。
4. 燒錄韌體（見 `firmware/`，開發中）。

## 狀態

- [x] 外殼參數化模型（預設尺寸待實機驗證）
- [x] 硬體與韌體規格文件
- [ ] 確認 SEN63C 使用的 GPIO（`docs/hardware.md` TODO）
- [ ] Zephyr + LVGL 韌體
