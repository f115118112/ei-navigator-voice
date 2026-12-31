@echo off
chcp 65001 >nul
rem 用「手機也能連」的模式啟動：同一個 Wi-Fi 的手機可以打開這個 App
set "HOST=0.0.0.0"
call "%~dp0啟動.bat"
