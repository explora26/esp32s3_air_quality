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
| M2.5 × 6 mm 平頭機械螺絲 ×4 | 背蓋固定（直接攻牙進螺絲柱，咬合約 4 mm） |
| M2 × 8 mm 機械螺絲 ×4 | 夾層鎖到 PCB 背面的 M2 銅柱（咬合約 3.7 mm） |
| M2 × 8 mm 自攻螺絲 ×4 | 夾層鎖到外殼側壁內側的螺絲柱 |
| SEN63C 連接線（JST GH 6P ↔ 杜邦 1x4 母頭，約 10 cm） | 見下方「SEN63C 連接線」 |
| 1x4 2.54 mm 公排針 | 插在 J7 pin 17–23，給杜邦母頭插 |
| 1.5 mm 泡棉或 TPU 密封墊 | 感測器進/出氣面密封（`enclosure/parts/gasket.scad`） |
| 1 mm 泡棉 | 感測器與夾層之間減振、夾層穿線孔密封 |
| 0.2 mm 雙面膠（3M VHB 等） | 觸控玻璃背面黑邊黏在外殼承台上（iPad 式平貼） |
| 90° 彎頭 USB-C 線 | 從底部出線，配合底座空腔 |

## SEN63C 腳位（JST GHR-06V-S）[VERIFY]

| Pin | 訊號 | 接到 |
|---|---|---|
| 1 | VDD (3.3 V) | J7 pin 21 / 22（3V3） |
| 2 | GND | J7 pin 23 / 24（GND） |
| 3 | SDA | J7 pin 19（GPIO15，板上 I²C SDA） |
| 4 | SCL | J7 pin 17（GPIO7，板上 I²C SCL） |
| 5 | NC / DNC | 不接 |
| 6 | NC / DNC | 不接 |

- I²C 位址：**0x6B**
- I²C 速度：100 kHz（標準模式）
- 板上 I²C 已有 R34/R35 10 kΩ 上拉，**不需另加**。
- SEN63C 只支援 100 kHz，整組匯流排（含觸控）都要設成 100 kHz [VERIFY SEN6x datasheet]。
- 供電：3.3 V。風扇與 CO₂ 量測運作時會有約百 mA 等級的電流峰值 [VERIFY datasheet]，
  請確認板上 3.3 V LDO 的餘量（背光 + Wi-Fi 峰值 + 感測器）。若遇到重置或 Wi-Fi 斷線，
  在感測器 VDD 端靠近接頭並聯 47–100 µF 電容。

## SEN63C 連接線

一端 **JST GH 1.25 mm 6P**（插感測器），另一端 **1x4 杜邦 2.54 mm 母頭**，
插在 J7 排母上的 **1x4 2.54 mm 公排針**（公排針插進 J7 pin 17 / 19 / 21 / 23 這一排）。

| JST GH 6P（SEN63C） | 訊號 | 杜邦 1x4 位置 | J7 腳位 | 絲印 |
|---|---|---|---|---|
| 4 | SCL | 1 | pin 17（GPIO7） | SCL |
| 3 | SDA | 2 | pin 19（GPIO15） | SDA |
| 1 | VDD 3.3 V | 3 | pin 21 | 3V3 |
| 2 | GND | 4 | pin 23 | G |
| 5、6 | — | 不接 | — | — |

- JST GH 腳位依 SEN6x datasheet 確認後再壓線 [VERIFY]；J7 這四腳在同一排（板子背面、靠 PCB 上緣那一端），
  絲印由上而下是 `G 3V3 SDA SCL`（pin 23 → 17），杜邦頭插反會把 3V3 接到 SCL，插之前對照絲印。
- 建議線長 **10 cm**：從排母（感測器左上方）往下沿感測器左側，接到感測器左側走線槽的連接器。
- 外殼空間：排母 4.0 + 公排針塑膠 2.5 + 杜邦外殼約 14 mm，出線處在離外殼正面約 27.4 mm，
  背蓋內面在 39.5 mm，有約 7 mm 可以彎線；夾層的穿線槽（6 × 32 mm）正對排母，杜邦頭直接穿過。
- 穿線後用泡棉把穿線槽剩下的空隙塞住。

## I²C 匯流排與位址

依 Waveshare 原理圖（ESP32-S3-Touch-LCD-2.8B schematic）：板上**只有一組 I²C**，
SCL = **GPIO7**、SDA = **GPIO15**（R34/R35 10 kΩ 上拉），觸控、IMU、RTC、IO 擴充、
SH1.0 I²C 連接器（J10）與排母 J7 pin 17/19 全部共用這一組。

| 裝置 | 功能 | 7-bit 位址 | 依據 |
|---|---|---|---|
| TCA9554 (U4) | IO 擴充 | **0x20** | A0（R36 0Ω）/ A1 / A2 皆接 GND |
| PCF85063 (U7) | RTC | **0x51** | 固定位址 |
| QMI8658C (U6) | 6 軸 IMU | **0x6A** | SDO/SA0 接 GND；QMI8658C datasheet §12.2：SA0 浮接或接低 = 0x6A，SA0 上拉 = 0x6B |
| 觸控 IC（面板 FPC 上，J5） | 觸控 | 0x5D 或 0x14（GT911 時） | 觸控 IC 不在原理圖上；INT 有 10 kΩ 上拉，實際位址取決於驅動的重置時序 [VERIFY] |
| **SEN63C** | 空品感測器（外接） | **0x6B** | 固定位址 |

**沒有位址衝突**：SEN63C（0x6B）直接接在板上的 I²C，即排母 J7 pin 17（SCL / GPIO7）、pin 19（SDA / GPIO15）。
感測器線長約 10 cm，遠低於 Sensirion 建議的 0.5 m 上限。

