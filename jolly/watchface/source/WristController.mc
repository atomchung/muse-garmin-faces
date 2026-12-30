import Toybox.Application;
import Toybox.Background;
import Toybox.Complications;
import Toybox.Cryptography;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

// How every character face talks with its wearer: long presses, pairing, hints, reading, waiting lines
// and sleep. A face says where things are, draws this state and acts. It adds no rule of its own, so a
// rule changed here changes on every face. See docs/interaction.md.
function clearDisabledGreeting(){if(!greetEnabled()){dropKey("greetAt");}}
class WristController extends WristFace {
    var lit=true;
    function initialize(){
        WristFace.initialize();
        dirtyStore();
        wristTrace("init",syncAllowed()?1:0);
        clearDisabledGreeting();
        // A previously paused installation has no switch marker. An explicit off saved
        // while the face is unloaded must still end a pairing on the next launch.
        if(!syncAllowed()){
            savedOff();
            return;
        }
        if(readKey("endsPair")==null){saveKey("endsPair",true);}
        if(readKey("off")!=null){dropKey("off");pairAgain();return;}
        finishOldView();
        if(hasWatch() || awaitingPair()){schedule();}
    }
    (:extendedCode) function finishOldView(){
        var old=readKey("open");
        if(old!=null){queueEvent(old[0],"view",{"viewId"=>old[1],"state"=>"hidden"});closeOpen();}
    }

    // ---- What a face says about itself ----

    // The part of the face at a point: :header (date and time), :character, :footerArea or null. A character
    // that can move may also name :scene, the free room around it, while nothing waits.
    function zone(x,y){return null;}
    // 0 or 1 on a button, -2 on the character between them, -1 elsewhere.
    function hitChoice(x,y){return -1;}
    // The message on screen.
    function hitMore(x,y){return false;}
    // The small bubble that shows `words`.
    function hitWords(x,y){return false;}
    // The Garmin page behind the number drawn at this point, as a complication type.
    function metricAt(x,y){return null;}
    // Its own subclass of WristPlan, which turns names into what it draws.
    function newPerformance(){return new WristPlan();}
    // A held character does something at once. free: nothing waits, so there is room to move.
    function react(free){}
    // A hold beside it, in the :scene. It comes there. True when the hold fed it instead.
    function comeTo(x,y){}
    // Something of its own in the lower numbers.
    function footerPress(){return false;}
    // The wearer picked an answer. selectedGesture() is what Muse planned for it.
    function onChosen(index){}
    // The wearer has read the line. A face may play it out, and has to call takeLine().
    function finishLine(x){takeLine();}
    // Playing something out that a long press must not interrupt.
    function busy(){return false;}
    // A step of the pairing begins: :code or :welcome. A face may pose for it.
    function onMoment(moment){}
    // The page on the phone that turns a scan into a message for the assistant, as "https://host/path#", or null.
    // A face that names one draws the QR code first, and its digits after a hold. The link has room for 35 letters.
    function pairPage(){return null;}
    // Lines of a longer note that fit on one page.
    function pageRows(){return 6;}
    // Where the character is, as one of the looks in FACE, or null on a face that has none. The clock, the calendar, the
    // weather or Muse put it there. Never answer with a place that follows from heart rate, steps, sleep or energy.
    function shownLook(){return null;}
    // The screen is lit: start moving. It is dark or gone: stop every timer. See "Awake and asleep".
    function awake(){}
    function asleep(){}

    // ---- Words of its own ----

