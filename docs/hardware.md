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
| 1.5 mm 泡棉或 TPU 密封墊 | 感測器進/出氣面密封（`enclosure/parts/gasket.scad`） |
| 1 mm 泡棉 | 感測器與夾層之間減振、夾層穿線孔密封 |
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

## 開發板上可用的接點（依 Waveshare 尺寸圖）

- 背面 **2x13 排針**（正面看位於左側）：絲印包含 `SCL / SDA / 3V3 / G` 與多個 GPIO 編號。
  [VERIFY] 依原理圖確認排針上的 SCL/SDA 是否與板上 I²C（含 QMI8658）同一組匯流排；
  若是，SEN63C 請改接排針上其他兩個空閒 GPIO，作為獨立的 I2C1。
- 底邊 **SH1.0 4P I²C 連接器**（`GND 3V3 SDA SCL`）與 **UART 連接器**：開口朝下，
  與殼壁只有約 2.6 mm 間隙，插頭放不進去，**外殼內不使用**。
- 外殼高度以 2x13 排針（約 8.5 mm）計算。不要用杜邦母頭（太高）；
  建議直接把 SEN63C 線焊在排針上，或拆掉排針焊線後把 `comp_h` 改成約 4，外殼可再薄 4.5 mm。
- 側邊 RESET / BOOT 按鍵與電源開關在正面看的**右側**，外殼右側壁有對應的迴紋針孔與撥動槽。

## 機構 / 熱設計

- 外殼由前到後：正面板 → 螢幕/主板 → **隔熱夾層**（雙層牆 + 1.6 mm 封閉空氣層）→ SEN63C → 背蓋。
- 主板背面與夾層之間留有風道，底部進氣、頂部排氣，ESP32 與背光的熱量從頂部排出，不經過感測器艙。
- 依 Sensirion《SEN6x Mechanical Design and Assembly Guidelines》：
  - 進氣口（圓 + 方，56 mm²）與出氣口（風扇外圈，148 mm²）在連接器對面；外殼讓這一面朝背蓋，
    長邊直立、進氣在下、出氣在上。
  - 進氣、出氣以密封墊彼此隔開，也和殼內隔開；背蓋開孔面積大於感測器開口。
  - 感測器艙側壁開小孔讓內外等壓；感測器不可被隔熱材料包覆。
  - 用夾持 + 泡棉減振降低風扇噪音（風扇 4000 RPM，主要共振約 1 kHz）。
  - 指南建議過溫 < 5 K、感測器放在熱源下方、避免陽光直射與 > 1 m/s 的外部氣流。
  - I²C 線長上限 0.5 m（本設計約 10 cm）。
- 感測器線材從感測器連接器面的走線槽出來，穿過夾層的穿線孔接到主板，孔要用泡棉塞住。
- 即使有夾層，殼內溫度仍會比室溫高一些：韌體需提供溫度 offset（SEN6x 支援溫度補償參數），
  組裝後與參考溫度計比對 1–2 小時校正。
- USB-C 在板子下緣，從殼體底部出線；底座下方有 14 mm 空腔，請使用 **90° 彎頭 USB-C 線**。
