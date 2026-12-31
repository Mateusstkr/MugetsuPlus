package mugetsu {
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.net.LocalChat;
    import flash.net.SharedObject;
    import flash.text.*;
    import flash.utils.Timer;

    public final class ChatTranslator extends Sprite {
        private static var active:ChatTranslator;
        private static const codes:Array=["pt","en","es","fr","it","de","off"];
        private static const names:Array=["Português","Inglês","Espanhol","Francês","Italiano","Alemão","Original"];
        private var chat:Object;
        private var bar:MovieClip;
        private var prefs:SharedObject;
        private var enabled:Boolean=false;
        private static const RECEIVE_LANGUAGE:String="pt";
        private var outgoingLang:int=1;
        private var popup:Sprite;
        private var queue:Array=[];
        private var running:Object;
        private var clock:Timer=new Timer(65);
        private var last:Object;
        private var modern:Boolean;
        private var field:TextField;
        private var send:DisplayObject;
        private var heightPx:Number;
        private var sending:Boolean=false;
        private var button:Sprite=new Sprite();

        public static function attachModern(c:Object):void {attach(c,true);}
        public static function attach(c:Object,modern:Boolean=false):void {
            try {
                if(active) active.dispose();
                var bar:MovieClip=c.rootClass.ui.mcInterface;
                if(!bar || !(modern ? bar.ncSendText && bar.ncText : bar.bsend && bar.te)) return;
                active=new ChatTranslator();
                active.modern=modern;
                active.setup(c,bar);
            } catch(e:Error) {active=null;}
        }
        private function setup(c:Object,b:MovieClip):void {
            chat=c; bar=b;
            try {
                prefs=SharedObject.getLocal("MugetsuChat","/");
                enabled=prefs.data.enabled===true;
                if(codes.indexOf(prefs.data.send)>=0) outgoingLang=codes.indexOf(prefs.data.send);
            } catch(e:Error) {}
            field=modern?b.ncText:b.te;
            send=modern?b.ncSendText:b.bsend;
            button.buttonMode=true; button.mouseChildren=false;
            button.addEventListener(MouseEvent.CLICK,toggle);
            button.addEventListener(MouseEvent.RIGHT_MOUSE_DOWN,settings);
            addChild(button);
            clock.addEventListener(TimerEvent.TIMER,poll);
            b.addChild(this);
            addEventListener(Event.REMOVED_FROM_STAGE,removed);
            resize(c);
        }
        private function removed(e:Event):void {dispose();}
        private function dispose():void {
            removeEventListener(Event.REMOVED_FROM_STAGE,removed);
            stopWork();
            if(parent) parent.removeChild(this);
            if(active==this) active=null;
        }
        public static function resize(c:Object):void {
            if(active && active.chat===c) {
                var rect:Rectangle=active.send.getBounds(active.bar);
                var h:Number=Math.max(16,Math.min(21,rect.height-2));
                active.x=rect.left-30;
                active.y=rect.top+(rect.height-h)/2;
                if(active.heightPx!=h) {
                    active.heightPx=h;
                    active.drawButton();
                }
                var t:TextField=active.field;
                t.width=Math.max(10,active.x-t.x-3);
            }
        }
        private function save():void {
            if(!prefs) return;
            prefs.data.enabled=enabled; prefs.data.send=codes[outgoingLang];
            try {prefs.flush();} catch(e:Error) {}
        }
        private function toggle(e:MouseEvent):void {
            e.stopPropagation(); enabled=!enabled;
            if(!enabled) stopWork();
            hide(); save(); drawButton();
        }
        private function stopWork():void {
            queue=[]; running=null; clock.stop();drawButton();
            LocalChat.exchange("stop");
        }
        private function drawButton():void {
            while(button.numChildren) button.removeChildAt(0);
            button.graphics.clear();
            var g:Graphics=button.graphics;
            var h:Number=heightPx;
            var r:Number=modern?h:2;
            var m:Matrix=new Matrix();
            m.createGradientBox(27,h,Math.PI/2);
            g.lineStyle(1.2,0x060606);
            g.beginGradientFill("linear",enabled?[0x438345,0x103317]:[0x505050,0x111111],[1,1],[0,255],m);
            g.drawRoundRect(0,0,27,h,r);g.endFill();
            g.lineStyle(.65,enabled?0x8ED688:0x757575);
            g.drawRoundRect(1,1,25,h-2,Math.max(1,r-2));
            var cx:Number=13.5,cy:Number=h/2;
            if(running && running.send) {
                g.lineStyle();g.beginFill(0xFFFFFF);
                for(var i:int=-1;i<=1;i++) g.drawCircle(cx+i*4,cy,1.1);
                g.endFill();return;
            }
            var radius:Number=Math.min(5.7,cy-2.5);
            g.lineStyle(.9,0xFFFFFF);
            g.drawCircle(cx,cy,radius);
            g.drawEllipse(cx-radius*.45,cy-radius,radius*.9,radius*2);
            g.moveTo(cx-radius,cy);g.lineTo(cx+radius,cy);
        }
        private function pill(s:Sprite,w:int,h:int,on:Boolean):void {
            var m:Matrix=new Matrix();
            m.createGradientBox(w,h,Math.PI/2);
            var g:Graphics=s.graphics;
            g.lineStyle(1,0x060606);g.beginGradientFill("linear",on?[0x408948,0x103817]:[0x555555,0x111111],[1,1],[0,255],m);
            g.drawRoundRect(0,0,w,h,h);g.endFill();
            g.lineStyle(.8,on?0x8ED688:0x777777);g.drawRoundRect(1,1,w-2,h-2,h-2);
        }
        private function label(s:Sprite,t:String,x:int,y:int,w:int,size:int,col:uint):void {
            var l:TextField=new TextField();
            var f:TextFormat=new TextFormat("Arial",size,col,true);f.align="center";
            l.defaultTextFormat=f;l.text=t;l.width=w;l.height=size+7;l.x=x;l.y=y;
            l.mouseEnabled=l.selectable=false;s.addChild(l);
        }
        private function hide():void {
            if(popup) {removeChild(popup);popup=null;}
        }
        private function settings(e:MouseEvent):void {
            e.stopImmediatePropagation();
            if(popup) hide();else panel();
        }
        private function panel():void {
            hide(); popup=new Sprite(); addChild(popup);
            popup.x=-173;popup.y=-102;
            var g:Graphics=popup.graphics;
            g.lineStyle(1,0xAF8144);g.beginFill(0x131313,.98);g.drawRoundRect(0,0,204,95,12);g.endFill();
            label(popup,"Tradutor local",4,5,169,13,0xFFD573);
            option("X",175,5,22,hide);
            label(popup,"Enviar em",5,27,194,11,0xCCCCCC);
            label(popup,names[outgoingLang],36,45,132,12,0xFFFFFF);
            option("<",10,45,26,function():void{change(-1);});
            option(">",168,45,26,function():void{change(1);});
            var ready:Boolean=LocalChat.exchange("ready")=="yes";
            label(popup,ready?(enabled?"Ativado":"Desativado"):"Aguardando instalação",5,70,194,11,
                  ready?(enabled?0x94EC8B:0xDDDDDD):0xFFD573);
        }
        private function change(step:int):void {
            outgoingLang=(outgoingLang+step+codes.length)%codes.length;
            stopWork();save();panel();
        }
        private function option(t:String,x:int,y:int,w:int,action:Function):void {
            var b:Sprite=new Sprite();b.x=x;b.y=y;b.buttonMode=true;b.mouseChildren=false;
            pill(b,w,18,false);label(b,t,0,0,w,11,0xFFFFFF);
            b.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void{e.stopPropagation();action();});
            popup.addChild(b);
        }
        private static function plain(t:String):Boolean {
            return t && t.length<=350 && !/^\s*[\/!%#@.]|[\r\n\t<>]|https?:|www\.|:\/\//i.test(t) && /[a-zÀ-ÿ]/i.test(t);
        }
        public static function receivedModern(c:Object,history:Array,scroll:Function):void {
            var a:ChatTranslator=active;
            if(!a || !a.enabled || a.chat!==c || !history.length) return;
            var row:Object=history[history.length-1];
            if(!row || row===a.last) return;
            a.last=row;
            if(["zone","party","guild","whisper","trade"].indexOf(row.typ)<0 || !plain(row.msg) ||
               !row.user || String(row.user).toLowerCase()==String(c.rootClass.sfc.myUserName).toLowerCase() ||
               a.queue.length>=12 || row.hasURL) return;
            a.queue.push({text:row.msg,target:RECEIVE_LANGUAGE,done:function(result:String):void {
                if(!result || result==row.msg || history.indexOf(row)<0 || !row.mc || !row.mc.numChildren) return;
                var text:TextField=row.mc.getChildAt(0) as TextField;
                if(!text) return;
                var pos:int=text.length-row.msg.length;
                if(pos<0 || text.text.substr(pos)!=row.msg) return;
                var style:TextFormat=text.getTextFormat(pos,pos+1);
                var before:Number=row.mc.height;
                text.replaceText(pos,text.length,result);
                text.setTextFormat(style,pos,text.length);
                row.msg=result;
                var delta:Number=row.mc.height-before;
                var list:DisplayObjectContainer=row.mc.parent;
                if(!list || !delta) return;
                for(var i:int=list.getChildIndex(row.mc)+1;i<list.numChildren;i++) list.getChildAt(i).y+=delta;
                scroll(true);
            }});
            a.next();
        }
        public static function received(c:Object,history:Array,lines:Array,fmt:Function,ts:Boolean,clear:Function):void {
            var a:ChatTranslator=active;
            if(!a || !a.enabled || a.chat!==c || !history.length) return;
            var row:Array=history[history.length-1];
            if(!row || row===a.last) return;
            a.last=row;
            if(["zone","party","guild","whisper","trade"].indexOf(row[0])<0 || !plain(row[1]) ||
                String(row[2]).toLowerCase()==String(c.rootClass.sfc.myUserName).toLowerCase() || a.queue.length>=12) return;
            a.queue.push({text:row[1],target:RECEIVE_LANGUAGE,done:function(result:String):void {
                var i:int=history.indexOf(row);
                if(!result || i<0 || result==row[1] || !lines[i] || lines[i].id!=row[5]) return;
                var copy:Array=row.concat();copy[1]=result;
                lines[i].s=fmt(copy,ts);lines[i].h=0;row[1]=result;
                clear();c.writeText(c.panelIndex);
            }});
            a.next();
        }
        public static function outgoing(c:Object,msg:String,typ:*,user:*,multi:Boolean):Boolean {
            var a:ChatTranslator=active;
            if(!a || a.chat!==c || !a.enabled || a.sending || a.outgoingLang==6 || multi ||
                (typ!="message" && typ!="whisper") || !plain(msg)) return false;
            var field:TextField=a.field;
            var original:String=field.text;
            var channel:Object=c.chn.cur;
            var world:Object=c.rootClass.world;
            if(!plain(original) || !field.visible) return false;
            if(a.running && a.running.send) return true;
            for each(var pending:Object in a.queue) if(pending.send) return true;
            a.queue.unshift({text:original,target:codes[a.outgoingLang],send:true,done:function(result:String):void {
                if(!field.visible || field.text!=original || c.chn.cur!==channel || c.rootClass.world!==world ||
                    (typ=="whisper" && c.pmNm!=user)) return;
                if(!result || !plain(result) || (field.maxChars && result.length>field.maxChars)) {
                    var warning:String=LocalChat.exchange("ready")=="yes"
                        ?"Tradução indisponível ou longa demais. Mensagem não enviada."
                        :"Aguarde a instalação do tradutor ou desative-o para enviar sem tradução.";
                    c.pushMsg("warning",warning,"SERVER","",0);return;
                }
                a.sending=true;
                try {
                    if(c.legalChars && String(c.legalChars).indexOf("á")<0) {
                        var accents:String="áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ";
                        var ascii:String="aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN";
                        for(var k:int=0;k<accents.length;k++) result=result.split(accents.charAt(k)).join(ascii.charAt(k));
                    }
                    c.submitMsg(result,typ,user,multi);
                } finally {a.sending=false;}
            }});
            a.next();return true;
        }
        private function next():void {
            if(running || !queue.length) return;
            running=queue.shift();
            if(running.send) drawButton();
            var src:String=running.send ? "pt" : "auto";
            var status:String=LocalChat.exchange(src+"\t"+running.target+"\t"+running.text);
            if(status==null) {finish(null);return;}
            clock.reset();clock.start();
        }
        private function poll(e:TimerEvent):void {
            var result:String=LocalChat.exchange("");
            if(result=="" && clock.currentCount<230) return;
            if(!result) LocalChat.exchange("stop");
            finish(result && result.charAt(0)=="="?result.substr(1):null);
        }
        private function finish(t:String):void {
            clock.stop();
            var job:Object=running;running=null;
            if(job.send) drawButton();
            try {job.done(t);} catch(e:Error) {}
            next();
        }
    }
}