    // Fixed lines follow the language of the watch. Muse writes in its own.
    var said={},note="",noteUntil=0;
    function line(id){
        var s=said[id];
        if(s==null){s=WatchUi.loadResource(id);said[id]=s;}
        return s;
    }
    function msg(s){note=s;noteUntil=System.getTimer()+3200;}
    // A line the character says by itself, without a message from the assistant.
    function say(item,ms){
        clearCue();cue=item;started=System.getTimer();until=started+ms;
        WatchUi.requestUpdate();
    }
    // Such a line without choices is short: it goes in the small bubble and the time stays large.
    function aside(){return cue!=null && cue["id"]==null && cue["choices"]==null;}
    // A message from the assistant that offers no choices, fresh or read again.
    function plainLine(){return cue!=null && cue["id"]!=null && cue["text"]!=null && cue["choices"]==null;}
    // What the small bubble says: a line of the character's own, or how to pair until that is done.
    var words=null;
    function hint(){
        if(busy()){return null;}
        if(aside()){return cue["text"];}
        if(cue==null && noteUntil>System.getTimer()){return note;}
        if(!syncEnabled() || cue!=null || linking || (pairRev==storeRev && pairDue==0 && pairLine==null)){return null;}
        return pairingHint();
    }
    var pairRev=0,pairDue=0,pairLine=null;
    (:extendedCode) function pairingHint(){
        if(hasWatch()){pairRev=storeRev;pairDue=0;pairLine=null;return null;}
        var now=Time.now().value();
        if(pairRev==storeRev && (pairDue==0 || now==pairDue)){return pairLine==null?null:line(pairLine);}
        pairRev=storeRev;pairDue=0;pairLine=null;
        var labels=Rez.Strings;
        var attempt=readKey("attempt");
        if(readKey("device")!=null && attempt!=null && now<attempt+86400){
            pairDue=now;
            // The code can be shown again only while it still works. See beginPairing for the six minutes after it.
            var last=readKey("digits");
            var exp=last==null?now-360:last["expiresAt"];
            if(now<exp){pairLine=labels.SeeCode;}
            else if(now<exp+360){pairLine=labels.Waiting;}
            else{pairLine=labels.Expired;}
        }else if(readKey("ownCode")!=null){
            pairDue=now;pairLine=labels.Expired;
        }else{
            // Not everyone wants Muse. The invitation leaves after twenty raises, and the time still starts a pairing.
            var seen=readKey("wakes");
            if(seen==null || seen<=20){pairLine=seen==null || seen<=5?labels.Hey:labels.StillHere;}
        }
        return pairLine==null?null:line(pairLine);
    }
    // The time and the date as this watch is set to show them. "TUE 12/22", or "12/22 週二". The day names
    // share one string of seven equal parts.
    // Faces ask for the time in many frames. Keep only the last string, keyed by hour, minute and format.
    var lastClockKey=-1,lastClockText="";
    function clock(hour,min,is24){
        var key=hour*120+min*2+(is24?1:0);
        if(key!=lastClockKey){
            lastClockText=(is24?hour.format("%02d"):(hour%12==0?12:hour%12).toString())+":"+min.format("%02d");
            lastClockKey=key;
        }
        return lastClockText;
    }
    function clockAt(seconds){
        var t=Time.Gregorian.info(new Time.Moment(seconds),Time.FORMAT_SHORT);
        return clock(t.hour,t.min,System.getDeviceSettings().is24Hour);
    }
    var dateKey=-1,dateStr=null,dayKey=-1,dayStr=null;
    function dateLine(date){
        var k=(date.day_of_week<<9)|(date.month<<5)|date.day;
        if(k==dateKey && dateStr!=null){return dateStr;}
        var days=line(Rez.Strings.Days);var n=days.length()/7;var d=(date.day_of_week-1)*n;
        dateKey=k;dateStr=Lang.format(line(Rez.Strings.Stamp),[days.substring(d,d+n),date.month,date.day]);
        return dateStr;
    }
    // The date without the day of the week, for a row that it shares with a hint.
    (:extendedCode) function dayOnly(date){
        var k=(date.day_of_week<<9)|(date.month<<5)|date.day;
        if(k==dayKey && dayStr!=null){return dayStr;}
        var s=dateLine(date),out="";
        for(var i=0;i<s.length();i++){
            var c=s.substring(i,i+1);
            if("0123456789/".find(c)!=null){out+=c;}
        }
        dayKey=k;dayStr=out;
        return out;
    }
    // How often the wearer answered a message and opened a longer one, and when they last did. It stays
    // on the watch. Three times retire the hint for that hold, and two weeks without any bring it back.
    var known=readKey("holds");
    (:extendedCode) function learn(kind){
        if(known==null){known=[0,0,0];}
        known[kind]++;known[2]=Time.now().value();saveKey("holds",known);
    }
    function tip(kind){return known==null || known[kind]<3 || Time.now().value()-known[2]>=1209600;}
    // The hint above the message on screen, or null. An open note has to be folded first.
    function holdHint(){
        if(opened){return tip(1)?line(leaf+1<leaves()?Rez.Strings.HoldNext:Rez.Strings.HoldClose):null;}
        if(cue==null || cue["text"]==null || aside()){return null;}
        if((plainLine() && !paged() || remote && cue["choices"]!=null) && tip(0)){return line(Rez.Strings.HoldReply);}
        return paged() && tip(1)?line(Rez.Strings.HoldNext):null;
    }

