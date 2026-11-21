# 韌體規格（給韌體開發 session）

目標平台：**Zephyr RTOS + LVGL**，Waveshare ESP32-S3-Touch-LCD-2.8B + Sensirion SEN63C。
硬體腳位與 I²C 規劃見 [hardware.md](hardware.md)。

## 1. 感測器

| 項目 | 說明 |
|---|---|
| 介面 | 獨立 I²C 匯流排 I2C1：SCL GPIO43、SDA GPIO44，100 kHz，位址 0x6B；console 改用 USB Serial/JTAG（全部位址見 [hardware.md](hardware.md#i²c-匯流排規劃--注意位址衝突)） |
| 開機自檢 | 掃描兩組 I²C，比對預期位址（I2C0 GPIO7/15：TCA9554 0x20、PCF85063 0x51、QMI8658 0x6B、觸控；I2C1：SEN63C 0x6B）；缺少時記錄 log 並在 UI 顯示 |
| 啟動 | 上電後 `start_continuous_measurement`，等待 data-ready |
| 取樣 | 每 1 s 讀一次 `read_measured_values`（PM1.0/2.5/4.0/10、RH、T、CO₂） |
| 暖機 | PM 開機約 30 s 後穩定，CO₂ 需要更久；暖機期間 UI 顯示「暖機中」 |
| 溫度補償 | 設定頁可調 offset（預設 −2.0 °C，實機校正後修改），透過 SEN6x 的溫度補償指令寫入 |
| 錯誤處理 | 連續 5 次 I²C 失敗 → 重新初始化；`read_device_status` 回報風扇/雷射錯誤時於 UI 顯示警示 |
| 風扇清潔 | SEN6x 已取消自動清潔（sheath-flow 設計不需要）；設定頁提供手動「Start Fan Cleaning」按鈕即可 |
| 高濕 creep | RH 長時間 > 90% 後，可呼叫「Activate SHT Heater」（200 mW、1 s）消除濕度偏移 |

建議的資料結構：

```c
struct airq_sample {
    int64_t  ts_ms;
    float    pm1p0, pm2p5, pm4p0, pm10;  /* µg/m³ */
    float    rh;                         /* %     */
    float    temp_c;                     /* °C    */
    uint16_t co2_ppm;                    /* ppm   */
    bool     valid;
};
```

## 2. 歷史資料

- 每 1 分鐘取該分鐘平均值存入 PSRAM ring buffer。
- 保留 24 h = **1440 點 / 每項**（7 項 × 1440 × 4 B ≈ 40 KB）。
- 趨勢箭頭：比較最近 5 分鐘平均與 15 分鐘前的 5 分鐘平均，差異 > 10% 顯示 ↑ / ↓，否則 →。

## 3. UI（480 × 640 直向 [VERIFY 解析度]，LVGL）

左右滑動切換頁面（`lv_tileview`）：

1. **主畫面**（類 VINDSTYRKA）
   - 中央大數字：PM2.5（µg/m³）+ 趨勢箭頭
   - 外圈或背景色環依空品等級變色（綠/黃/紅）
   - 下方小字：CO₂、溫度、濕度
   - 點擊主數字可切換主顯示項（PM2.5 ↔ CO₂）
2. **細節頁**：全部 7 項數值的列表，各附等級色點
3. **趨勢圖頁**：`lv_chart` 折線圖，可切換項目（PM2.5 / CO₂ / 溫度 / 濕度）與時間範圍（1 h / 24 h）
4. **設定頁**：Wi-Fi、MQTT broker、溫度 offset、螢幕亮度、夜間自動調暗、裝置 ID

## 4. 空品等級門檻

| 等級 | 顏色 | PM2.5 (µg/m³) | CO₂ (ppm) |
|---|---|---|---|
| 良好 | 綠 `#2ECC71` | 0 – 35 | < 1000 |
| 普通 | 黃 `#F1C40F` | 36 – 85 | 1000 – 1500 |
| 不良 | 紅 `#E74C3C` | > 85 | > 1500 |

PM2.5 門檻沿用 VINDSTYRKA 的分級，可在韌體中以常數表調整。

## 5. Home Assistant（MQTT）

- 連線：Wi-Fi STA，MQTT 3.1.1，設定由設定頁輸入並存於 NVS（Zephyr settings subsystem）。
- `<id>`：預設為 `airq_` + MAC 末 6 碼。
- **Discovery**（retain，連線時發布一次）：
  `homeassistant/sensor/<id>/<metric>/config`

  ```json
  {
    "name": "PM2.5",
    "unique_id": "<id>_pm25",
    "state_topic": "airq/<id>/state",
    "value_template": "{{ value_json.pm25 }}",
    "unit_of_measurement": "µg/m³",
    "device_class": "pm25",
    "state_class": "measurement",
    "availability_topic": "airq/<id>/status",
    "device": { "identifiers": ["<id>"], "name": "Air Quality Monitor",
                "model": "ESP32-S3 + SEN63C", "manufacturer": "DIY" }
  }
  ```

  | metric | JSON key | unit | device_class |
  |---|---|---|---|
  | pm1 | `pm1` | µg/m³ | pm1 |
  | pm25 | `pm25` | µg/m³ | pm25 |
  | pm4 | `pm4` | µg/m³ | — |
  | pm10 | `pm10` | µg/m³ | pm10 |
  | co2 | `co2` | ppm | carbon_dioxide |
  | temperature | `temp` | °C | temperature |
  | humidity | `rh` | % | humidity |

- **State**：每 30 s 發布 `airq/<id>/state`（取 30 s 平均）

  ```json
  {"pm1":3.1,"pm25":5.2,"pm4":6.0,"pm10":6.4,"co2":612,"temp":24.3,"rh":51.2}
  ```

- **Availability**：`airq/<id>/status`，LWT = `offline`，連線後發布 `online`（retain）。
- 斷線時本機 UI 照常運作，背景以指數退避重連。
