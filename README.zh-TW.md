# 早療院所查詢 App

[English](README.md) | **中文**

家長端「找早療院所」網頁 App，內建 AI 助手（Google AI Studio／Gemini）。後端使用 Python（Flask）。

## 檔案

| 檔案 | 用途 |
| --- | --- |
| `index.html` | App 本體（網頁，HTML／CSS／JavaScript） |
| `server.py` | 後端：提供網頁、保管金鑰、轉發 AI 對話 |
| `requirements.txt` | Python 需要的套件 |
| `.env.example` | 設定檔範本（複製成 `.env` 後填入金鑰） |
| `啟動.bat` | Windows 一鍵啟動 |
| `之後怎麼做.txt` | 給自己看的步驟清單 |
| `紀錄.log` | 執行後自動產生，記錄每次對話花的時間（不含金鑰） |

`server.js` 是舊版的 Node.js 後端，已不需要，可以刪除。

## 本機執行

需要 Python 3.10 以上。

**Windows**：雙擊 `啟動.bat`。第一次會自動建立 `.env`（用記事本打開讓你貼金鑰）、建立虛擬環境 `.venv` 並安裝套件。

**手動（Mac／Linux 或想自己來）**：

```bash
python -m venv .venv
# Windows：.venv\Scripts\activate   Mac／Linux：source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env      # 再打開 .env 填入金鑰
python server.py
```

打開 <http://localhost:8000>，進入「AI 助手」，右上角顯示模型名稱就代表接上了。

## .env 設定

| 名稱 | 說明 | 預設 |
| --- | --- | --- |
| `AI_API_KEY` | API 金鑰 | 無 |
| `AI_BASE_URL` | 模型服務網址（OpenAI 相容 `/chat/completions`） | Gemini |
| `AI_MODEL` | 主要模型 | `gemini-3.5-flash-lite` |
| `AI_FALLBACK_MODEL` | 主模型忙碌時依序改用的模型，逗號分隔 | Gemini 時自動用 3.6 Flash、3.5 Flash-Lite、3.1 Flash-Lite |
| `AI_REASONING` | 思考量：minimal／low／medium／high／off | Gemini 時 `low` |
| `AI_TOOLS` | 模型不支援工具呼叫時設 `off` | `on` |
| `STT_MODEL` | 語音輸入用的模型（要聽得懂音訊）；`off` 關閉 | 同 `AI_MODEL` |
| `TTS_VOICE` | 朗讀的聲音（edge-tts，不需金鑰）；`off` 關閉 | `zh-TW-HsiaoChenNeural` |
| `PORT` | 網頁埠號 | `8000` |
| `HOST` | 監聽位址；部署到雲端設 `0.0.0.0` | 本機 `127.0.0.1` |

換成其他家模型（OpenAI、Ollama、Groq 等）只要改 `AI_BASE_URL`、`AI_MODEL`。

## 語音功能

按麥克風說話 → 網頁錄成 16 kHz WAV → `/api/stt`（Gemini 聽寫）→ `/api/chat` 回答 → `/api/tts`（edge-tts 合成）。

- 停頓約 1.5 秒自動送出；沒聽到聲音就不送。
- 不會自動朗讀；按回覆下方的「朗讀」才會唸，再按一次停止。
- 用說的提問時，回答限兩句內；朗讀時先播第一句，其餘在背景合成。
- `紀錄.log` 裡 ★ 開頭的行，是「說完話到看見回答」的秒數。
- edge-tts 失敗時，改用瀏覽器內建聲音。
- 麥克風只能在 `localhost` 或 https 網址使用。
- 錄音會送到模型服務（Gemini）辨識；本 App 不存錄音，紀錄檔只記時間和字數。

## 後端做了哪些保護

- 金鑰只在 `.env`，網頁拿不到；`server.py` 只提供網頁檔，`.env`、程式碼、紀錄檔都讀不到。
- 模型由伺服器決定，網頁無法指定。
- 每個 IP 每分鐘 20 次、單次訊息 200 KB 上限。
- 模型回 503／500／429（忙碌）時：主模型重試一次 → 依序換備用模型；單一模型 25 秒沒回應也換下一個。
- 備用模型成功後，接下來 10 分鐘優先用它。
- Gemini 呼叫工具時的思考簽章（`extra_content`）由網頁端原樣送回。

## 要改程式時看哪裡

| 想改的 | 位置 |
| --- | --- |
| 院所資料（換成真實資料） | `index.html` 搜尋 `CLINICS` |
| 地區、療育類別選項 | `index.html` 搜尋 `AREAS`、`TYPES` |
| AI 的回答規則、語氣 | `index.html` 搜尋 `AI_RULES` |
| AI 可以用的工具 | `index.html` 搜尋 `AI_TOOLS` |
| 重試次數、逾時秒數、次數限制 | `server.py` 上方的 `WAIT_SECONDS`、`RATE_LIMIT_PER_MIN` 等 |
| 新增 API（例如存資料、做統計） | `server.py`，仿照 `@app.post("/api/chat")` 加一個路由 |

## 部署上線（以 Render 為例）

1. 上傳到 GitHub（`.gitignore` 已排除 `.env`、`.venv`、`紀錄.log`）。
2. Render → New → Web Service → 選 repository。
3. Runtime：Python；Build Command：`pip install -r requirements.txt`
4. Start Command：`gunicorn -k gthread --threads 8 --timeout 120 -b 0.0.0.0:$PORT server:app`
5. Environment Variables 填 `AI_API_KEY`、`AI_MODEL`（不要上傳 `.env`）。

上線網址為 https，GPS 定位才能使用。各平台介面可能改版，以官方說明為準。
