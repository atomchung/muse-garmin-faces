# Muse × Garmin 錶面：Jolly 和嚕嚕

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文**

兩款 Garmin 錶面，角色住在手錶裡，由你自己的 Meta Muse 來說話。它會說一句話，或問一個二選一的問題，你在手錶上長按回答。

| Jolly | 嚕嚕 Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly 搭著大數字時間，旁邊放著咖啡"> <img src="docs/jolly-question.jpg" width="200" alt="Jolly 問：要不要一起溜走？"> <img src="docs/jolly-rest.jpg" width="200" alt="手錶變暗後，Jolly 睡在時間上"> | <img src="docs/watch.jpg" width="200" alt="嚕嚕站在錶面裡"> <img src="docs/question.jpg" width="200" alt="嚕嚕問：平安夜超級月亮，你還窩在家？"> |
| 住在大數字時間後面：搭著數字、躲下去、喝咖啡、用筆電、推行李箱。手錶變暗後睡在時間上 | 水豚，平時坐著打瞌睡，抬腕時醒來 |

非官方同人作品，與角色權利方、Garmin、Meta 無關。

## 安裝

有兩種裝法。**建議部署在自己的伺服器上。** 共用的伺服器只供試用（demo only）。

| | 自己的伺服器（建議） | 試用版 |
|---|---|---|
| 適合 | 每天戴 | 快速試一下 |
| 訊息經過 | 你自己 Cloudflare 帳號裡的中轉服務 | 作者給大家共用的一台中轉服務，可能很慢、漏訊息，也可能隨時停止 |
| 誰來裝 | 你電腦上的 Claude Code、Codex 或其他 agent。需要裝開發工具，大約一小時 | 你的 Muse，用現成的手錶檔案 |

兩種都要準備：

- **[清單](docs/watches.md)裡有的手錶**：Jolly 有 40 個檔案，嚕嚕有 16 個。沒有你的型號，就不要裝別款的檔案。
- **一台 Mac 或 Windows 電腦**，和一條能傳資料的 USB 線。只有手機裝不了。
- **手機上的 Garmin Connect** 已經連上手錶。手錶靠它收訊息，手機要在附近。
- **能用 Meta Muse** 的地區和帳號。沒有 Muse 時角色會動，但不會說話。提示配對時不用理它，抬腕約二十次後就不再提示。

### 自己的伺服器

把這段話貼給電腦上的 agent。想裝嚕嚕就把 Jolly 換成嚕嚕。

```text
請用 Git 下載 https://github.com/atomchung/muse-garmin-faces ，照裡面的 docs/self-host.md 把 Jolly 部署到我自己的中轉服務。需要我親手做的事，一次只說一件。
```

它會在你的 Cloudflare 帳號裡架好中轉服務、編譯你那款手錶的檔案，再告訴你要把什麼交給 Muse。完整步驟在 [docs/self-host.md](docs/self-host.md)。

### 試用版

把這段話貼給你的 Muse。想裝嚕嚕就把 Jolly 換成嚕嚕。

```text
請用 Git 下載 https://github.com/atomchung/muse-garmin-faces ，照裡面的 SKILL.md 把 Jolly 試用版裝到我的 Garmin 手錶，並和你配對。需要我親手做的事，一次只說一件。
```

你要親手做三件事：

1. 下載[你那款手錶的檔案](docs/watches.md)，用 USB 放進手錶的 `GARMIN/APPS`。Mac 要先裝免費的 [OpenMTP](https://openmtp.ganeshrvel.com/)，Windows 不用。
2. 在手錶上換成這款錶面。
3. 長按泡泡，把手錶上的六位數字告訴 Muse。

之後約五分鐘內，手錶會說「配對好了！」，看到就完成了。

**兩款都裝。** 各自配對一次，用同一個 Muse。換錶面後，Muse 會跟著你戴的那一款。

**從試用版換到自己的伺服器。** 從「自己的伺服器」那段話開始，agent 會告訴你什麼時候移除試用版。兩款要一起換：一個 Muse 不能同時用兩邊的伺服器。

**移除試用版。** 先跟 Muse 說「刪掉 Jolly 的全部資料」（或嚕嚕），再換成別的錶面，然後從手錶的錶面清單裡移除它。

## 語言

| 內容 | 語言 |
|---|---|
| 手錶自己的固定文字，例如配對和提示 | 英文、簡體中文、繁體中文。手錶設成其他語言時顯示英文 |
| Muse 在手錶上說的話 | 你平常用的語言，前提是手錶有那種文字。中文、日文、韓文、泰文要把手錶本身設成那種語言，否則可能看到空白方框。目前只實際用過英文和中文 |
| 給人看的說明 | 這一頁，有上面三種語言 |
| 給 agent 看的說明 | 英文。agent 會用你的語言回答 |

不論哪種語言，一句話最多 20 個字，每個答案最多 3 個字。

## 目前狀態

Jolly 0.11.3、嚕嚕 0.4.0，早期試用。

- 只在 Forerunner 570 47 mm 真錶上戴過。Jolly 另外在五種螢幕大小的模擬器上跑過。其他型號能編譯，還沒在真錶上試過。
- 共用的伺服器只供試用，容量有限，不保證一直開著。要每天用，請部署自己的。
- 卡住了就[開一個 issue](https://github.com/atomchung/muse-garmin-faces/issues)，寫上手錶型號、卡在哪一步、看到什麼。不要寫六位數字。

## 隱私

- 用自己的伺服器：手錶上的對話、你的回答和配對都存在你自己的 Cloudflare 帳號裡。
- 用試用版：這些會經過作者管理的 Cloudflare 服務並存在那裡。作者技術上看得到，請不要在手錶上聊敏感的事。
- 步數、心率和電量只顯示在手錶上，不會送出。
- 手錶會送出：你選的答案、訊息什麼時候顯示和收起、你有沒有長按表示看過、你什麼時候跟它打招呼、當天長按了它幾次。
- 對話不會自動刪除。用試用版時，跟 Muse 說要刪掉某一款的全部資料，中轉服務上那一款的配對和對話會一起刪掉。Cloudflare 的資料庫備份最多再保留 30 天。兩種裝法裡 Muse 自己都另存一份，要請它一起刪。

## 給 agent 和開發者

| 你想 | 看這份 |
|---|---|
| 作為 agent，先知道從哪裡開始 | [AGENTS.md](AGENTS.md) |
| 用自己的伺服器跑 | [docs/self-host.md](docs/self-host.md) |
| 作為 Muse，安裝、配對、更新或移除試用版 | [SKILL.md](SKILL.md) |
| 把自己的角色放上手錶 | [docs/new-face.md](docs/new-face.md) |

## 授權

程式碼以 [MIT](LICENSE) 授權。**角色圖不在授權範圍內**，沒有取得權利方授權，見[角色圖說明](docs/art.md)。

對話規則、Muse 工具和中轉跟金魚錶面 Sidepal 用同一套程式碼，在這裡一樣以 MIT 授權。

這個專案原名 lulu-muse-garmin。已經裝好嚕嚕的人不用重裝。
