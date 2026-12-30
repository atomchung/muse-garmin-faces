import models from './models.json'
import {MtpTransport,MtpSession,ROOT_PARENT,findMtpInterface,ObjectFormat,webUsbAvailable} from 'webusb-mtp'
const btn=document.querySelector('button'), msg=document.querySelector('output'), bar=document.querySelector('progress')
const show=text=>msg.textContent=text
const check=(ok,error)=>{if(!ok)throw Error(error)}
let selected,session,transport,device,ready=false,writing=false
async function close(){
 ready=false
 try{await session?.closeSession()}catch{}
 await transport?.close()
 session=transport=device=null
}
async function lookup(storage,parent,name,folder){
 for(const h of await session.getObjectHandles(storage,parent)){
  const obj=await session.getObjectInfo(h)
  if(obj.filename.toUpperCase()===name && (folder===undefined || obj.isFolder===folder))return {h,obj}
 }
}
async function inspect(){
 for(const storage of await session.getStorageIds()){
  const root=await lookup(storage,ROOT_PARENT,'GARMIN',true)
  if(!root)continue
  const xml=await lookup(storage,root.h,'GARMINDEVICE.XML',false)
  check(xml,'找不到 GarminDevice.xml，無法確認尺寸。')
  const length=xml.obj.objectCompressedSize
  check(length>0 && length<=4*1024*1024,'無法讀取機型檔案。')
  const data=new Uint8Array(length)
  for(let offset=0;offset<length;){
   const chunk=await session.getPartialObject(xml.h,offset,Math.min(8192,length-offset))
   check(chunk.length>0 && offset+chunk.length<=length,'機型檔案不完整。')
   data.set(chunk,offset)
   offset+=chunk.length
  }
  const doc=new DOMParser().parseFromString(new TextDecoder().decode(data),'application/xml')
  const parts=doc.querySelectorAll('Device > Model > PartNumber')
  check(doc.documentElement.localName==='Device' && !doc.querySelector('parsererror') &&
    parts.length===1 && parts[0].parentElement.parentElement===doc.documentElement,'無法確定手錶型號。')
  const part=parts[0].textContent.trim()
  const model=Object.hasOwn(models,part) && models[part]
  check(model,'這款手錶沒有可確認的 Jolly 安裝檔。請查看支援清單。')
  check(!selected || selected===model,'裝置已改變。請重新連接。')
  const apps=await lookup(storage,root.h,'APPS',true)
  check(apps,'找不到 GARMIN/APPS。')
  check(!await lookup(storage,apps.h,'JOLLY.PRG'),'已存在 JOLLY.PRG，為避免覆蓋已停止。')
  check((await session.getStorageInfo(storage)).freeSpaceInBytes>=model.size,'可用空間不足或無法確認。')
  return {storage,parent:apps.h,model}
 }
 throw Error('找不到 GARMIN 資料夾，請確認 USB 模式為 MTP。')
}
async function payload(){
 const res=await fetch('./'+selected.file,{redirect:'error'})
 check(res.ok,'下載失敗，請重新連接。')
 const bytes=new Uint8Array(await res.arrayBuffer())
 const hash=Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',bytes)),x=>x.toString(16).padStart(2,'0')).join('')
 check(bytes.length===selected.size && hash===selected.hash,'Jolly 檔案驗證失敗，請重新整理頁面。')
 return bytes
}
if(!webUsbAvailable()){btn.disabled=true;show('請改用電腦版 Chrome 或 Edge 開啟這份檔案。')}
else navigator.usb.addEventListener('disconnect',e=>{
 if(device===e.device && ready && !btn.disabled){ready=false;btn.textContent='重新連接 Garmin';show('手錶已拔除。請重新連接。');session=transport=device=null}
})
btn.onclick=async()=>{
 btn.disabled=true
 let keep=false,done=false
 try{
  if(!ready){
   selected=null
   show('請點選清單中的 Garmin 裝置，再按「連線」。')
   device=await navigator.usb.requestDevice({filters:[{vendorId:0x091e}]})
   const iface=findMtpInterface(device)
   check(iface,'沒有找到 MTP 介面。請切換 USB 模式再重試。')
   show('正在核對機型與資料夾…')
   transport=new MtpTransport(device,iface)
   await transport.setup()
   transport.startEvents(()=>{})
   session=new MtpSession(transport)
   await session.getDeviceInfo()
   await session.openSession()
   selected=(await inspect()).model
   check(device.opened,'連線中斷，請重試。')
   ready=keep=true
   show('已確認 '+selected.name+'。安裝會寫入 GARMIN/APPS/JOLLY.PRG，可能更新已安裝的 Jolly。')
   btn.textContent='安裝 Jolly'
   return
  }
  show('正在下載並驗證 '+selected.file+'…')
  const bytes=await payload()
  const {storage,parent}=await inspect()
  writing=true
  show('正在傳送，請勿拔線或關閉網頁。')
  bar.hidden=false
  const sent=await session.sendObjectInfo(storage,parent,{storageId:storage,objectFormat:ObjectFormat.Undefined,objectCompressedSize:bytes.length,parentObject:parent,associationType:0,filename:'JOLLY.PRG'})
  check(sent.parent===parent && sent.storageId===storage,'手錶回報的目錄不符。')
  await session.sendObject(bytes,(n,total)=>bar.value=n/total)
  const file=await session.getObjectInfo(sent.handle)
  check(file.filename.toUpperCase()==='JOLLY.PRG' && file.objectCompressedSize===bytes.length && file.parentObject===parent,'無法核實傳送結果。')
  done=true
 }catch(e){
  show((writing?'未確認完成，請先檢查手錶上的檔案。':'未寫入。')+(e.name==='NotFoundError'?'未選取手錶。請重試，先點選 Garmin 那一列，再按「連線」。':e.message))
 }finally{
  if(!keep){
   await close()
   bar.hidden=true
   if(done)show('檔案已傳送並核對大小。請拔線，在手錶的錶面清單選擇 Jolly。')
   btn.textContent=done?'傳送完成':writing?'請先檢查手錶':'重新連接 Garmin'
  }
  btn.disabled=writing
 }
}
