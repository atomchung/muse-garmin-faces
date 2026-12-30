import Toybox.WatchUi;
import Toybox.System;
import Toybox.Cryptography;
import Toybox.Time;

// Input and delivery rules are independent of character art, motion and layout.
(:extendedCode) function recordGreeting(available){
    if(!available || !greetEnabled() || readKey("watch")==null){return;}
    var item=readKey("inbox");
    var now=Time.now().value();
    if(item!=null && item["expiresAt"]>now){return;}
    saveKey("greetAt",now);
    schedule();
}
function closeOpen(){dropKey("open");}
// Only the foreground moves mail into the visible slots. Acknowledging its ID
// cannot erase a different message published while this one is being read.
(:extendedCode) function collectMail(){
    var note=readKey("notice");
    if(note!=null){
        var visible=readKey("inbox");
        if(visible!=null && note[0].equals(visible["id"]) && note[1]<visible["expiresAt"]){
            if(note[1]<=Time.now().value()){dropKey("inbox");}
            else{visible["expiresAt"]=note[1];saveKey("inbox",visible);}
        }
    }
    var item=readKey("mail");
    if(item==null || !hasWatch()){return;}
    var id=item["id"];
    if(id.equals(readKey("picked")) || item["expiresAt"]<=Time.now().value()){return;}
    if(readKey("open")==null){newInbox(item);}else{saveKey("next",item);}
    saveKey("picked",id);
}
(:extendedCode) function takeNext(){
    var next=readKey("next");
    if(next==null){return;}
    if(next["expiresAt"]<=Time.now().value()){dropKey("next");}
    else if(readKey("open")==null){newInbox(next);}
}
(:extendedCode) function queueChoice(id,index){
    // Validate exactly the second recorded on the event, including midnight.
    var at=Time.now().value(),item=readKey("inbox");
    if(item!=null && id.equals(item["id"]) && at>=item["expiresAt"]){return false;}
    if(!addEvent([id,"choice",{"choiceIndex"=>index},at])){return false;}
    dropKey("replyReceipt");
    // A newer delivery belongs to the next view.
    var current=readKey("inbox");
    if(current!=null && id.equals(current["id"])){dropKey("inbox");}
    var shown=readKey("open");
    if(shown!=null && id.equals(shown[0])){closeOpen();}
    schedule();return true;
}
// What the wearer did with the character today: poked it (0), fed it (1), called it over (2), or saw something swim by.
// The next round tells Muse. Nothing that follows from heart rate, steps, sleep or energy may be counted here.
(:extendedCode) function countPlay(kind,sight){
    if(!syncAllowed() || !hasWatch()){return;}
    var now=Time.now().value(),day=readKey("played");
    if(day==null || day[4]<Time.today().value()){day=[0,0,0,[],0];}
    if(sight==null){if(day[kind]<9999){day[kind]++;}}
    else if(!among(day[3],sight)){day[3].add(sight);}
    day[4]=now;saveKey("played",day);
}
class WristPlan {
    var plan=null,selected=null;
    (:extendedCode) function refresh(){
        plan=readKey("performance");selected=null;
        if(plan!=null && plan["stages"]==null){selected=plan;resolve(plan["expression"],plan["action"]);}
    }
    function resolve(expression,action){}
    // Muse's own reactions to a held character, in the face's own terms, or null.
    function holds(){return null;}
    function active(seconds){
        if(plan==null || plan["expiresAt"]==null || seconds>=plan["expiresAt"]){return false;}
        if(plan["stages"]==null){return true;}
        var end=plan["startedAt"];
        if(end==null || seconds<end){return false;}
        for(var i=0;i<plan["stages"].size();i++){
            var stage=plan["stages"][i];
            end+=stage["duration"];
            if(seconds<end){
                if(selected!=stage){selected=stage;resolve(stage["expression"],stage["action"]);}
                return true;
            }
        }
        return false;
    }
}

(:extendedCode) function uid() {
    var bytes=Cryptography.randomBytes(16);
    var str="v";
    for(var i=0;i<16;i++){ str+=bytes[i].format("%02x"); }
    return str;
}