    // ---- Pairing ----

    var digits="",expireCode=0;
    function needsPairing(){return syncAllowed() && !hasWatch();}
    (:extendedCode) function pairingPending(){
        var attempt=readKey("attempt");
        return needsPairing() && attempt!=null && attempt>Time.now().value();
    }
    // The last code is over without a pairing.
    (:extendedCode) function codeEnded(){return needsPairing() && readKey("ownCode")!=null && !awaitingPair();}
    (:extendedCode) function newCode(){
        var b=Cryptography.randomBytes(4);
        return ((((b[0]&127)<<24)|(b[1]<<16)|(b[2]<<8)|b[3])%1000000).format("%06d");
    }
    // One hold shows the code. A step before it would be gone when the screen dims, while the code comes
    // back on every raise until it ends. The card also says where to begin the first time.
    (:extendedCode) function beginPairing(){
        if(!needsPairing()){return;}
        digits="";spelled=false;onMoment(:code);
        var now=Time.now().value();
        var last=readKey("digits");
        if(awaitingPair() && last!=null && now<last["expiresAt"]+360){
            // Muse may have used this code already. Keep it until the next round has settled it.
            if(now<last["expiresAt"]){linking=true;}
            else{say({"text"=>line(Rez.Strings.NotYet)},3500);}
            return;
        }
        // The relay ties a code to one device secret, so new digits need a new secret.
        // The foreground may have completed a previous queue write after the
        // background revoked the credential. Clear it before starting another poll.
        if(!needsPairing()){return;}
        // Retire the previous poll before clearing its state. If it completed
        // just before retirement, preserve the credential and device together.
        var oldDevice=readKey("device");
        dropKey("device");
        // Connect IQ stops a background service after 30 seconds. Allow for that full lifetime.
        var writing=readKey("pollWrite");
        if(hasWatch() || (oldDevice!=null && writing!=null && (System.getTimer()-writing).abs()<35000)){
            if(oldDevice!=null){saveKey("device",oldDevice);}
            return;
        }
        forgetPairing();
        var code=newCode();
        saveKey("device",uid());saveKey("ownCode",code);newKeys();
        saveKey("digits",{"code"=>code,"expiresAt"=>now+600});
        saveKey("attempt",now+650);linking=true;cut=false;
        // Rounds are five minutes apart. Hold the first one for a minute, the time it takes to
        // pass the code on, so that it can already bring the pairing back.
        var first=now+60;
        var round=Background.getLastTemporalEventTime();
        if(round!=null && first<round.value()+300){first=round.value()+300;}
        try{Background.registerForTemporalEvent(new Time.Moment(first));}catch(e){schedule();}
    }
    // The last round of this pairing found no way through the phone. The card says so until one gets through.
    var cut=false;
    function trouble(){return linking && cut?line(Rez.Strings.CheckPhone):null;}
    // Paired, but no round got through for this long. The phone is away, or Garmin Connect is closed.
    (:extendedCode) function outOfTouch(seconds){
        var last=readKey("syncedAt");
        return last!=null && syncAllowed() && hasWatch() && Time.now().value()-last>=seconds;
    }
    // The wearer hears about it when they hold the character, and by itself once in six hours of silence.
    (:extendedCode) function sayOutOfTouch(){
        var told=readKey("told"),now=Time.now().value();
        if(cue!=null || !outOfTouch(7200) || (told!=null && now-told<21600)){return;}
        saveKey("told",now);msg(line(Rez.Strings.CheckPhone));
    }
    // The background round drops a code the relay no longer accepts.
    (:extendedCode) function loadCode(){
        var info=readKey("digits");
        digits=info==null?"":info["code"];
        expireCode=info==null?0:info["expiresAt"];
    }
    // "123 456" while the code works, else null. Then the pairing card says Checking.
    (:extendedCode) function shownCode(){
        return digits.length()==6 && Time.now().value()<expireCode?digits.substring(0,3)+" "+digits.substring(3,6):null;
    }
    // The QR code is on the card, or the digits are. The digits are for a phone that cannot scan.
    var spelled=false,scan=null,scanFor="",half=null;
    function scanning(){return pairPage()!=null && !spelled && shownCode()!=null;}
    // The squares of the QR code, one number per row, once `scan` is not null. Half of the work in each picture.
    (:extendedCode) function prepareScan(){
        if(!digits.equals(scanFor)){scanFor=digits;scan=null;half=null;}
        if(scan!=null){return;}
        try{
            if(half==null){half=qrWords(pairPage()+digits+keyPrint());WatchUi.requestUpdate();}
            else{scan=qrRows(half);half=null;}
        }catch(e){spelled=true;}
    }
    // Drops the old credential and starts over with a new code.
    (:extendedCode) function pairAgain(){
        tried=null;owed=false;dimmed=false;byHand=false;spot=null;
        remote=false;clearCue();pending=false;recall=false;reopenId=null;performance=null;
        forgetPairing();beginPairing();
    }
    // Once per pairing, on the first look after the watch has its credential.
    (:extendedCode) function welcome(){
        // A background round can deliver the first question before its pairing callback.
        // Leave its view receipt intact and greet on the next raise.
        if(!lit || remote || readKey("joined")==null || readKey("watch")==null){return;}
        dropKey("joined");linking=false;noteUntil=0;
        say({"text"=>line(Rez.Strings.FoundMe)},4000);
        onMoment(:welcome);
    }

