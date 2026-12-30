# Muse × Garmin 表盘：Jolly 和噜噜

[English](README.md) · **简体中文** · [繁體中文](README.zh-TW.md)

两款 Garmin 表盘，角色住在手表里，由你自己的 Meta Muse 来说话。它会说一句话，或问一个二选一的问题，你在手表上长按回答。

| Jolly | 噜噜 Lulu |
|---|---|
| <img src="docs/jolly.jpg" width="200" alt="Jolly 搭着大数字时间，旁边放着咖啡"> <img src="docs/jolly-question.jpg" width="200" alt="Jolly 问：要不要一起溜走？"> <img src="docs/jolly-rest.jpg" width="200" alt="手表变暗后，Jolly 睡在时间上"> | <img src="docs/watch.jpg" width="200" alt="噜噜站在表盘里"> <img src="docs/question.jpg" width="200" alt="噜噜问：平安夜超级月亮，你还窝在家？"> |
| 住在大数字时间后面：搭着数字、躲下去、喝咖啡、用笔电、推行李箱。手表变暗后睡在时间上 | 水豚，平时坐着打瞌睡，抬腕时醒来 |

非官方同人作品，与角色权利方、Garmin、Meta 无关。

## 运作方式

Muse 写一句话或一个问题，放到一台小服务器（中转服务）上。手表通过手机的 Garmin Connect，大约每五分钟去问一次有没有新消息，再由角色说出来。你的回答沿原路送回去，Muse 看到后接着聊。

时间和角色动作都在手表上运行。想看细节就读代码：`watchface/`、`cloudflare/` 和 `backend/`。

## 安装

- **自己的服务器（建议）。** 消息存在你自己的 Cloudflare 账号里。电脑上的 agent 会带你架好，大约一小时。
- **试用版。** 作者给大家共用的一台服务器，只供试用。可能很慢、漏消息，也可能随时停止。

你需要：[列表](docs/watches.md)里有的手表（Jolly 有 40 个文件，噜噜有 16 个）、一台 Mac 或 Windows 电脑和能传数据的 USB 线、手机上的 Garmin Connect（手机放在手表附近），还有 Meta Muse。

### 自己的服务器

把这段话贴给电脑上的 Claude Code、Codex 或其他 agent。想装噜噜就把 Jolly 换成噜噜。

```text
请用 Git 下载 https://github.com/atomchung/muse-garmin-faces ，照里面的 docs/self-host.md 把 Jolly 部署到我自己的中转服务。需要我亲手做的事，一次只说一件。
```

### 试用版

Mac 用户可用 Chrome 试用 [Jolly 网页安装器](https://atomchung.github.io/muse-garmin-faces/)。手表须支持 MTP，写入前会核对机型。如果表上已有 Jolly，请告诉 Muse 从配对开始。

把这段话贴给你的 Muse。想装噜噜就把 Jolly 换成噜噜。

```text
请用 Git 下载 https://github.com/atomchung/muse-garmin-faces ，照里面的 SKILL.md 把 Jolly 试用版装到我的 Garmin 手表，并和你配对。需要我亲手做的事，一次只说一件。
```

你要做的是：用 USB 把手表的文件放进去、换成这款表盘、长按泡泡，再把六位数字告诉 Muse。手表说「配对好了！」就完成了。

要移除时，先跟 Muse 说「删掉 Jolly 的全部资料」（或噜噜），再从手表移除这款表盘。

## 其他要知道的

- **语言。** 手表自己的固定文字有英文、简体中文、繁体中文。Muse 说你用的语言。中文、日文、韩文、泰文要把手表也设成那种语言，否则可能看到空白方框。一句话最多 20 个字，每个答案最多 3 个字；完全不含中文、日文、韩文和表情符号时，最多 32 和 8 个字符。
- **早期试用。** Jolly 0.11.5、噜噜 0.4.2。只在 Forerunner 570 47 mm 真表上戴过，其他型号能编译，还没在真表上试过。
- **更新。** Muse 上的工具每天检查一次这个 repo，自己更新。手表上的表盘要你放进新文件才会变。 更新同一款表盘、沿用同一个中转服务器时，通常不用重新配对。想确认连接，请 Muse 发一个新问题，在手表上回答，再确认 Muse 收到了答案。
- **隐私。** 手表会送出你的回答、消息什么时候显示或看过、你什么时候跟角色打招呼或长按它。步数、心率和电量不会送出。用试用版时，作者技术上看得到对话，请不要在手表上聊敏感的事。对话会一直留着，直到你请 Muse 删除，数据库备份最多再多留 30 天。Muse 自己也另存一份。
- **卡住了？** [开一个 issue](https://github.com/atomchung/muse-garmin-faces/issues)，写上手表型号、卡在哪一步、看到什么。不要写六位数字。

agent 从 [AGENTS.md](AGENTS.md) 开始看。想把自己的角色放上手表，看 [docs/new-face.md](docs/new-face.md)。

## 授权

代码以 [MIT](LICENSE) 授权。**角色图不在授权范围内**，没有取得权利方授权，见[角色图说明](docs/art.md)。
