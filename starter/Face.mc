import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// A whole watch face in one file. Its character is a round blob drawn with circles. Talking, pairing, long presses and
// saving power are in WristController.mc: this file only says where things are, draws them and moves.
// Yours to change first: ACTIONS, GESTURES and drawCharacter().

(:background)
class FaceApp extends Application.AppBase {
    var face;
    function initialize(){AppBase.initialize();}
    function getServiceDelegate(){return [new Sync()];}
    (:typecheck(disableBackgroundCheck))
    function getInitialView(){face=new Face();return [face,new Keys(face)];}
    (:typecheck(disableBackgroundCheck))
    function onSettingsChanged() as Void {if(face!=null){face.applySettings();WatchUi.requestUpdate();}}
    (:typecheck(disableBackgroundCheck))
    function onBackgroundData(data){if(face!=null){face.receive(data);WatchUi.requestUpdate();}}
}
class Keys extends WatchUi.WatchFaceDelegate {
    var face;
    function initialize(view){WatchFaceDelegate.initialize();face=view;}
    function onPress(e as WatchUi.ClickEvent) as Boolean {
        var at=e.getCoordinates();
        return face.press(at[0],at[1]);
    }
}
// The mood that Muse gave. resolve() runs every second, so it only takes the name down.
class Mood extends WristPlan {
    var action=null;
    function resolve(expression,name){action=name;}
    function holds(){
        var given=plan["hold"],out=[];
        if(!(given instanceof Array)){return null;}
        for(var i=0;i<given.size();i++){out.add(given[i]["action"]);}
        return out;
    }
}

// The same names as in "actions" of this face in cloudflare/faces.mjs. The first one is how it is when nothing happens.
const ACTIONS=["sit","wave","tilt","jump","nap","walk"];
// The action for each of the five reactions, as in "gestures" there.
const GESTURES={"greet"=>"wave","tease"=>"tilt","celebrate"=>"jump","relax"=>"nap","leave"=>"walk"};
// For the simulator: true plays every action in turn with its name, first alone, then with a question and two answers.
// Set it back to false before the face goes on a watch.
const PREVIEW=false;

class Face extends WristController {
    const STEP=100,LONG=24;             // An action has 24 pictures of 100 ms, then the character sits again.
    const PAPER=0xFFF3DC,INK=0x2B2B3A,BODY=0xFF8A5C,CARD=0xFFFFFF;
    var small=Graphics.FONT_XTINY,timer=new Timer.Timer();
    var action=ACTIONS[0],at=0,turn=0,joy=false,played=null,half=0,size=454;

    function initialize(){WristController.initialize();lit=false;size=System.getDeviceSettings().screenWidth;}
    function px(n){return n*size/454;}  // Everything is laid out for 454 pixels and fits every round watch.

    // ---- Where things are. x and y are pixels of this watch. ----

    function zone(x,y){return y<px(150)?:header:(:character);}
    function hitChoice(x,y){
        if(y<px(220) || y>px(360)){return -1;}
        return x<px(160)?0:(x>px(294)?1:-2);
    }
    function hitMore(x,y){return y>=px(85) && y<px(215);}
    function hitWords(x,y){return (x-size/2).abs()<=half+px(20) && y>=px(140) && y<px(210);}

    // ---- Moving ----

    function newPerformance(){return new Mood();}
    function play(name){action=ACTIONS.indexOf(name)<0?ACTIONS[0]:name;at=0;WatchUi.requestUpdate();}
    function step() as Void {
        at++;
        if(PREVIEW){if(at>=LONG){turn++;play(ACTIONS[turn%ACTIONS.size()]);}WatchUi.requestUpdate();return;}
        if(!action.equals(ACTIONS[0]) && at>=LONG){action=ACTIONS[0];at=0;}
        // Sitting still needs few pictures, and few pictures save the battery.
        if(!action.equals(ACTIONS[0]) || at%5==0){WatchUi.requestUpdate();}
    }
    function awake(){startTimer(timer,method(:step),STEP,true);play(joy?GESTURES["celebrate"]:ACTIONS[0]);joy=false;}
    function asleep(){timer.stop();action=ACTIONS[0];at=0;}
    function react(free){
        var next=nextHold(free?[GESTURES["greet"],GESTURES["celebrate"],GESTURES["tease"]]:[GESTURES["tease"]]);
        if(next!=null){play(next);}
    }
    function onChosen(index){var g=selectedGesture();play(GESTURES[g==null?"tease":g]);}
    function onMoment(moment){if(moment==:welcome){if(moving){play(GESTURES["celebrate"]);}else{joy=true;}}}
    function presentCue(item){if(item["action"]!=null){play(item["action"]);}}
    // A mood lasts for hours. Each action of it is played once, when it begins.
    function playMood(now){
        if(cue!=null || linking || performance==null || !performance.active(now)){return;}
        var key=performance.plan["startedAt"]+"/"+performance.action;
        if(!key.equals(played)){played=key;play(performance.action);}
    }

    // ---- Drawing ----

    function ink(dc,c){dc.setColor(c,Graphics.COLOR_TRANSPARENT);}
    function txt(dc,x,y,font,s,c){ink(dc,c);dc.drawText(x,y,font,s,Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER);}
    function card(dc,x,y,w,h){ink(dc,CARD);dc.fillRoundedRectangle(x-w/2,y-h/2,w,h,px(18));}

