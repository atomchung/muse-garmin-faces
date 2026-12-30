import Toybox.Graphics;

// Where a message breaks. A face passes its own font and width and draws the lines.

// Keep words and numbers whole, and closing punctuation off the start of a line.
(:extendedCode) function canBreak(chars,i){
    var a=chars[i-1].toNumber();
    var b=chars[i].toNumber();
    return !(a>32 && a<127 && b>32 && b<127) && "，。？！、：；）」』…?!,.ーぁぃぅぇぉっゃゅょァィゥェォッャュョ".find(chars[i].toString())==null;
}
// The vector fonts have accents but no Chinese, Japanese or symbols. Those need the watch's own font.
function useDeviceFont(s){
    var chars=s.toCharArray();
    for(var i=0;i<chars.size();i++){if(chars[i].toNumber()>=0x2100){return true;}}
    return false;
}
// Where a spaced line breaks: after a sentence, else at the space nearest the middle. 0 keeps one line.
(:extendedCode) function splitAt(s){
    var chars=s.toCharArray();
    var best=0,n=chars.size();
    for(var i=1;i<n-1;i++){
        if(chars[i].toNumber()!=32){continue;}
        // Character codes of . ? !
        var c=chars[i-1].toNumber();
        if((c==46||c==63||c==33) && i<=15 && n-i<=18){return i;}
        if(best==0 || (2*i-n).abs()<(2*best-n).abs()){best=i;}
    }
    return n>15?best:0;
}
// One to three lines for a message without spaces.
(:extendedCode) function rows(dc,s,f,room){
    if(dc.getTextWidthInPixels(s,f)<=room){return [s];}
    var best=0,score=99999;
    var chars=s.toCharArray();
    var n=s.length();
    for(var i=1;i<n;i++){
        var a=dc.getTextWidthInPixels(s.substring(0,i),f);
        if(a>room){break;}
        if(!canBreak(chars,i)){continue;}
        var b=dc.getTextWidthInPixels(s.substring(i,n),f);
        if(b>room){continue;}
        // Even lines, but a line that ends with its clause reads better.
        var gap=(a-b).abs();
        if("，。？！、：；…?!,.".find(chars[i-1].toString())!=null){gap-=150;}
        if(gap<score){best=i;score=gap;}
    }
    if(best>0){return [s.substring(0,best),s.substring(best,n)];}
    var one=(n+1)/3;
    var two=n-one;
    if(!canBreak(chars,one)){one++;}
    if(!canBreak(chars,two)){two++;}
    return [s.substring(0,one),s.substring(one,two),s.substring(two,n)];
}
// All lines of a longer note. In narrow lines closing punctuation may hang past the edge.
(:extendedCode) function wrap(dc,s,f,width,narrow){
    var out=[];
    var chars=s.toCharArray();
    var n=s.length();
    var from=0;
    while(from<n && out.size()<12){
        var to=from+1;
        while(to<n && dc.getTextWidthInPixels(s.substring(from,to+1),f)<=width){to++;}
        if(narrow && to<n && !canBreak(chars,to)){to++;}
        if(to<n){
            var cut=to;
            while(cut>from+1 && !canBreak(chars,cut)){cut--;}
            if(cut>from+1){to=cut;}
        }
        out.add(s.substring(from,to));
        from=to;
        while(from<n && chars[from].toNumber()==32){from++;}
    }
    return out;
}