    // ---- Every long press ----

    (:extendedCode) function press(x,y){
        if(!lit){return false;}
        if(busy()){return true;}
        var garmin=pageAt(x,y);
        if(garmin!=null){return openPage(garmin);}
        // Refresh the invitation even if a background round has not returned.
        dirtyStore();
        if(!syncAllowed()){return offlinePress(x,y);}
        if(replaying && !hasWatch()){clearCue();return changed();}
        if(linking){
            if(scanning()){spelled=true;}else{linking=false;}
            return changed();
        }
        if(plainLine()){return pressLine(x,y);}
        if(cue!=null && cue["choices"]!=null){return pressQuestion(x,y);}
        if(cue!=null){return false;}
        var part=zone(x,y);
        // The bubble or the time starts the pairing, never the character itself.
        if(needsPairing() && (part==:header || hint()!=null && hitWords(x,y))){beginPairing();return changed();}
        // A line waits behind the three dots. Holding the character or anything above it opens the line.
        if(hasMore() && (part==:header || part==:character || part==:scene)){showInbox(true);return changed();}
        if(part==:scene){return scenePress(x,y);}
        if(part==:footerArea){return footerPress();}
        return part==:character?characterPress():false; // Once paired, holding the time does nothing.
    }
    function changed(){WatchUi.requestUpdate();return true;}
    // Holding a line without choices says it was read. A longer note opens first.
    (:extendedCode) function pressLine(x,y){
        if(!shown && !opened){return false;}
        if(opened){
            if(turnPage()){readOn();}else{finishLine(x);}
        }else if(hitMore(x,y)){
            if(!openMore()){learn(0);finishLine(x);}
        }else if(zone(x,y)==:character){return characterPress();} // The line stays for the rest of its time.
        else{return false;}
        return changed();
    }
    // A question takes one answer. Holding the question itself puts it off: it waits behind the dots.
    (:extendedCode) function pressQuestion(x,y){
        if(answered>=0 || !shown){return false;}
        if(opened){
            if(turnPage()){readOn();}else{closeMore();}
            return changed();
        }
        if(canOpen() && hitMore(x,y)){openMore();return changed();}
        // Where a choice and the question meet, the choice counts.
        var index=hitChoice(x,y);
        if(index==-1 && remote && hitMore(x,y)){closeMore();return changed();}
        if(index==-2 && remote){return characterPress();}
        var online=remote;
        if(index<0 || !choose(index)){return false;}
        if(online){learn(0);}
        noteUntil=0;
        onChosen(index);
        return changed();
    }
    // With sync off the character and its own things still work.
    (:extendedCode) function offlinePress(x,y){
        var part=zone(x,y);
        if(part==:footerArea){return footerPress();}
        if(part==:character){return characterPress();}
        if(part==:scene){return scenePress(x,y);}
        if(part==null){return false;}
        msg(line(Rez.Strings.SyncPaused));return changed();
    }
    (:extendedCode) function characterPress(){
        var free=cue==null && !pending;
        recordGreeting(free);countPlay(0,null);
        if(free && outOfTouch(2700)){msg(line(Rez.Strings.CheckPhone));}
        react(free);
        return changed();
    }
    // Calling the character is a greeting as well.
    (:extendedCode) function scenePress(x,y){
        recordGreeting(cue==null && !pending);
        if(outOfTouch(2700)){msg(line(Rez.Strings.CheckPhone));}
        countPlay(comeTo(x,y)==true?1:2,null);
        return changed();
    }
    // The numbers are hidden while there is something to read, to answer or to pair.
    function pageAt(x,y){return linking || busy() || (cue!=null && !aside())?null:metricAt(x,y);}
    // Not every watch has every page.
    (:extendedCode) function openPage(type){
        try{Complications.exitTo(new Complications.Id(type));}catch(e){return false;}
        return true;
    }

