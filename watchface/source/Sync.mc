import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.System;
import Toybox.Time;
import Toybox.Lang;
(:background) var storeRev=1,syncCached=null;
(:background) function dirtyStore(){storeRev++;syncCached=null;}
(:background) function readKey(k){return Application.Storage.getValue(k);}
(:background) function saveKey(k,v){dirtyStore();Application.Storage.setValue(k,v);}
(:background) function dropKey(k){dirtyStore();Application.Storage.deleteValue(k);}
// A background round can change the pairing before its callback reaches the
// foreground. Only rendering may reuse a setting between callbacks.
(:background) function syncAllowed(){return Application.Properties.getValue("winkSync")==true;}
function syncEnabled(){
    if(syncCached==null){syncCached=syncAllowed();}
    return syncCached;
}
(:background) function hasWatch(){return readKey("watch")!=null;}
(:background) function greetEnabled(){return syncAllowed() && Application.Properties.getValue("winkGreet")==true;}
// Only fixed labels and numeric codes go to the device log. No request data.
(:background) function wristTrace(event,code){
    try{System.println("WR1 "+Time.now().value().toString()+" "+event+" "+code.toString());}
    catch(e){} // Diagnostics must never interrupt delivery.
}
// Only the service advances this counter. Publish after committing every
// visible change, before sending another request or exiting the service.
// The counter survives unpairing so two different pairings cannot alias.
(:background :extendedCode) function publishChange(){
    var rev=readKey("bgRev");
    saveKey("bgRev",rev==null?1:rev+1);
}
// Everything tied to one pairing. The next pairing starts from a new device secret.
(:background :extendedCode) function forgetPairing(){
    var keys=["tickle","replyTiming","replyReceipt","open","opens","closedId","greetAt","lastText","performance",
              "watch","device","events","inbox","next","attempt","digits","ownCode","joined","syncedAt","look","wakes",
              "mail","picked","notice","private","public","seal","refused","acked","tries","played","told"];
    for(var i=0;i<keys.size();i++){dropKey(keys[i]);}
}
// Either process may see the phone's saved off switch first. A legacy pause
// without the switch marker leaves the pairing and pending answers intact.
(:background) function savedOff(){
    dropKey("greetAt");
    if(readKey("endsPair")!=null && readKey("off")==null){forgetPairing();saveKey("off",true);return true;}
    return false;
}
// Muse may redeem a code while the watch is out of reach. The credential waits a day at the relay,
// so rounds go on after the pairing screen has closed.
(:background) function awaitingPair(){
    var attempt=readKey("attempt");
    return readKey("device")!=null && attempt!=null && Time.now().value()<attempt+86400;
}
// One message at a time. A newer one takes the place of the last, seen or not. A question has two
// choices. Anything else is a line to read, and never answers for the wearer.
(:background :extendedCode) function newInbox(item){
    var choices=item["choices"];
    if(choices!=null && !(choices instanceof Array && choices.size()==2 && choices[0] instanceof Lang.String
            && choices[1] instanceof Lang.String && !choices[0].equals(choices[1]))){
        item.remove("choices");item.remove("replies");item.remove("reactions");
    }
    if(item["choices"]==null && item["durationSec"]==null){item["durationSec"]=8;}
    dropKey("next");dropKey("lastText");saveKey("count",0);saveKey("inbox",item);
}
(:background) function schedule(){
    if(!syncAllowed()){return;}
    var last=Background.getLastTemporalEventTime();
    var now=Time.now().value();
    if(last!=null && now<last.value()+300){now=last.value()+300;}
    try{Background.registerForTemporalEvent(new Time.Moment(now));}
    catch(e){
        try{Background.registerForTemporalEvent(new Time.Duration(300));}
        catch(later){wristTrace("timerFailed",0);}
    }
}
// The face alone writes "events", and the background round alone writes "acked", the marks of those that are
// through. Both may run at the same moment, and neither can save an old list over what the other has just added.
(:background) function markOf(event){
    if(event[1].equals("choice")){return event[0];}
    return event[2]["viewId"]+event[2]["state"]+(event.size()>4?"read":"");
}
(:background) function among(list,item){
    for(var i=0;list!=null && i<list.size();i++){if(item.equals(list[i])){return true;}}
    return false;
}
(:background :extendedCode) function waiting(){
    var all=readKey("events"),acked=readKey("acked"),left=[];
    for(var i=0;all!=null && i<all.size();i++){if(!among(acked,markOf(all[i]))){left.add(all[i]);}}
    return left;
}
// The events write commits a choice even if the face stops before clearing
// its inbox. Never offer or append a second answer for the same question.
(:background :extendedCode) function hasChoice(q,id){
    for(var i=0;q!=null && i<q.size();i++){
        if(q[i][1].equals("choice") && (id==null || id.equals(q[i][0]))){return true;}
    }
    return false;
}
// Compare a shortened lifetime to the tap, never to a later offline retry.
(:background :extendedCode) function blockedAt(id,at){
    var note=readKey("notice");
    return note!=null && id.equals(note[0]) && note[1]>=0 && note[1]<=at;
}
// When it happened comes with it. A choice keeps this local; a view reports it, since it may arrive much later.
function queueEvent(id,op,body){return addEvent([id,op,body,Time.now().value()]);}
(:extendedCode) function addEvent(event){
    var watch=readKey("watch");
    if(watch==null || !syncAllowed()){return false;}
    var queue=waiting();
    // Out of reach for long, only the latest displays are kept. An answer is never dropped.
    for(var i=0;i<queue.size() && queue.size()>=12;i++){
        if(queue[i][1].equals("view")){
            var rest=queue.slice(0,i);
            rest.addAll(queue.slice(i+1,queue.size()));
            queue=rest;i--;
        }
    }
    var choice=event[1].equals("choice");
    if(choice && (hasChoice(queue,event[0]) || blockedAt(event[0],event[3]))){return false;}
    queue.add(event);saveKey("events",queue);
    // Only the foreground writes this list. Undo just this append if the
    // service withdrew the question while the write was in progress.
    var blocked=choice && blockedAt(event[0],event[3]);
    if(blocked){saveKey("events",queue.slice(0,queue.size()-1));}
    // The service may have erased the pairing during either storage write.
    if(!watch.equals(readKey("watch"))){dropKey("events");return false;}
    return !blocked;
}
// The wearer held the line to say they have read it. It travels with the end of that display.
function queueRead(id,viewId){
    addEvent([id,"view",{"viewId"=>viewId,"state"=>"hidden"},Time.now().value(),true]);
}
(:background :extendedCode)
class Sync extends System.ServiceDelegate {
    var op="",sent,ran=0,greeting=null,device=null;
    var views=0,fetched=false;
    function initialize(){dirtyStore();ServiceDelegate.initialize();}
    // The first run after an upgrade can be a background round without a view.
    function enabled(){
        dirtyStore();
        if(!syncAllowed()){if(savedOff()){publishChange();}return false;}
        if(readKey("endsPair")==null){saveKey("endsPair",true);}
        return true;
    }
    function keepPolling(){
        if(syncAllowed() && (hasWatch() || awaitingPair())){
            try{Background.registerForTemporalEvent(new Time.Duration(300));}
            catch(e){wristTrace("timerFailed",0);} // The next wake restores a missing timer.
        }
    }
    // Where the wearer last saw the character. No request of its own: it goes along with the question for messages.
    function seenLook(){
        var look=readKey("look");
        return look==null?"":"&look="+look[0]+"&lookAt="+look[1];
    }
    // What the wearer did with the character today. See python/wrist_core.py, read_visit. No
    // number of Garmin's is in it.
    function playedToday(){
        var s="",day=readKey("played");
        if(day!=null && day[4]>=Time.today().value()){
            s+="&played="+day[0]+"."+day[1]+"."+day[2]+"&playedAt="+day[4];
            for(var i=0;i<day[3].size();i++){s+=(i==0?"&saw=":".")+day[3][i];}
        }
        return s;
    }
    // Rounds that ran since the last good one, without this one. After a long silence they tell a phone out of reach,
    // where the rounds go on and fail, from a face that was not running.
    function missed(){
        var n=readKey("tries");
        return n==null || n<2?"&missed=0":"&missed="+(n-1);
    }
    // Register the next round before the transfer. A round the system ends early still has a successor.
    function onTemporalEvent(){
        wristTrace("timer",0);keepPolling();
        var n=readKey("tries");
        saveKey("tries",n==null?1:n<999?n+1:n);
        pump();
    }
    function done(state){
        wristTrace("done."+state,ran);
        keepPolling(); // The credential may have arrived during this round.
        Background.exit(state);
    }
    function pump(){
        sent=null;device=readKey("device");
        if(!enabled()){done(readKey("off")!=null?"reset":"paused");return;}
        if(!greetEnabled()){dropKey("greetAt");}
        var token=readKey("watch");
        var path="interactions";
        var headers={"Content-Type"=>Communications.REQUEST_CONTENT_TYPE_JSON};
        var verb=Communications.HTTP_REQUEST_METHOD_GET;
        var body=null;
        if(token==null){
            if(!awaitingPair()){done("idle");return;}
            op="poll";path="pair/poll";body={"deviceSecret"=>device};
            // A face may make its own six digits and show them before any request.
            var own=readKey("ownCode");
            if(own!=null){body.put("code",own);}
            var open=readKey("public"); // For words that the relay cannot read. See Seal.mc.
            if(open!=null){body.put("key",open);}
            verb=Communications.HTTP_REQUEST_METHOD_POST;
        }else{
            headers["Authorization"]="Bearer "+token;
            var events=waiting();
            if(events.size()>0){
                // A choice is valid without a view receipt. Prioritize even legacy queues.
                var view=null;
                for(var i=0;i<events.size() && sent==null;i++){
                    var e=events[i];
                    if(e[1].equals("choice")){
                        // This VM can see the append before the face checks it again.
                        if(blockedAt(e[0],e.size()>3?e[3]:0)){acknowledge([markOf(e)],null);}
                        else{sent=e;}
                    }else if(view==null){view=e;}
                }
                // After a long time out of reach the displays share a round with the question for messages.
                if(sent==null && view!=null && (views<3 || fetched)){sent=view;views++;}
            }
            if(sent!=null){
                op=sent[1];body=sent[2];
                path+="/"+sent[0]+"/"+op;if(op.equals("view")){path+="?surface=face";if(sent.size()>3){path+="&at="+sent[3];}if(sent.size()>4){path+="&read=1";}}verb=Communications.HTTP_REQUEST_METHOD_PUT;
            }else if(fetched){
                done("sent");return;
            }else{
                // level says which names this face knows. See LEVEL in python/wrist_core.py.
                op="get";path+="?surface=face&express=1&sequence=1&branches=1&reactions=1&level=2"+seenLook()+playedToday()+missed();
            }
        }
        ran++;
        send(path,body,headers,verb);
    }
    // A choice may arrive while a request is in flight. Do not wait for another
    // timer or re-cache the question from a stale GET response.
    function pendingChoice(){return hasChoice(waiting(),null);}
    // A line that has been on screen, while the relay does not know that yet.
    function reported(id){
        var q=waiting();
        for(var i=0;i<q.size();i++){if(q[i][0].equals(id)){return true;}}
        return false;
    }
    // These events are done with. A mark goes once the face has taken its event off the list.
    function acknowledge(marks,cutoff){
        var all=readKey("events"),old=readKey("acked");
        for(var i=0;all!=null && i<all.size();i++){
            var e=all[i],mark=markOf(e);
            // A view may come back after the face has already taken the
            // question out of inbox. Retire only the matching late answer.
            if(cutoff!=null && e[1].equals("choice") && mark.equals(sent[0])
                    && (cutoff==0 || (e.size()>3 && e[3]>=cutoff))){marks.add(mark);}
            else if(among(old,mark) && !among(marks,mark)){marks.add(mark);}
        }
        saveKey("acked",marks);
    }
    // Whether a refusal ends this pairing. The relay says so in words. Something between it and the watch
    // can refuse as well, and a watch may pass on the number alone: that counts after an hour without one good reply.
    function ended(code,data){
        if(code!=401){if(readKey("refused")!=null){dropKey("refused");}return false;}
        if(data instanceof Dictionary && "unauthorized".equals(data["error"])){return true;}
        if(data!=null){dropKey("refused");return false;}
        var now=Time.now().value();
        var since=readKey("refused");
        if(since==null){since=[now,0];}
        since[1]++;saveKey("refused",since);
        return since[1]>=3 && now-since[0]>=3600;
    }
    // The relay will never take this event, so it must not hold up the ones behind it. A refusal in other
    // words than the relay's own, or one that asks to come back later, leaves the event where it is.
    function hopeless(code,data){
        if(code<400 || code>=500 || code==401 || code==403 || code==408 || code==425 || code==429){return false;}
        // Some phones pass on only the status of a permanent refusal.
        if(data==null){return code==400 || code==404 || code==409 || code==410 || code==413 || code==422;}
        if(!(data instanceof Dictionary) || !(data["error"] instanceof Lang.String)){return false;}
        return among(["invalid_json","invalid_content_length","invalid_body_size","expected_json_object",
            "interaction_not_found","choice_already_recorded","interaction_has_no_choices","view_not_shown",
            "previous_view_still_open","interaction_dismissed","interaction_expired","wrist_view_limit",
            "invalid_choice_index","invalid_view_event"],data["error"]);
    }
    // The wearer may start a new pairing while a request is in flight. Its reply, or its
    // refusal, belongs to the old pairing and must not touch the new one.
    function samePairing(){
        var current=readKey("device");
        return current==null?device==null:current.equals(device);
    }
    function send(path,body,headers,verb){
        wristTrace("send."+op,ran);
        try{Communications.makeWebRequest(BASE_URL+"/v1/muse/watch/"+path,body,
          {:headers=>headers,:method=>verb,:responseType=>Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON},method(:received));}
        catch(e){wristTrace("sendFailed",0);done("offline");}
    }
    function received(code as Number,data as Dictionary or String or Null) as Void {
        wristTrace("reply."+op,code);
        if(!enabled()){done(readKey("off")!=null?"reset":"paused");return;}
        // Publish the start of this short write before validating the device.
        // A foreground reissue either sees the marker or has already retired this device.
        var polling=op.equals("poll");
        if(polling){saveKey("pollWrite",System.getTimer());}
        try{applyReply(code,data);}
        finally{if(polling){dropKey("pollWrite");}}
    }
    function publish(item){
        if(item==null || item["expiresAt"]<=Time.now().value() || item["id"].equals(readKey("closedId"))){return;}
        var old=readKey("inbox");
        if(old!=null && item["id"].equals(old["id"])){return;}
        if(item["choices"]==null && reported(item["id"])){return;}
        if(!openWords(item)){wristTrace("unreadable",0);}
        else{saveKey("mail",item);}
    }
    function applyReply(code,data){
        if(!samePairing()){
            if(ran<5){pump();}else{done("replaced");}
            return;
        }
        if(ended(code,data)){
            forgetPairing();publishChange();done("reset");return;
        }
        if(op.equals("poll") && code==409 && (data==null || (data instanceof Dictionary && "code_taken".equals(data["error"])))){
            // Another watch holds the same digits. The face has to make new ones.
            dropKey("attempt");dropKey("digits");publishChange();done("unpaired");return;
        }
        if(op.equals("get") && pendingChoice()){
            // Even the last GET of this round can carry a different, short-lived message.
            if(code==200 && data instanceof Dictionary){
                var incoming=data["interaction"];
                if(incoming!=null && !reported(incoming["id"])){publish(incoming);}
                saveKey("syncedAt",Time.now().value());publishChange();
            }
            if(ran<5){pump();}else{done("queued");}
            return;
        }
        if(op.equals("greet")){
            if((code==200 || (code==422 && (data==null || (data instanceof Dictionary && ("invalid_intent".equals(data["error"]) || "invalid_revision".equals(data["error"])))))) && greeting==readKey("greetAt")){dropKey("greetAt");}
            if(ran<5 && pendingChoice()){pump();return;}
            done(code==200?"greeted":"later");return;
        }
        if(code==200 && data instanceof Dictionary){
            if(op.equals("poll")){
                if(data["credential"]!=null){
                    if(data["key"]!=null && readKey("private")!=null){agreeKeys(data["key"]);}
                    saveKey("watch",data["credential"]);dropKey("digits");dropKey("attempt");dropKey("ownCode");
                    saveKey("joined",true);publishChange(); // The face welcomes the assistant once.
                    if(ran<5){pump();}else{done("linked");}
                    return;
                }
                var attempt=readKey("attempt");
                var last=readKey("digits");
                if(attempt==null || attempt<=Time.now().value() || (last!=null && !last["code"].equals(data["code"]))){
                    // One code per attempt. A different one means the last ran out unused, whatever the
                    // watch's clock says. Do not keep asking for new ones.
                    dropKey("attempt");dropKey("digits");publishChange();done("unpaired");return;
                }
                saveKey("digits",data);
                // Keep the screen for as long as the code works.
                if(data["expiresAt"]!=null && data["expiresAt"]>attempt){saveKey("attempt",data["expiresAt"]);}
                publishChange();done("pair");return;
            }
            if(op.equals("get")){
                fetched=true;
                dropKey("tries");
                if(data.hasKey("performance")){
                    var plan=data["performance"];
                    if(plan==null){dropKey("performance");}
                    else{saveKey("performance",plan);}
                }
                publish(data["interaction"]);
                saveKey("syncedAt",Time.now().value());publishChange();
                greeting=readKey("greetAt");
                if(greeting!=null && (!greetEnabled() || Time.now().value()-greeting>=86400)){
                    dropKey("greetAt");greeting=null;
                }
                if(greeting!=null && data["intentRevision"]!=null && ran<5 && greetEnabled()){
                    op="greet";
                    var payload={"revision"=>data["intentRevision"],
                        "value"=>{"intent"=>"greet","occurredAt"=>greeting}};
                    var h={"Content-Type"=>Communications.REQUEST_CONTENT_TYPE_JSON,
                        "Authorization"=>"Bearer "+readKey("watch")};
                    ran++;
                    send("presence/intent",payload,h,Communications.HTTP_REQUEST_METHOD_PUT);
                    return;
                }
                if(ran<5 && waiting().size()>0){pump();return;}
                done("linked");return;
            }
        }else if(!hopeless(code,data)){
            if(op.equals("view") && ran<5 && pendingChoice()){pump();return;}
            done("offline");return;
        }
        if(sent==null){done("offline");return;}
        var choice=op.equals("choice"),id=sent[0];
        var cutoff=code==410 || code==404?0:(code==200 && data instanceof Dictionary?data["expiresAt"]:null);
        if(choice){
            if(code==200 && (!id.equals(data["id"]) || data["choiceIndex"]!=sent[2]["choiceIndex"] || data["answeredAt"]==null)){
                done("offline");return;
            }
            // Last delivery only, with no question, answer, or pairing identifiers.
            saveKey("replyTiming",[sent.size()>3?sent[3]:null,code==200?data["answeredAt"]:null,Time.now().value(),code]);
            saveKey("closedId",id);saveKey("replyReceipt",code);
            // A successful receipt closes the question too, but is not a
            // withdrawal if the face is still confirming its own append.
            cutoff=code==200?-1:0;
        }
        var inbox=readKey("inbox");
        if(cutoff!=null && inbox!=null && inbox["id"].equals(id) && cutoff<inbox["expiresAt"]){
            // The retained shown receipt cannot reverse a successful choice.
            var note=readKey("notice");
            if(note==null || note[1]!=-1 || !id.equals(note[0])){saveKey("notice",[id,cutoff]);}
        }
        var marks=[markOf(sent)];
        if(choice){
            // Of the views still waiting for this question, only the first display says anything new.
            var queue=waiting(),seen=false;
            for(var j=0;j<queue.size();j++){
                var e=queue[j];
                if(!e[0].equals(id) || !e[1].equals("view")){continue;}
                if(!seen && e[2]["state"].equals("shown")){seen=true;}else{marks.add(markOf(e));}
            }
        }
        // Commit invalidations before publishing, even for a different inbox.
        acknowledge(marks,choice?null:cutoff);
        if(choice || inbox!=null){publishChange();}
        if(ran<5){pump();}else{done("sent");}
    }
}
