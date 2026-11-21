# CLAUDE.md

## 語言

- 所有回覆、說明、提問一律使用**繁體中文**（台灣用語）。
- 專案文件（README、docs/、enclosure/README.md）與程式碼註解也使用繁體中文。
- git commit 訊息維持英文。

## 專案概要

仿 IKEA VINDSTYRKA 的空氣品質監測器：Waveshare ESP32-S3-Touch-LCD-2.8B + Sensirion SEN63C，
3D 列印外殼以 OpenSCAD 參數化設計（`enclosure/`），韌體為 Zephyr RTOS + LVGL（另行開發）。

- 尺寸參數集中在 `enclosure/params.scad`；修改後執行 `make -C enclosure` 重新匯出 STL / PNG。
- 接線、I²C 位址、連接線規格見 `docs/hardware.md`；韌體規格見 `docs/firmware-spec.md`。