    // ---- Muse's lasting mood ----

    var performance=null,planRev=0,pet=0,holdKey=null;
    // The next of a row of reactions to a hold: Muse's own while its mood lasts, from the first one on,
    // else the ones the face brings.
    (:extendedCode) function nextHold(own){
        var set=null;var key=null;
        var allowed=syncAllowed();
        if(allowed){
            if(performance==null){performance=newPerformance();}
            performance.refresh();planRev=storeRev;
        }
        if(allowed && performance.active(Time.now().value())){
            set=performance.holds();
            if(set!=null){key=performance.plan["startedAt"];}
        }
        if(holdKey!=key){holdKey=key;pet=0;}
        if(set==null){set=own;}
        if(set==null || set.size()==0){return null;}
        pet=(pet+1)%set.size();
        return set[(pet+set.size()-1)%set.size()];
    }

    // ---- The longer note ----

    // The message itself is page one of a longer one.
    function paged(){return cue["more"] instanceof Lang.String && answered<0;}
    (:extendedCode) function fold(dc,s,f,width){
        if(page!=null){return;}
        page=wrap(dc,s,f,width,false);
        // Narrower lines carry a stray last word along.
        if(page.size()>1 && page[page.size()-1].length()<3){page=wrap(dc,s,f,width-32,true);}
        if(leaf>=leaves()){leaf=0;}
    }
    // Pages share the lines evenly, so none is left with a single one.
    function leaves(){return page==null?1:(page.size()+pageRows()-1)/pageRows();}
    function perLeaf(){return (page.size()+leaves()-1)/leaves();}
    function onLeaf(){var left=page.size()-leaf*perLeaf();return left<perLeaf()?left:perLeaf();}
    (:extendedCode) function turnPage(){
        if(page==null || leaf+1>=leaves()){return false;}
        leaf++;return true;
    }
    (:extendedCode) function openMore(){
        if(!WristFace.openMore()){return false;}
        if(tried==null || !tried[0].equals(cue["id"])){tried=[cue["id"],0];}
        byHand=true;learn(1);return true;
    }
    // The screen went dark over an open note: the message and the page, for the next raise.
    var spot=null;
    (:extendedCode) function reopen(){
        if(spot!=null && cue!=null && spot[0].equals(cue["id"]) && cue["more"]!=null){opened=true;leaf=spot[1];readOn();}
        spot=null;
    }

    // ---- A line that waits ----

    // The dots leave after the wearer has opened the line three times and let it go each time. An
    // opening counts once, when it is over. One the screen cut off within three seconds goes on.
    var tried=readKey("opens"),byHand=false,owed=false,dimmed=false,backUntil=0;
    (:extendedCode) function settle(){
        if(!owed || tried==null || !syncAllowed() || !hasWatch()){return;}
        owed=false;tried[1]++;saveKey("opens",tried);
    }
    (:extendedCode) function showInbox(manual){
        if(cue==null && !linking){
            var now=Time.now().value();
            if(dimmed && now>=backUntil){dimmed=false;owed=false;}
            if(!dimmed){settle();retire();}
            else if(!manual && lit){
                var saved=readKey("lastText");
                if(saved!=null && tried!=null && saved["id"].equals(tried[0]) && saved["expiresAt"]>now && readKey("inbox")==null){
                    pending=false;recall=false;dimmed=false;byHand=true;replay(saved);reopen();return;
                }
            }
        }
        var had=cue;
        WristFace.showInbox(manual);
        if(cue==null || had!=null){return;}
        if(manual){
            if(tried==null || !tried[0].equals(cue["id"])){tried=[cue["id"],0];}
            backUntil=Time.now().value()+45;owed=true;byHand=true;
        }else{
            // A question opened by hand and cut off is back by itself.
            byHand=dimmed && tried!=null && tried[0].equals(cue["id"]);
            if(byHand){reopen();}
        }
        dimmed=false;
    }
    (:extendedCode) function retire(){
        if(tried==null || tried[1]<3){return;}
        var id=tried[0];tried=null;dropKey("opens");
        var item=readKey("inbox");
        if(item!=null && id.equals(item["id"])){saveKey("closedId",id);dropKey("inbox");reopenId=null;reopenUntil=0;}
        item=readKey("lastText");
        if(item!=null && id.equals(item["id"])){dropKey("lastText");}
    }

