# 硬體：接線與注意事項

> ⚠️ 標記 **[VERIFY]** 的項目是依公開規格整理、尚未在實機上確認的內容。
> 接線前請對照 Waveshare 原理圖與 Sensirion SEN6x datasheet。

## 元件

| 元件 | 說明 |
|---|---|
| Waveshare ESP32-S3-Touch-LCD-2.8B | ESP32-S3（Wi-Fi/BLE、PSRAM），2.8" 觸控 LCD |
| Sensirion SEN63C | PM1.0 / PM2.5 / PM4.0 / PM10、CO₂、溫度、濕度，I²C 介面 |
| JST GH 1.25 mm 6-pin 線（SEN6x 原廠線或相容線） | SEN63C 連接線 |
| 4.7 kΩ 電阻 ×2（視需要） | I²C pull-up |
| M2.5 × 6 mm 自攻螺絲 ×4 | 背蓋固定 |
| 1.5 mm 泡棉 / 矽膠墊 | 感測器端面密封、夾層穿線孔密封 |
| 90° 彎頭 USB-C 線 | 從底部出線，配合底座空腔 |

## SEN63C 腳位（JST GHR-06V-S）[VERIFY]

| Pin | 訊號 | 接到 |
|---|---|---|
| 1 | VDD (3.3 V) | 板子 3V3 |
| 2 | GND | 板子 GND |
| 3 | SDA | 第二組 I²C 的 SDA（見下方） |
| 4 | SCL | 第二組 I²C 的 SCL |
| 5 | NC / DNC | 不接 |
| 6 | NC / DNC | 不接 |

- I²C 位址：**0x6B**
- I²C 速度：100 kHz（標準模式）
- SEN6x 本身沒有 I²C pull-up，匯流排上必須有（板上 I²C 排針若已有 pull-up 則不需外加）。
- 供電：3.3 V。風扇與 CO₂ 量測運作時會有約百 mA 等級的電流峰值 [VERIFY datasheet]，
  請確認板上 3.3 V LDO 的餘量（背光 + Wi-Fi 峰值 + 感測器）。若遇到重置或 Wi-Fi 斷線，
  在感測器 VDD 端靠近接頭並聯 47–100 µF 電容。

## I²C 匯流排規劃 — 注意位址衝突

板上已有數個 I²C 裝置（觸控、IO expander、RTC、IMU 等）。
**板上 IMU QMI8658 的常見位址也是 0x6B**，會與 SEN63C 衝突。[VERIFY 板子原理圖上 QMI8658 的 SA0 接法]

建議做法：**SEN63C 使用獨立的 I²C 匯流排**（ESP32-S3 有兩個 I²C controller）。

| 匯流排 | 用途 | SDA | SCL |
|---|---|---|---|
| I2C0 | 板上裝置（觸控、expander、RTC、IMU…） | 依原理圖 | 依原理圖 |
| I2C1 | SEN63C | `GPIO__` **TODO** | `GPIO__` **TODO** |

> TODO：從板子外露的 GPIO 排針 / I²C 連接器中，挑兩個**未被 LCD (RGB/SPI)、觸控、SD、音訊、
> PSRAM（GPIO 33–37 在 Octal PSRAM 機種不可用）、USB (GPIO 19/20)、strapping pin (GPIO 0/3/45/46)**
> 佔用的腳位填入上表，並同步更新 Zephyr devicetree overlay。

若確認 QMI8658 位址不是 0x6B（或不使用 IMU 並可把它停用），也可以直接掛在板上的 I²C 連接器上，
但仍建議分開，以免 SEN63C 的長線影響觸控的 I²C 穩定性。

## 機構 / 熱設計

- 外殼由前到後：正面板 → 螢幕/主板 → **隔熱夾層**（雙層牆 + 1.6 mm 封閉空氣層）→ SEN63C → 背蓋。
- 主板背面與夾層之間留有風道，底部進氣、頂部排氣，ESP32 與背光的熱量從頂部排出，不經過感測器艙。
- SEN63C 直立擺放，進/出氣端面朝下，對準殼體底部的兩組通風槽，外側有鰭片分隔進氣與出氣。
  **[VERIFY] 依 SEN6x datasheet 確認進氣與出氣口在端面上的位置**，再調整
  `enclosure/params.scad` 的 `sen_port_split`。
- 感測器線材從感測器上方穿過夾層的穿線孔接到主板，孔要用泡棉塞住，避免熱空氣流進感測器艙。
- 即使有夾層，殼內溫度仍會比室溫高一些：韌體需提供溫度 offset（SEN6x 支援溫度補償參數），
  組裝後與參考溫度計比對 1–2 小時校正。
- USB-C 在板子下緣，從殼體底部出線；底座下方有 14 mm 空腔，請使用 **90° 彎頭 USB-C 線**。
