# ThreadBox v1.0 — 部署教學

## 1. 建立 Supabase
1. 到 https://supabase.com/dashboard 建立專案。
2. SQL Editor → New query，貼入 schema.sql 全文，按 Run（首次執行一次）。
3. Authentication → Users → Add user → Create new user，輸入自己的 Email 和強密碼，確認該使用者已驗證。個人使用可在 Auth 設定關閉公開註冊；不要把密碼放入程式碼。
4. Project Settings / Connect 找到 Project URL 與 publishable key（舊版 anon key 也可）。將兩者填入 config.js。絕對不要使用 service_role 或 secret key。資料表已有 RLS，只允許登入者存取自己的資料。

## 2. GitHub Pages
1. 解壓縮 ZIP，到 https://github.com/new 建立名為 threadbox 的 repository（免費 Pages 通常使用 public repository）。
2. Add file → Upload files，上傳 ThreadBox 資料夾內的網站檔案及圖示（index.html 必須在 repository 根目錄，而不是再包一層資料夾）。extension、schema.sql、README.md 可以保留在電腦或一同上傳；不要上傳收藏 JSON 或密碼。
3. Settings → Pages → Build and deployment → Deploy from a branch → main → /(root) → Save。
4. 開啟 Pages 顯示的網址，通常是 https://你的帳號.github.io/threadbox/ 。以步驟 1 的帳號登入。手機與電腦使用同一帳號。
5. 手機 Android Chrome 選單 → 安裝應用程式／加入主畫面；iPhone Safari 分享 → 加入主畫面。需 HTTPS，離線只快取網站外殼，雲端資料操作需網路。

## 3. 舊收藏批次匯入與新增同步
1. Chrome 電腦版打開 chrome://extensions，開啟開發人員模式，按「載入未封裝項目」，選擇 extension 資料夾。
2. 在 Threads 網頁登入自己的帳號，從選單進入 Saved／收藏頁，確認頁面只顯示收藏。程式預期路徑 /saved 或 /saved/；如 Threads 改版，需調整 popup.js 的路徑檢查與 DOM 選擇器。
3. 從收藏頁頂端開始，點 Chrome 擴充功能 ThreadBox 匯入助手 → 開始掃描。它會緩慢捲動並累積已載入的候選貼文。可以關閉 popup，但不要重新整理或關閉 Threads 分頁。掃描最多 300 輪，連續 6 輪無移動且無新增時停止，可手動停止。
4. 再點擴充功能 → 匯出已擷取 JSON。請抽查網址與內容，確認沒有引用貼文、側欄或錯誤內容；這是基於頁面 DOM 的實驗性工具，不使用非公開 API 或讀取 cookie，未在真實登入頁驗證。若平台條款不允許自動擷取，請不要使用自動掃描，改用官方匯出資料（若包含收藏）或手動整理。
5. 到 ThreadBox → 批次匯入 JSON → 選檔。網站依貼文 ID 去重，僅新增，不覆蓋筆記及最愛。下次重新掃描並匯入即可增量更新；不是背景自動同步，也不會同步 Threads 取消收藏。
6. 若官方匯出格式不同，需要轉成如下格式；目前未實作特定 Meta 格式解析。

```json
{"posts":[{"url":"https://www.threads.com/@example/post/Example123","author":"@example","content":"分享學習資源","images":[]}]}
```

## 4. 功能與限制
- 規則式分類及標籤，不需 AI API；可在 app.js 的 rules 調整。未命中歸未分類。圖片網址可能過期，未永久下載圖片；預覽依擷取品質而定。
- 全文搜尋在瀏覽器中進行，會分頁讀取所有自己的收藏，數萬筆時建議改成資料庫端搜尋。
- 自訂分類可重新命名或刪除（預設分類固定）。刪除分類會移至未分類；多步操作非交易式。
- JSON/CSV 匯出所有已載入貼文。JSON 可重新匯入，但不含空分類、原始收藏日期，重複貼文不覆蓋。CSV 可用 Excel 開啟，非匯入格式。
- 重新同步按鈕從雲端讀取最新內容；沒有即時推送。PWA 可加入主畫面，非完整離線應用。
- 更新網站時建議更改 sw.js 的 CACHE 版本；網站網路優先。

## 5. 驗收
先用 sample.json 測試：應新增 2 篇，重複匯入新增 0 篇；搜尋「履歷」、切換最愛、編輯筆記、自訂分類、匯出 JSON/CSV、另一台裝置登入後重新同步。sample.json 為虛構資料，原文網址不可用，測試後刪除。另建測試帳號確認不能看見第一個帳號資料。最後才試真實 Threads 收藏頁。

官方參考：https://supabase.com/docs/guides/database/secure-data ; https://docs.github.com/en/pages ; https://developer.chrome.com/docs/extensions/get-started/tutorial/scripts-activetab