    // ---- Awake and asleep ----

    // The watch may show a face while it saves power, and a timer started then ends the face. So the
    // faces do not answer these four calls themselves: they start in awake() and stop in asleep().
    var moving=false;
    (:extendedCode) function onShow(){
        dirtyStore();
        traceVisibility(true);
        lit=!resting();
        if(lit){onExitSleep();}
        WatchUi.requestUpdate();
    }
    function onHide(){traceVisibility(false);onEnterSleep();}
    (:extendedCode) function onEnterSleep(){
        dirtyStore();
        if(moving){rememberLook();}
        asleep();moving=false;
        endSession();WatchUi.requestUpdate();
    }
    (:extendedCode) function onExitSleep(){
        dirtyStore();
        asleep();resumeSession();
        moving=true;awake();WatchUi.requestUpdate();
    }
    // What the wearer last saw, and when. The next round takes it along, so once in five minutes is enough.
    (:extendedCode) function rememberLook(){
        if(!syncAllowed() || !hasWatch()){return;}
        var look=shownLook(),last=readKey("look"),now=Time.now().value();
        if(look==null){if(last!=null){dropKey("look");}}
        else if(last==null || !look.equals(last[0]) || now-last[1]>=300 || now<last[1]){saveKey("look",[look,now]);}
    }
    // First in every onUpdate. A gap between updates is not sleep: only the watch says it saves power.
    function checkPower(){
        if(!lit){return;}
        if(!moving){if(resting()){onEnterSleep();}}
        else if(stalled && !resting()){asleep();awake();}
    }
    // Every timer of a face starts here. For a moment the watch may save power and not have said so.
    // The face then stands still, and moves again once the watch is awake.
    var stalled=false;
    function startTimer(timer,step,ms,again){
        stalled=false;
        try{timer.start(step,ms,again);}catch(e){stalled=true;}
    }
    // Older watches do not have the call.
    function resting(){return System has :getDisplayMode && System has :DISPLAY_MODE_HIGH_POWER && System.getDisplayMode()!=System.DISPLAY_MODE_HIGH_POWER;}
    // Sleep and hiding are distinct.
    (:extendedCode) function traceVisibility(visible){
        wristTrace(visible?"show":"hide",0);
        said={};dateStr=null;dayStr=null; // The language may have changed.
    }
    // Before anything moves. The pairing screen returns until the attempt ends.
    (:extendedCode) function resumeSession(){
        performance=null;lit=true;showed=false;foldedId=null;
        if(pairingPending()){linking=true;}
        collectMail();takeNext();
        if(syncOverdue()){schedule();}
        welcome();sayOutOfTouch();
        if(needsPairing()){var seen=readKey("wakes");saveKey("wakes",seen==null?1:seen+1);}
    }
    // The watch decides when the screen dims, and a hold does not put that off. A line opened just before
    // comes back on the next raise, and one cut off at once was not let go by the wearer.
    (:extendedCode) function endSession(){
        if(cue!=null && lit && byHand){
            dimmed=true;
            if(opened && answered<0){
                spot=[cue["id"],leaf];backUntil=Time.now().value()+45;
                if(cue["choices"]!=null){reopenId=cue["id"];reopenUntil=backUntil;}
            }
            if(System.getTimer()-started>=3000){settle();}
        }
        if(lit && !byHand){giveBack();}
        byHand=false;lit=false;linking=false;nextAt=0;
        if(remote){closeRemote();}
        clearCue();
    }

    // ---- Called by the view and the app ----