    // The character. On 454 pixels it has x 142 to 312 and y 200 to 385 for itself, between the bubble, the two answers
    // and the date. What goes beyond is behind them. `at` counts the pictures of an action.
    function drawCharacter(dc){
        var x=size/2,y=px(300),r=px(62),swing=Math.sin(at*Math.PI/6),closed=action.equals("nap") || (at%40>36);
        if(action.equals("jump")){y-=(px(46)*swing).abs();}
        else if(action.equals("walk")){x+=px(70)*Math.sin(at*Math.PI/12);y-=(px(6)*swing).abs();}
        else if(action.equals("tilt")){x+=px(14)*swing;}
        else if(action.equals("nap")){y+=px(10);}
        ink(dc,BODY);dc.fillCircle(x,y,r);
        dc.fillCircle(x-px(38),y-px(52),px(18));dc.fillCircle(x+px(38),y-px(52),px(18));
        if(action.equals("wave")){dc.fillCircle(x+px(70),y-px(24)+px(14)*swing,px(16));}
        ink(dc,INK);
        var lean=action.equals("tilt")?px(8)*swing:0;
        for(var side=-1;side<2;side+=2){
            if(closed){dc.fillRectangle(x+side*px(22)-px(8),y-px(8),px(16),px(4));}
            else{dc.fillCircle(x+side*px(22)+lean,y-px(8),px(7));}
        }
        dc.fillRoundedRectangle(x-px(8)+lean,y+px(16),px(16),px(5),px(2));
        if(action.equals("nap")){txt(dc,x+px(74),y-px(60),small,"z z",INK);}
    }
    function drawTime(dc,now,large){
        var s=clock(now.hour,now.min,System.getDeviceSettings().is24Hour);
        txt(dc,size/2,px(large?92:42),large?Graphics.FONT_NUMBER_MEDIUM:small,s,INK);
    }
    // The dark screen: only the time, in gray, in another place every minute so that no pixel burns in.
    function drawDim(dc,now){
        txt(dc,size/2+px(now.min%3-1)*8,size/2+px(now.min%5-2)*8,Graphics.FONT_NUMBER_MEDIUM,
            clock(now.hour,now.min,System.getDeviceSettings().is24Hour),0x8A8A8A);
    }
    // The six digits for Muse, and where to begin the first time.
    function drawPairing(dc){
        var code=shownCode(),fault=trouble();
        card(dc,size/2,px(235),px(360),px(210));
        if(code==null){txt(dc,size/2,px(235),small,line(Rez.Strings.Checking),INK);}
        else{
            txt(dc,size/2,px(168),small,line(Rez.Strings.GiveCode),INK);
            txt(dc,size/2,px(235),Graphics.FONT_NUMBER_MILD,code,INK);
            txt(dc,size/2,px(302),small,line(Rez.Strings.First),INK);
        }
        if(fault!=null){txt(dc,size/2,px(380),small,fault,INK);}
    }
    function drawBubble(dc,s){
        half=dc.getTextWidthInPixels(s,small)/2+px(16);
        card(dc,size/2,px(174),half*2,px(48));txt(dc,size/2,px(174),small,s,INK);
    }
    function drawMessage(dc){
        var parts=rows(dc,displayText(),small,px(300)),n=parts.size(),high=px(36);
        card(dc,size/2,px(150),px(330),high*n+px(26));
        for(var i=0;i<n;i++){txt(dc,size/2,px(150)+high*(2*i-n+1)/2,small,parts[i],INK);}
        for(var j=0;cue["choices"]!=null && j<2;j++){
            if(answered>=0 && answered!=j){continue;}
            var x=j==0?px(82):px(372);
            card(dc,x,px(290),px(120),px(72));txt(dc,x,px(290),small,cue["choices"][j],INK);
        }
        if(paged()){fold(dc,cue["more"],small,px(300));}
    }
    // A longer note, opened by holding the message.
    function drawNote(dc){
        fold(dc,cue["more"],small,px(300));
        card(dc,size/2,px(240),px(340),px(36)*pageRows()+px(40));
        for(var i=0;i<onLeaf();i++){txt(dc,size/2,px(150+i*36),small,page[leaf*perLeaf()+i],INK);}
    }
    function drawPreview(dc,now){
        var asks=(turn/ACTIONS.size())%2==1;
        drawCharacter(dc);drawTime(dc,now,!asks);
        if(asks){cue={"text"=>"Sneak out with me?","choices"=>["Go!","Nah"]};drawMessage(dc);cue=null;}
        txt(dc,size/2,px(400),small,action,INK);
    }
    function onUpdate(dc){
        checkPower();                   // First, always.
        var now=Time.Gregorian.info(Time.now(),Time.FORMAT_SHORT);
        dc.setColor(0,0);dc.clear();
        if(!lit){drawDim(dc,now);return;}
        updateSession(System.getTimer(),Time.now().value());   // Then this. It fills cue, words and linking.
        playMood(Time.now().value());
        dc.setAntiAlias(true);
        ink(dc,PAPER);dc.fillCircle(size/2,size/2,size/2);
        if(PREVIEW){drawPreview(dc,now);return;}
        if(linking){drawTime(dc,now,false);drawPairing(dc);return;}
        if(!opened){drawCharacter(dc);}
        if(cue==null || aside() || cue["text"]==null){
            drawTime(dc,now,true);
            if(words!=null){drawBubble(dc,words);}else if(hasMore()){drawBubble(dc,"...");}
            if(words==null && !hasMore()){txt(dc,size/2,px(400),small,dateLine(now),INK);}
        }else{
            if(opened){drawNote(dc);}else{drawMessage(dc);}
            var hint=holdHint();
            drawTime(dc,now,false);
            if(hint!=null){txt(dc,size/2,px(400),small,hint,INK);}
        }
        drewCue();                      // Last, when the message has been drawn.
    }
}
