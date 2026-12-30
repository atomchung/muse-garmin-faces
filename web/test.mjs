import {chromium} from 'playwright-core'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const b=await chromium.launch({channel:'chrome'})
try{
const p=await b.newPage()
await p.goto('file://'+process.cwd()+'/app.js')
const {build}=await import('esbuild')
const source=(await build({entryPoints:['app.js'],bundle:true,write:false})).outputFiles[0].text
const html='<button></button><output></output><progress></progress><script>'+source+'</script>'
for(const mode of ['wrong','duplicate','corrupt','existing','short','ok']){
 await p.setContent(html.replace('if (!webUsbAvailable()',`
 window.sentBytes=0
 const mode='${mode}'
 const part='<PartNumber>006-B'+(mode==='wrong'?3992:4570)+'-00</PartNumber>'
 const data=new TextEncoder().encode('<Device xmlns="http://www.garmin.com/xmlschemas/GarminDevice/v2"><Model>'+part+(mode==='duplicate'?part:'')+'</Model></Device>')
 const fake=new Uint8Array(20)
 Object.assign(models_default['006-B4570-00'],{size:20,hash:'de47c9b27eb8d300dbb5f2c353e632c393262cf06340c4fa7f1b40c4cbd36f90'})
 window.fetch=async url=>{if(url!=='./JOLLY-fr57047mm.prg')throw Error('model');if(mode==='corrupt')fake[0]=1;return new Response(fake)}
 navigator.usb.requestDevice=async()=>({opened:true})
 findMtpInterface=()=>({})
 Object.assign(MtpTransport.prototype,{setup(){},startEvents(){},close(){}})
 Object.assign(MtpSession.prototype,{
 getDeviceInfo(){return {}},openSession(){},closeSession(){},getStorageIds(){return [11]},
 getObjectHandles(s,h){return h===1?[2,3]:h===3?(mode==='existing'?[4]:[]):[1]},
 getObjectInfo(h){return [null,{filename:'Garmin',isFolder:true},{filename:'GarminDevice.xml',isFolder:false,objectCompressedSize:data.length},{filename:'APPS',isFolder:true},{filename:'JOLLY.PRG',objectCompressedSize:mode==='short'?1:20,parentObject:3}][h]},
 getPartialObject(h,o,n){return data.slice(o,o+n)},
 getStorageInfo(){return {freeSpaceInBytes:9000000}},
 sendObjectInfo(s,h,obj){if(s!==11||h!==3||obj.filename!=='JOLLY.PRG')throw Error('path');return {storageId:s,parent:h,handle:4}},
 sendObject(bytes){window.sentBytes=bytes.length}
 })
 if (!webUsbAvailable()`))
 const click=async()=>{await p.click('button');await p.waitForFunction(()=>!document.querySelector('button').disabled || window.sentBytes>0)}
 await click()
 assert.equal(await p.evaluate(()=>window.sentBytes),0)
 if(['ok','short','corrupt'].includes(mode))await click()
 const result=await p.innerText('output')
 assert.equal(await p.evaluate(()=>window.sentBytes),['ok','short'].includes(mode)?20:0)
 console.log(mode,result)
 assert.ok(result.includes({wrong:'沒有可確認',duplicate:'無法確定',corrupt:'驗證失敗',existing:'已存在',short:'未確認完成',ok:'已傳送並核對'}[mode]))
}
}finally{await b.close()}
