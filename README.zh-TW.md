# Muse × Garmin 錶面：Jolly 和嚕嚕

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文**

兩款 Garmin 錶面，角色住在手錶裡，由你自己的 Meta Muse 來說話。它會說一句話，或問一個二選一的問題，你在手錶上長按回答。

| Jolly | 嚕嚕 Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly 搭著大數字時間，旁邊放著咖啡"> <img src="docs/jolly-question.jpg" width="200" alt="Jolly 問：要不要一起溜走？"> <img src="docs/jolly-rest.jpg" width="200" alt="手錶變暗後，Jolly 睡在時間上"> | <img src="docs/watch.jpg" width="200" alt="嚕嚕站在錶面裡"> <img src="docs/question.jpg" width="200" alt="嚕嚕問：平安夜超級月亮，你還窩在家？"> |
| 住在大數字時間後面：搭著數字、躲下去、喝咖啡、用筆電、推行李箱。手錶變暗後睡在時間上 | 水豚，平時坐著打瞌睡，抬腕時醒來 |

非官方同人作品，與角色權利方、Garmin、Meta 無關。

## 運作方式

Muse 寫一句話或一個問題，放到一台小伺服器（中轉服務）上。手錶透過手機的 Garmin Connect，大約每五分鐘去問一次有沒有新訊息，再由角色說出來。你的回答沿原路送回去，Muse 看到後接著聊。

時間和角色動作都在手錶上執行。想看細節就讀程式碼：`watchface/`、`cloudflare/` 和 `backend/`。

## 安裝

- **自己的伺服器（建議）。** 訊息存在你自己的 Cloudflare 帳號裡。電腦上的 agent 會帶你架好，大約一小時。
- **試用版。** 作者給大家共用的一台伺服器，只供試用。可能很慢、漏訊息，也可能隨時停止。

你需要：[清單](docs/watches.md)裡有的手錶（Jolly 有 40 個檔案，嚕嚕有 16 個）、一台 Mac 或 Windows 電腦和能傳資料的 USB 線、手機上的 Garmin Connect（手機放在手錶附近），還有 Meta Muse。

### 自己的伺服器

把這段話貼給電腦上的 Claude Code、Codex 或其他 agent。想裝嚕嚕就把 Jolly 換成嚕嚕。

```text
請用 Git 下載 https://github.com/atomchung/muse-garmin-faces ，照裡面的 docs/self-host.md 把 Jolly 部署到我自己的中轉服務。需要我親手做的事，一次只說一件。
```

### 試用版

Mac 用戶可用 Chrome 試用 [Jolly 網頁安裝器](https://atomchung.github.io/muse-garmin-faces/)。手錶須支援 MTP，寫入前會核對機型。若錶上已有 Jolly，請告訴 Muse 從配對開始。

把這段話貼給你的 Muse。想裝嚕嚕就把 Jolly 換成嚕嚕。

```text
請用 Git 下載 https://github.com/atomchung/muse-garmin-faces ，照裡面的 SKILL.md 把 Jolly 試用版裝到我的 Garmin 手錶，並和你配對。需要我親手做的事，一次只說一件。
```

你要做的是：用 USB 把手錶的檔案放進去、換成這款錶面、長按泡泡，再把六位數字告訴 Muse。手錶說「配對好了！」就完成了。

要移除時，先跟 Muse 說「刪掉 Jolly 的全部資料」（或嚕嚕），再從手錶移除這款錶面。

## 其他要知道的

- **語言。** 手錶自己的固定文字有英文、簡體中文、繁體中文。Muse 說你用的語言。中文、日文、韓文、泰文要把手錶也設成那種語言，否則可能看到空白方框。一句話最多 20 個字，每個答案最多 3 個字；完全不含中文、日文、韓文和表情符號時，最多 32 和 8 個字元。
- **早期試用。** Jolly 0.11.5、嚕嚕 0.4.2。只在 Forerunner 570 47 mm 真錶上戴過，其他型號能編譯，還沒在真錶上試過。
- **更新。** Muse 上的工具每天檢查一次這個 repo，自己更新。手錶上的錶面要你放進新檔案才會變。 更新同一款錶面、沿用同一個中轉伺服器時，通常不用重新配對。想確認連線，請 Muse 發一個新問題，在錶上回答，再確認 Muse 有收到答案。
- **隱私。** 手錶會送出你的回答、訊息什麼時候顯示或看過、你什麼時候跟角色打招呼或長按它。步數、心率和電量不會送出。用試用版時，作者技術上看得到對話，請不要在手錶上聊敏感的事。對話會一直留著，直到你請 Muse 刪除，資料庫備份最多再多留 30 天。Muse 自己也另存一份。
- **卡住了？** [開一個 issue](https://github.com/atomchung/muse-garmin-faces/issues)，寫上手錶型號、卡在哪一步、看到什麼。不要寫六位數字。

agent 從 [AGENTS.md](AGENTS.md) 開始看。想把自己的角色放上手錶，看 [docs/new-face.md](docs/new-face.md)。

## 授權

程式碼以 [MIT](LICENSE) 授權。**角色圖不在授權範圍內**，沒有取得權利方授權，見[角色圖說明](docs/art.md)。