TCA9554 擴充腳（EXIO）用途：P0 LCD_RST、P1 TP_RST、P2 LCD_CS、P3 SD_CS、P4 IMU_INT1、P5 IMU_INT2、P6 RTC_INT、P7 Buzzer。

> 備選：若共用匯流排時觸控出現干擾，可把 SEN63C 改接獨立的 I2C1（SCL GPIO43 / SDA GPIO44，J7 pin 18 / 20）。
> 這兩腳原本是 UART0，改用後 console 要改走 USB Serial/JTAG，且需自行加 4.7 kΩ 上拉。
> 其他外露腳位不適用：GPIO0（BOOT 鍵）、GPIO16（觸控 INT）、GPIO19/20（USB）、GPIO33–37（Octal PSRAM）。

**確認方式**：Zephyr 開啟 `CONFIG_I2C_SHELL=y`，在 shell 執行 `i2c scan`，
應看到 0x20（TCA9554）、0x51（RTC）、0x6A（IMU）、0x6B（SEN63C）與觸控位址。

## 開發板上可用的接點（依 Waveshare 尺寸圖）

- 背面 **2x12 排母 J7**（實測高 4.0 mm，正面看位於左側）。腳位（原理圖）：
  1/2 USB_5V、3 VCC、4 BAT、5/6 GND、7 USB D−（IO19）、9 USB D+（IO20）、11 GPIO0、13 GPIO4、15 GPIO16、
  17 SCL（IO7）、19 SDA（IO15）、8/10/12/14/16 GPIO33–37、18 TXD（IO43）、20 RXD（IO44）、21/22 3V3、23/24 GND。
- 底邊 **SH1.0 4P I²C 連接器**（`GND 3V3 SDA SCL`）與 **UART 連接器**：開口朝下，
  與殼壁只有約 2.6 mm 間隙，插頭放不進去，**外殼內不使用**。
- PCB 背面最高的是四個 M2 銅柱（實測 4.2 mm），外殼以此計算；夾層直接鎖在銅柱上。
- SEN63C 線材：J7 插一排 1x4 公排針，再插杜邦 1x4 母頭（見「SEN63C 連接線」）。夾層在排母正後方開了穿線槽，杜邦頭會穿過夾層，
  伸進感測器左側的空間，不需要焊線。
- 側邊 RESET / BOOT 按鍵與電源開關在正面看的**右側**，外殼右側壁有 RESET / BOOT 鍵帽（`enclosure/parts/button_cap.scad`）
  與電源開關撥桿套（`enclosure/parts/switch_slider.scad`）。
- microSD 卡槽在 PCB **正面**（朝螢幕那面）、開口朝右側邊，位於 BOOT 與電源開關之間
  （開口中心距 PCB 下緣約 28.5 mm [VERIFY]），外殼 SD 區側壁往內加厚到貼近 PCB 邊緣，外側凹槽深 3.25 mm、底部開卡片插槽，卡片端面只在凹槽底下 0.3 mm。
  - 尺寸圖的 49.85 / 40.00 是按鍵**下緣**、15.53 是開關本體**上緣**；鍵帽與撥桿套以照片推得的中心定位：
    RESET 52.5、BOOT 43.4、開關撥桿 10.5（OFF，往上 2 mm 為 ON），皆從 PCB 下緣起算 [VERIFY]。
  - PCB 寬 47.8 mm（實測）；右緣（正面看）在上下兩個銅柱之間內縮 1.2 mm（實測），側按鍵、開關、SD 卡槽都裝在這段內縮的邊上。
  - [VERIFY] 側按鍵按壓面超出 PCB 內縮邊緣的距離（`btn_face_out`，1.2 mm）、撥桿超出內縮邊緣的距離（`sw_knob_out`，2.0 mm）
    與撥桿行程（`sw_travel`，預設 2 mm）。

## 機構 / 熱設計

- 外殼由前到後：觸控玻璃（與外殼齊平）→ 螢幕/主板 → **隔熱夾層**（雙層牆 + 1.6 mm 封閉空氣層）→ SEN63C → 背蓋。
- 主板背面與夾層之間留有風道，底部進氣、頂部排氣，ESP32 與背光的熱量從頂部排出，不經過感測器艙。
- 依 Sensirion《SEN6x Mechanical Design and Assembly Guidelines》：
  - 進氣口（圓 + 方，56 mm²）與出氣口（風扇外圈，148 mm²）在連接器對面；外殼讓這一面朝背蓋，
    長邊直立、進氣在下、出氣在上。
  - 進氣、出氣以密封墊彼此隔開，也和殼內隔開；背蓋開孔面積大於感測器開口。
  - 感測器艙側壁開小孔讓內外等壓；感測器不可被隔熱材料包覆。
  - 用夾持 + 泡棉減振降低風扇噪音（風扇 4000 RPM，主要共振約 1 kHz）。
  - 指南建議過溫 < 5 K、感測器放在熱源下方、避免陽光直射與 > 1 m/s 的外部氣流。
  - I²C 線長上限 0.5 m（本設計約 10 cm）。
- 感測器線材從感測器連接器面的走線槽出來，穿過夾層的穿線槽接到排母，槽的空隙要用泡棉塞住，避免電子艙的熱空氣流進感測器艙。
- 即使有夾層，殼內溫度仍會比室溫高一些：韌體需提供溫度 offset（SEN6x 支援溫度補償參數），
  組裝後與參考溫度計比對 1–2 小時校正。
- USB-C 在板子下緣，從殼體底部出線；底座下方有 14 mm 空腔，請使用 **90° 彎頭 USB-C 線**。
