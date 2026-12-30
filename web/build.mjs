import {build} from 'esbuild'
import {readFileSync as read,writeFileSync} from 'node:fs'
import {createHash} from 'node:crypto'
const models=JSON.parse(read('models.json'))
if(Object.keys(models).length!==40)throw Error('Incomplete catalog')
for(const {file,size,hash} of Object.values(models)){
 if(!/^JOLLY-[a-z0-9]+[.]prg$/.test(file))throw Error(file)
 const bytes=read('dist/'+file)
 if(bytes.length!==size||createHash('sha256').update(bytes).digest('hex')!==hash)throw Error(file)
}
const result=await build({entryPoints:['app.js'],bundle:true,write:false})
writeFileSync('dist/index.html',`<!doctype html><html lang="zh-Hant"><meta charset=utf-8><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; img-src data:; connect-src 'self'"><title>Jolly · Garmin 錶面安裝</title>
<!-- ${read('node_modules/webusb-mtp/LICENSE','utf8')} -->
<style>
*{box-sizing:border-box}body{margin:0;background:#f4f1e9;color:#22241e;font:16px/1.65 system-ui;display:grid;place-items:center;min-height:100vh;padding:24px}main{max-width:830px;display:grid;grid-template-columns:42% 58%;border-radius:28px;overflow:hidden;background:white;box-shadow:0 16px 50px #38290a10}aside{background:#11120f;display:grid;place-items:center}img{width:84%;border-radius:50%}section{padding:38px}small{font:bold 12px monospace;letter-spacing:.1em;color:#64675a}h1{font-size:44px;line-height:1.1;letter-spacing:-2px;margin:12px 0}p{margin:8px 0}output{display:block;background:#f5f6ef;padding:14px;border-radius:12px;font-size:15px;margin:22px 0 12px;overflow-wrap:anywhere}button{background:#d1f77e;border:none;border-radius:13px;font:bold 17px system-ui;color:#21251a;width:100%;padding:16px;cursor:pointer}button:disabled{opacity:.65;cursor:default}details{font-size:14px;color:#575a50;margin-top:18px}summary{cursor:pointer}progress{width:100%}@media(max-width:680px){main{display:block}img{width:155px}aside{padding:15px}section{padding:24px}}
</style><main><aside><img alt="Jolly 錶面預覽" src="data:image/jpeg;base64,${read('../docs/jolly.jpg').toString('base64')}"></aside><section>
<small>GARMIN　/　USB 安裝測試</small><h1>Jolly</h1><b>Garmin 錶面 · Mac 版 Chrome</b><p>非官方同人作品 · 共用伺服器試用版 · Jolly 0.11.5 · GitHub v0.4.2</p>
<output aria-live="polite">先退出 Garmin Express 和 OpenMTP。用 USB 資料線接上手錶，選擇 MTP。在清單點選「不明的 Garmin International 裝置」或手錶名稱，再按「連線」。此步驟只讀取，不寫入。</output><progress hidden max="1"></progress><button>連接 Garmin</button>
<details><summary>支援哪些手錶？</summary><p>Forerunner 255 系列目前不支援。網頁只接受可確認型號的 MTP 手錶，實測連線機型為 FR570 47 mm。</p><a href="https://github.com/atomchung/muse-garmin-faces/blob/main/docs/watches.md">機型清單與手動下載</a></details>
<details><summary>找不到手錶？</summary><p>請用電腦版 Chrome 或 Edge，完全退出 Garmin Express、OpenMTP 和其他傳檔工具。解鎖手錶，重新插線並允許 USB 配件連線。</p></details>
<details><summary>安裝後如何讓 Jolly 說話？</summary><p>先讓手機的 Garmin Connect 連上手錶，再請 Meta Muse 按專案的 SKILL.md 設定 Demo。長按錶面對話框，把六位數交給自己的 Muse。共用伺服器僅供試用，請避免傳送敏感訊息。</p><p><a href="https://github.com/atomchung/muse-garmin-faces/blob/main/README.zh-TW.md">查看 Muse 配對教學</a></p></details></section></main>
<script>${result.outputFiles[0].text}</script></html>`)