    var seenRev=0,lastSecond=-1,lastSync=null;
    // One probe per second. If the service stopped between writing a slot
    // and publishing its revision, still collect at the next five-second boundary.
    (:extendedCode) function probeStore(time){
        var revision=readKey("bgRev");
        if(revision!=lastSync){
            lastSync=revision;dirtyStore();
            if(syncEnabled()){collectMail();}
        }else if(lastSecond/5!=time/5){
            if(hasWatch()){collectMail();}
            else if(pairLine==null || hasMore()){dirtyStore();}
        }
        lastSecond=time;
    }
    // In every onUpdate while the screen is lit, before drawing.
    function updateSession(now,time){
        if(lastSecond!=time && syncEnabled()){probeStore(time);}
        expireCue(now,time);
        if(seenRev!=storeRev){
            seenRev=storeRev;
            // A transport receipt says nothing about the character's mood.
            if(readKey("replyReceipt")!=null){dropKey("replyReceipt");seenRev=storeRev;}
        }
        if(linking && hasWatch()){linking=false;}
        if(syncEnabled() && (performance==null || planRev!=storeRev)){
            if(performance==null){performance=newPerformance();}
            performance.refresh();planRev=storeRev;
        }
        if(!busy() && cue==null && !linking){
            var ready=now>=nextAt && now>=until;
            // Only the foreground writes next, count and inbox. Mail from a
            // separate background VM goes through collectMail above.
            if(inboxRev!=storeRev || ready!=inboxReady || (inboxDue>0 && time>=inboxDue)){
                if(ready){takeNext();}
                var rev=storeRev;
                // Only what has not been seen yet waits for the reaction. The dots are there at once.
                if(ready || readKey("inbox")==null || readKey("count")!=0){showInbox(false);}
                else{pending=false;recall=false;waitDue=0;}
                inboxReady=ready;
                inboxDue=dimmed && (waitDue==0 || backUntil<waitDue)?backUntil:waitDue;
                inboxRev=cue==null && storeRev==rev?rev:0;
            }
        }else if(!busy()){
            pending=false;recall=false;waitDue=0;inboxRev=0;
        }else{
            inboxRev=0;
        }
        if(linking){
            loadCode();
            if(scanning()){prepareScan();}
        }
        words=hint();
    }
    // Last in every onUpdate that drew the cue.
    function drewCue(){if(cue!=null){shown=true;markShown();}}
    // From onBackgroundData.
    (:extendedCode) function receive(data){
        dirtyStore();
        collectMail();
        if(data==null){return;}
        performance=null;
        if(data.equals("reset") && !hasWatch()){
            tried=null;owed=false;dimmed=false;byHand=false;spot=null;
            remote=false;clearCue();pending=false;recall=false;reopenId=null;noteUntil=0;
        }
        if(data.equals("linked") && linking){linking=false;msg(line(Rez.Strings.Linked));}
        cut=data.equals("offline");
        welcome();
    }
    // From onSettingsChanged.
    (:extendedCode) function applySettings(){
        dirtyStore();
        // Off ends the pairing: a break is for Muse to take. On again shows a new code at once. The watch only
        // learns what the phone last saved, so off and on in one go changes nothing.
        if(readKey("endsPair")==null){
            if(!syncAllowed() && hasWatch()){return;}
            saveKey("endsPair",true);
            if(syncAllowed()){finishOldView();}
        }
        if(!syncAllowed()){
            tried=null;owed=false;dimmed=false;byHand=false;spot=null;
            remote=false;clearCue();performance=null;pending=false;recall=false;linking=false;reopenId=null;noteUntil=0;
            forgetPairing();saveKey("off",true);
        }else if(readKey("off")!=null){dropKey("off");pairAgain();}
        else if(hasWatch() || readKey("attempt")!=null){schedule();}
    }
    // Rounds run every 5 minutes. A missing timer or three missed rounds means the timer was lost. The
    // first round of a pairing is late on purpose, and a wake must not bring it forward.
    (:extendedCode) function syncOverdue(){
        if(!syncAllowed() || (!hasWatch() && !awaitingPair())){return false;}
        var next=Background.getTemporalEventRegisteredTime();
        if(needsPairing() && next instanceof Time.Moment && next.value()>Time.now().value()){return false;}
        var last=Background.getLastTemporalEventTime();
        return next==null || (last!=null && Time.now().value()-last.value()>900);
    }
}
