@echo off
chcp 65001 >nul
cd /d "%~dp0"

rem ---- 找 Python ----
set "PY="
where py >nul 2>nul && for /f "delims=" %%P in ('py -3 -c "import sys;print(sys.executable)" 2^>nul') do set "PY=%%P"
if not defined PY for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do if exist "%%D\python.exe" set "PY=%%D\python.exe"
if not defined PY for /d %%D in ("%ProgramFiles%\Python3*") do if exist "%%D\python.exe" set "PY=%%D\python.exe"
if not defined PY (
  echo 找不到 Python。請到 https://www.python.org 下載安裝，安裝時記得勾選「Add python.exe to PATH」。
  pause
  exit /b
)

rem ---- 第一次使用：建立 .env ----
if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo 已幫你建立 .env 設定檔，接下來會用記事本打開。
  echo 請把「請貼上你的金鑰」換成 Google AI Studio 的金鑰，存檔後關掉記事本。
  pause
  notepad ".env"
)

rem ---- 第一次使用：建立虛擬環境並安裝套件 ----
if not exist ".venv\Scripts\python.exe" (
  echo 第一次啟動，正在安裝需要的套件，大約 1 分鐘…
  "%PY%" -m venv .venv
  if errorlevel 1 ( echo 建立虛擬環境失敗。 & pause & exit /b )
)
".venv\Scripts\python.exe" -c "import flask, requests, edge_tts" 2>nul || (
  ".venv\Scripts\python.exe" -m pip install -q -r requirements.txt
  if errorlevel 1 ( echo 安裝套件失敗，請確認網路連線後再試。 & pause & exit /b )
)

start "" http://localhost:8000
".venv\Scripts\python.exe" server.py
pause
