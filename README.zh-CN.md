# Muse × Garmin 表盘：Jolly 和噜噜

[English](README.md) · **简体中文** · [繁體中文](README.zh-TW.md)

两款 Garmin 表盘，角色住在手表里，由你自己的 Meta Muse 来说话。它会说一句话，或问一个二选一的问题，你在手表上长按回答。

| Jolly | 噜噜 Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly 搭着大数字时间，旁边放着咖啡"> <img src="docs/jolly-question.jpg" width="200" alt="Jolly 问：要不要一起溜走？"> <img src="docs/jolly-rest.jpg" width="200" alt="手表变暗后，Jolly 睡在时间上"> | <img src="docs/watch.jpg" width="200" alt="噜噜站在表盘里"> <img src="docs/question.jpg" width="200" alt="噜噜问：平安夜超级月亮，你还窝在家？"> |
| 住在大数字时间后面：搭着数字、躲下去、喝咖啡、用笔电、推行李箱。手表变暗后睡在时间上 | 水豚，平时坐着打瞌睡，抬腕时醒来 |

非官方同人作品，与角色权利方、Garmin、Meta 无关。

## 安装

有两种装法。**建议部署在自己的服务器上。** 共用的服务器只供试用（demo only）。

| | 自己的服务器（建议） | 试用版 |
|---|---|---|
| 适合 | 每天戴 | 快速试一下 |
| 消息经过 | 你自己 Cloudflare 账号里的中转服务 | 作者给大家共用的一台中转服务，可能很慢、漏消息，也可能随时停止 |
| 谁来装 | 你电脑上的 Claude Code、Codex 或其他 agent。需要装开发工具，大约一小时 | 你的 Muse，用现成的手表文件 |

两种都要准备：

- **[列表](docs/watches.md)里有的手表**：Jolly 有 40 个文件，噜噜有 16 个。没有你的型号，就不要装别款的文件。
- **一台 Mac 或 Windows 电脑**，和一条能传数据的 USB 线。只有手机装不了。
- **手机上的 Garmin Connect** 已经连上手表。手表靠它收消息，手机要在附近。
- **能用 Meta Muse** 的地区和账号。没有 Muse 时角色会动，但不会说话。提示配对时不用理它，抬腕约二十次后就不再提示。

### 自己的服务器

把这段话贴给电脑上的 agent。想装噜噜就把 Jolly 换成噜噜。

```text
请用 Git 下载 https://github.com/atomchung/muse-garmin-faces ，照里面的 docs/self-host.md 把 Jolly 部署到我自己的中转服务。需要我亲手做的事，一次只说一件。
```

它会在你的 Cloudflare 账号里架好中转服务、编译你那款手表的文件，再告诉你要把什么交给 Muse。完整步骤在 [docs/self-host.md](docs/self-host.md)。

### 试用版

把这段话贴给你的 Muse。想装噜噜就把 Jolly 换成噜噜。

```text
请用 Git 下载 https://github.com/atomchung/muse-garmin-faces ，照里面的 SKILL.md 把 Jolly 试用版装到我的 Garmin 手表，并和你配对。需要我亲手做的事，一次只说一件。
```

你要亲手做三件事：

1. 下载[你那款手表的文件](docs/watches.md)，用 USB 放进手表的 `GARMIN/APPS`。Mac 要先装免费的 [OpenMTP](https://openmtp.ganeshrvel.com/)，Windows 不用。
2. 在手表上换成这款表盘。
3. 长按泡泡，把手表上的六位数字告诉 Muse。

之后约五分钟内，手表会说「配对好了！」，看到就完成了。

**两款都装。** 各自配对一次，用同一个 Muse。换表盘后，Muse 会跟着你戴的那一款。

**从试用版换到自己的服务器。** 从「自己的服务器」那段话开始，agent 会告诉你什么时候移除试用版。两款要一起换：一个 Muse 不能同时用两边的服务器。

**移除试用版。** 先跟 Muse 说「删掉 Jolly 的全部资料」（或噜噜），再换成别的表盘，然后从手表的表盘列表里移除它。

## 语言

| 内容 | 语言 |
|---|---|
| 手表自己的固定文字，例如配对和提示 | 英文、简体中文、繁体中文。手表设成其他语言时显示英文 |
| Muse 在手表上说的话 | 你平常用的语言，前提是手表有那种文字。中文、日文、韩文、泰文要把手表本身设成那种语言，否则可能看到空白方框。目前只实际用过英文和中文 |
| 给人看的说明 | 这一页，有上面三种语言 |
| 给 agent 看的说明 | 英文。agent 会用你的语言回答 |

不论哪种语言，一句话最多 20 个字，每个答案最多 3 个字。

## 目前状态

Jolly 0.11.3、噜噜 0.4.0，早期试用。

- 只在 Forerunner 570 47 mm 真表上戴过。Jolly 另外在五种屏幕大小的模拟器上跑过。其他型号能编译，还没在真表上试过。
- 共用的服务器只供试用，容量有限，不保证一直开着。要每天用，请部署自己的。
- 卡住了就[开一个 issue](https://github.com/atomchung/muse-garmin-faces/issues)，写上手表型号、卡在哪一步、看到什么。不要写六位数字。

## 隐私

- 用自己的服务器：手表上的对话、你的回答和配对都存在你自己的 Cloudflare 账号里。
- 用试用版：这些会经过作者管理的 Cloudflare 服务并存在那里。作者技术上看得到，请不要在手表上聊敏感的事。
- 步数、心率和电量只显示在手表上，不会送出。
- 手表会送出：你选的答案、消息什么时候显示和收起、你有没有长按表示看过、你什么时候跟它打招呼、当天长按了它几次。
- 对话不会自动删除。用试用版时，跟 Muse 说要删掉某一款的全部资料，中转服务上那一款的配对和对话会一起删掉。Cloudflare 的数据库备份最多再保留 30 天。两种装法里 Muse 自己都另存一份，要请它一起删。

## 给 agent 和开发者

| 你想 | 看这份 |
|---|---|
| 作为 agent，先知道从哪里开始 | [AGENTS.md](AGENTS.md) |
| 用自己的服务器跑 | [docs/self-host.md](docs/self-host.md) |
| 作为 Muse，安装、配对、更新或移除试用版 | [SKILL.md](SKILL.md) |
| 把自己的角色放上手表 | [docs/new-face.md](docs/new-face.md) |

## 授权

代码以 [MIT](LICENSE) 授权。**角色图不在授权范围内**，没有取得权利方授权，见[角色图说明](docs/art.md)。

对话规则、Muse 工具和中转跟金鱼表盘 Sidepal 用同一套代码，在这里一样以 MIT 授权。

这个项目原名 lulu-muse-garmin。已经装好噜噜的人不用重装。