// Shared message lifecycle. Subclasses supply artwork and hit testing.
class WristFace extends WatchUi.WatchFace {
    var cue,remote=false,shown=false,viewId,linking=false,answered=-1;
    var recall=false,replaying=false,opened=false;
    var pending=false,reopenId=null,reopenUntil=0,started=0,until=0;
    var waitDue=0,inboxRev=0,inboxReady=false,inboxDue=0;
    function initialize(){WatchFace.initialize();}
    // A face ends whatever it was playing out.
    function resetReaction(){}
    // A face takes the expression and the action of a message.
    function presentCue(item){}
    // The lines of an open note, and the page of them on screen. See WristController.fold.
    var page=null,leaf=0;
    function reset(){page=null;leaf=0;resetReaction();}
    function clearCue(){
        reset();
        replaying=false;opened=false;cue=null;remote=false;shown=false;viewId=null;answered=-1;until=0;inboxRev=0;
    }
    (:extendedCode) function selectedGesture(){
        if(cue==null || answered<0 || answered>1){return null;}
        var pair=cue["reactions"];
        if(!(pair instanceof Toybox.Lang.Array) || cue["choices"]==null || pair.size()!=cue["choices"].size()){return null;}
        var g=pair[answered];
        if(!(g instanceof Toybox.Lang.String)){return null;}
        if(g.equals("greet") || g.equals("tease") || g.equals("celebrate") || g.equals("relax") || g.equals("leave")){return g;}
        return null;
    }
    function replyLine(){
        if(cue==null || answered<0){return null;}
        var lines=cue["replies"];
        if(!(lines instanceof Toybox.Lang.Array) || cue["choices"]==null || lines.size()!=cue["choices"].size()){return null;}
        var line=lines[answered];
        if(!(line instanceof Toybox.Lang.String) || line.length()==0 || line.length()>24){return null;}
        return line;
    }
    function displayText(){
        var line=replyLine();
        return line==null?cue["text"]:line;
    }
    (:extendedCode) function choose(index){
        if(cue==null || cue["choices"]==null || !shown || answered>=0 || index<0 || index>=cue["choices"].size()){return false;}
        if(remote){
            collectMail(); // A withdrawal can precede its background callback.
            if(!syncAllowed() || !currentQuestion()){closeRemote();return false;}
            if(!queueChoice(cue["id"],index)){closeRemote();return false;}
            reopenId=null;reopenUntil=0;
        }
        remote=false;viewId=null;answered=index;
        started=System.getTimer();until=started+(replyLine()==null?3800:5000);
        return true;
    }
    (:extendedCode) function closeRemote(){
        if(viewId!=null){
            wristTrace("hidden",0);
            if(taken){queueRead(cue["id"],viewId);}
            else{queueEvent(cue["id"],"view",{"viewId"=>viewId,"state"=>"hidden"});}
            var cached=readKey("inbox");
            if(cached!=null && cue["id"].equals(cached["id"]) && (cue["choices"]==null || Time.now().value()>=cue["expiresAt"])){
                dropKey("inbox");
            }
            closeOpen();
            schedule();
        }
        clearCue();
    }
    // The wearer held a line without choices: they have read it, now or on a second look. It does
    // not come back.
    var taken=false;
    // Until then the character reacts to a hold. A message that waits comes right after, without another raise.
    var nextAt=0;
    (:extendedCode) function reactFirst(){nextAt=System.getTimer()+2000;}
    (:extendedCode) function takeLine(){
        reactFirst();
        if(remote){taken=true;closeRemote();taken=false;}
        else{
            var id=cue["id"];var view=cue["view"];
            clearCue();
            if(view!=null){queueRead(id,view);schedule();}
        }
        dropKey("lastText");recall=false;
    }
    function hasMore(){return pending || recall;}
    // A message may carry a longer note. Holding its bubble opens the note, holding again
    // turns the page, and after the last page returns to the clock.
    function canOpen(){return cue!=null && shown && answered<0 && cue["more"] instanceof Toybox.Lang.String;}
    (:extendedCode) function openMore(){
        if(!canOpen()){return false;}
        if(cue["choices"]==null){
            // The relay closes a statement within seconds. Read on from a copy.
            if(remote){var item=cue;closeRemote();replay(item);}
        }
        opened=true;readOn();return true;
    }
    // Every page folds by itself.
    (:extendedCode) function readOn(){until=System.getTimer()+30000;}
    // Leaves the message waiting behind its three dots. A question must not reopen by itself.
    (:extendedCode) function closeMore(){
        reactFirst();
        if(!remote){clearCue();return;}
        var id=cue["id"];
        closeRemote();
        reopenId=null;reopenUntil=0;
        var left=readKey("inbox");
        if(left==null || !left["id"].equals(id)){return;}
        var n=readKey("count");
        if(n==null || n<2){saveKey("count",2);}
    }
    function replayEnded(seconds){
        return replaying && (!hasWatch() || (!opened && seconds>=cue["expiresAt"]));
    }
    // A line to read. It leaves by itself, whether the wearer holds it or not.
    function readable(){return cue["choices"]==null && cue["text"]!=null;}
    // The relay closes a line within seconds of its first display, and that may come back while it is still read.
    function withdrawn(){return readable()?!hasWatch():!currentQuestion();}
    function expireCue(now,time){
        if(replayEnded(time) || (until>0 && now>=until) || (remote && (time>=cue["expiresAt"] || withdrawn()))){
            if(remote && cue["choices"]!=null){foldedId=cue["id"];reopenId=null;reopenUntil=0;}
            if(remote){closeRemote();}else{clearCue();}
        }
    }
    (:extendedCode) function replay(item){
        reset();cue=item;remote=false;replaying=true;shown=false;
        started=System.getTimer();until=started+LINE_MS;showed=true;
        presentCue(cue);
    }
    // A line shows by itself on two raises, once on each. After that it waits behind the dots.
    const LINE_RAISES=2,LINE_MS=10000,ASK_MS=20000;
    // A question that folded by itself. It stays behind the dots until the next raise.
    var foldedId=null;
    var showed=false;
    // The screen may light up when nobody looks. A message cut off at once has not had its turn.
    (:extendedCode) function giveBack(){
        var n=readKey("count");
        if(cue!=null && cue["id"]!=null && shown && answered<0 && !opened && n!=null && n>0 && System.getTimer()-started<3000){saveKey("count",n-1);}
    }
    (:extendedCode) function showInbox(manual){
        pending=false;recall=false;waitDue=0;
        if(!syncAllowed() || cue!=null || linking){return;}
        collectMail();
        var inbox=readKey("inbox");
        if(inbox==null){
            var saved=readKey("lastText");
            if(saved==null){return;}
            if(saved["expiresAt"]<=Time.now().value() || !hasWatch()){
                dropKey("lastText");return;
            }
            var times=readKey("count");
            if(times==null){times=LINE_RAISES;}
            if(!manual && (showed || times>=LINE_RAISES)){recall=true;waitDue=saved["expiresAt"];return;}
            if(!manual){saveKey("count",times+1);}
            replay(saved);
            return;
        }
        if(!hasWatch() || inbox["expiresAt"]<=Time.now().value()
                || (inbox["choices"]!=null && hasChoice(readKey("events"),inbox["id"]))){dropKey("inbox");return;}
        var count=readKey("count");
        if(manual && inbox["choices"]!=null){
            reopenId=inbox["id"];reopenUntil=Time.now().value()+45;
        }
        var resume=reopenId!=null && inbox["id"].equals(reopenId) && Time.now().value()<reopenUntil;
        if(!manual && !resume && inbox["choices"]!=null && (inbox["id"].equals(foldedId) || (count!=null && count>=2))){pending=true;waitDue=inbox["expiresAt"];return;}
        if(!manual && until>System.getTimer()){return;}
        reset();until=0;cue=inbox;remote=true;started=System.getTimer();answered=-1;
        presentCue(cue);
        // Without words it is a short act.
        if(readable()){until=started+LINE_MS;showed=true;}
        else{until=started+(cue["choices"]!=null?ASK_MS:cue["durationSec"]*1000);}
    }
    (:extendedCode) function markShown(){
        if(!remote || viewId!=null || !syncAllowed() || !hasWatch()){return;}
        // A withdrawal can also land between presenting a question and drawing it.
        if(cue["choices"]!=null && blockedAt(cue["id"],Time.now().value())){
            collectMail();clearCue();return;
        }
        viewId=uid();
        // Save the original expiry before a view receipt shortens the relay window.
        if(cue["choices"]==null && cue["text"]!=null){
            cue["view"]=viewId;
            saveKey("lastText",cue);
            saveKey("closedId",cue["id"]);
        }else{dropKey("lastText");}
        var n=readKey("count");
        if(n==null){n=0;}
        saveKey("count",n+1);
        wristTrace("shown",n+1);
        saveKey("open",[cue["id"],viewId]);
        queueEvent(cue["id"],"view",{"viewId"=>viewId,"state"=>"shown"});
        schedule();
    }
    // Something from Muse is still to be read or answered. The dark screen may show that, never the words.
    (:extendedCode) function unread(){
        inboxRev=0;
        if(!syncAllowed() || !hasWatch()){return false;}
        collectMail();
        var now=Time.now().value(),item=readKey("next");
        if(item!=null && item["expiresAt"]>now){return true;}
        item=readKey("inbox");
        if(item==null){item=readKey("lastText");}
        return item!=null && item["text"]!=null && item["expiresAt"]>now;
    }
    function currentQuestion(){
        var cached=readKey("inbox");
        return cached!=null && hasWatch() && cached["id"].equals(cue["id"]) && cached["expiresAt"]>Time.now().value();
    }
}
