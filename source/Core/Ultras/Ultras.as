package mugetsu {
    import flash.display.*;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.text.*;

    public final class Ultras extends Sprite {
        private static const tabs:Array = ["btnTabLore","btnTabStory","btnTabBadges","btnTabAdv","btnTabUltras"];
        private static const titles:Array = ["Lorepedia","Story","Badges","Adventures","Ultras"];
        private static const ink:uint = 0x38291C;
        private static const accent:uint = 0x88421B;
        private var story:DisplayObject;
        private var offset:int = 0;
        private var current:int = -1;
        private var mode:int = 0;
        private var classic:Boolean = false;
        private var guides:Array;

        // Extend the book's existing selection cycle. Frame Story supplies the blank spread.
        public static function render(book:Object, index:int, page:Object, labels:Array, select:Function):Object {
            var ui:MovieClip = book.ui as MovieClip;
            if (!ui || labels.length < 4 || labels[1] != "Story" || labels[3] != "Adventures") return page;
            var last:SimpleButton = ui.getChildByName(tabs[3]) as SimpleButton;
            var next:DisplayObject = ui.getChildByName("btnNext");
            if (!last || !next || ui.getChildByName("btnTabLore")==null) return page;
            var extra:SimpleButton = ui.getChildByName(tabs[4]) as SimpleButton;
            if (!extra) {
                if (labels.length != 4 && !(labels.length == 5 && labels[4]=="Story")) return page;
                if (labels.length == 4) labels.push("Story");
                extra = new SimpleButton();
                extra.name = tabs[4];
                extra.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void {select(4);});
                ui.addChild(extra);
            }
            // Only the tab strip changes. Keep native button instances and handlers.
            var i:int;
            for (i=ui.getChildIndex(next)+1; i<ui.getChildIndex(ui.getChildByName(tabs[0])); i++)
                ui.getChildAt(i).visible=false;
            var first:int = ui.getChildIndex(last)+1;
            for (i=first;i<first+4 && i<ui.numChildren;i++) {
                var layer:DisplayObject=ui.getChildAt(i);
                if (layer==extra || layer==ui.getChildByName("story")) break;
                layer.visible=false;
            }
            var prev:DisplayObject=ui.getChildByName("btnPrev");
            var center:Number=prev?(prev.getBounds(ui).right+next.getBounds(ui).left)/2:485;
            for (i=0;i<5;i++) {
                var btn:SimpleButton=ui.getChildByName(tabs[i]) as SimpleButton;
                if(!btn) continue;
                btn.x=center-59.5+(i-2)*122.5; btn.y=89;
                btn.scaleX=btn.scaleY=1;
                btn.upState=tabState(titles[i],i==index,false);
                btn.overState=tabState(titles[i],i==index,true);
                btn.downState=btn.overState;
                btn.hitTestState=btn.upState;
            }
            if (index!=4) return page;
            var guide:Ultras=new Ultras();
            guide.story=ui.getChildByName("story");
            if(guide.story) guide.story.visible=false;
            guide.x=139; guide.y=134;
            ui.addChild(guide);
            guide.catalog();
            return guide;
        }

        private static function gradient(g:Graphics,w:Number,h:Number,colors:Array):void {
            var m:Matrix=new Matrix();
            m.createGradientBox(w,h,Math.PI/2);
            g.beginGradientFill(GradientType.LINEAR,colors,[1,1],[0,255],m);
        }
        private static function tabState(title:String,active:Boolean,hover:Boolean):Sprite {
            var s:Sprite=new Sprite();
            var g:Graphics=s.graphics;
            g.lineStyle(2,active?0xCC9946:0x151314);
            gradient(g,119,38,active?[0x684A2C,0x21150F]:hover?[0x585555,0x262424]:[0x343333,0x141313]);
            g.drawRoundRectComplex(0,active?-4:0,119,active?41:37,6,6,0,0);
            g.endFill();
            text(s,title,1,active?5:8,117,21,15,active||hover?0xFFFFFF:0xBBBBBB,true,"center");
            return s;
        }
        private static function text(p:Sprite,t:String,x:int,y:int,w:int,h:int,size:int,color:uint,
                                     bold:Boolean=false,align:String="left",serif:Boolean=false):TextField {
            var f:TextField=new TextField();
            f.selectable=f.mouseEnabled=false;
            f.x=x; f.y=y; f.width=w; f.height=h;
            f.multiline=f.wordWrap=h>28;
            do {
                var style:TextFormat=new TextFormat(serif?"Georgia":"Arial",size,color,bold);
                style.align=align; style.leading=1;
                f.defaultTextFormat=style; f.text=t;
                size--;
            } while ((f.textWidth>w-4 || f.textHeight>h-4) && size>=9);
            p.addChild(f);
            return f;
        }
        private function control(title:String,x:int,y:int,w:int,action:Function,active:Boolean=false):void {
            var b:Sprite=new Sprite();
            b.x=x; b.y=y; b.buttonMode=true; b.mouseChildren=false;
            var g:Graphics=b.graphics;
            g.lineStyle(1.5,active?0x27190E:0xC2BCAC);
            gradient(g,w,28,active?[0x503B2B,0x21150F]:[0xB2AD9E,0x999485]);
            g.drawRoundRectComplex(0,0,w,active?30:26,6,6,active?0:5,active?0:5);
            g.endFill();
            if(active) {
                g.lineStyle(1,0x806142);
                g.drawRoundRectComplex(1.5,1.5,w-3,28,5,5,0,0);
                g.lineStyle(2,0x56341D);
                g.moveTo(0,30);g.lineTo(w,30);
                g.lineStyle(1,0xEAC056);
                g.moveTo(0,29);g.lineTo(w,29);
            }
            text(b,title,0,active?5:4,w,20,12,active?0xFFFFFF:0x48433D,true,"center");
            b.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void {action();});
            hover(b);addChild(b);
        }
        private static function hover(s:Sprite):void {
            s.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void {s.alpha=.82;});
            s.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {s.alpha=1;});
        }
        private function clear():void {while(numChildren) removeChildAt(0);}
        public function close():void {
            var view:MovieClip=parent as MovieClip;
            if(parent) parent.removeChild(this);
            // Story consumes its timeline slots when building the saga grid.
            // Leave its frame before the book constructs the next page.
            if(view && story && story.parent==view) view.gotoAndStop("Overview");
            story=null;
        }
        public function ownsKey(e:Object):Boolean {return false;}
        public function wheel(e:MouseEvent):void {
            if(!e.delta) return;
            if(current<0) turn(e.delta<0?1:-1);
            else if(e.delta<0 && mode==0) detail(current,1);
            else if(e.delta>0 && mode==1) detail(current,0);
        }
        private function turn(step:int):void {
            var pos:int=offset+step*6;
            if(pos<0 || pos>=guides.length) return;
            offset=pos;catalog();
        }
        private function group(legacy:Boolean):void {
            classic=legacy;offset=0;catalog();
        }
        private function catalog():void {
            clear();current=-1;
            guides=classic?legacy:main;
            control("Ultras",12,6,106,function():void{group(false);},!classic);
            control("Clássicos",124,6,106,function():void{group(true);},classic);
            text(this,"ULTRAS",235,0,225,32,24,ink,true,"center",true);
            text(this,guides.length+" encontros",465,8,210,22,13,accent,true,"right");
            for(var i:int=0;i<6 && offset+i<guides.length;i++) card(i);
            pager();
        }
        private function pager():void {
            if(offset>0) control("‹  Anterior",12,378,106,function():void{turn(-1);});
            text(this,"Página "+(1+offset/6)+" de "+Math.ceil(guides.length/6),250,380,194,22,13,ink,true,"center");
            if(offset+6<guides.length) control("Próxima  ›",576,378,106,function():void{turn(1);});
        }
        private function card(i:int):void {
            var n:int=offset+i;
            var data:Array=guides[n];
            var b:Sprite=new Sprite();
            b.buttonMode=true; b.mouseChildren=false;
            b.x=12+(i%2)*350; b.y=48+int(i/2)*109;
            var g:Graphics=b.graphics;
            g.lineStyle(1.5,0x392515);
            gradient(g,320,92,[0x563C29,0x241710]);
            g.drawRoundRect(0,0,320,92,12); g.endFill();
            g.lineStyle(1,0xD7AA59);
            g.drawRoundRect(3,3,314,86,8);
            g.moveTo(94,50);g.lineTo(226,50);
            text(b,data[0],10,16,300,27,18,0xFFF4CE,true,"center",true);
            text(b,data[1],10,56,300,23,14,0xF2CA82,true,"center");
            b.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void{detail(n,0);});
            hover(b);addChild(b);
        }

        private function block(x:int,y:int,title:String,body:String,h:int):void {
            text(this,title,x,y,329,23,14,accent,true,"left",true);
            text(this,body,x,y+23,327,h-24,13,ink);
        }
        private function detail(n:int,section:int):void {
            clear();current=n;mode=section;
            var d:Array=guides[n];
            control("‹  Catálogo",8,4,110,catalog);
            text(this,d[0],121,3,451,27,19,ink,true,"center",true);
            control(mode?"Estratégia":"Equipamento",575,4,117,function():void{detail(n,1-mode);},true);
            text(this,d[1],115,31,464,21,13,accent,true,"center");
            var team:Array=d[2].split(" ");
            if(!mode) {
                block(6,60,"Mecânica",d[3],110);
                block(6,174,"Como vencer",d[4],116);
                block(6,294,"Evite este erro",d[5],103);
                var list:String="";
                for each(var key:String in team) list+=classes[key][0]+" · "+classes[key][1]+"\n";
                block(361,60,"Equipe recomendada",list,119);
                block(361,183,"Alternativa",d[6],89);
                block(361,276,"Provocação e consumíveis",d[7],124);
            } else {
                text(this,"Com Forge",6,56,325,24,16,accent,true,"center",true);
                text(this,"Sem Forge",361,56,325,24,16,accent,true,"center",true);
                for(var i:int=0;i<team.length;i++){
                    var c:Array=classes[team[i]];
                    var y:int=86+i*64;
                    var dage:Boolean=d[1]=="/join ultradage";
                    var set:String=dage?c[5]:c[2];
                    if(d[1]=="/join ultragramiel" && team[i]=="lr")set="Mana Vamp · Wizard · Wizard · Penitence";
                    if(d[1]=="/join ultradarkon") set=set.replace("Vainglory","Penitence");
                    gear(6,y,c[0],set);
                    gear(361,y,c[0],(dage?"Health Vamp":c[3])+" · "+c[4]+" nos demais espaços");
                }
                block(6,348,"Ordem dos espaços","Arma · classe · elmo · capa.",60);
                block(361,348,"Ajuste defensivo",dage?"Use roubo de vida. Evite curas diretas sob Decay.":"Se faltar vida, troque o elmo Forge por um comum da sua classe.",66);
            }
        }
        private function gear(x:int,y:int,title:String,set:String):void {
            text(this,title,x,y,324,21,13,ink,true);
            text(this,set,x,y+21,327,38,12,ink);
        }
        // Weapon, class, helm, cape. The last slot is specific to Dage.
        private static const classes:Object={
            loo:["Lord of Order","bônus e proteção","Valiance · Lucky · Lucky · Absolution","Awe Blast","Lucky","Health Vamp · Lucky · Lucky · Penitence"],
            ap:["ArchPaladin","cura e redução de dano","Valiance · Lucky · Lucky · Absolution","Awe Blast","Lucky","Health Vamp · Lucky · Lucky · Penitence"],
            lr:["Legion Revenant","dano em área e apoio","Arcana's Concerto · Wizard · Wizard · Penitence","Mana Vamp","Wizard","Health Vamp · Wizard · Wizard · Penitence"],
            sc:["StoneCrusher","mana e resistência","Valiance · Fighter · Fighter · Absolution","Mana Vamp","Lucky"],
            lc:["LightCaster","cura e dano crescente","Valiance · Wizard · Wizard · Absolution","Mana Vamp","Wizard"],
            cav:["Chaos Avenger","tanque e provocação","Valiance · Lucky · Lucky · Penitence","Health Vamp","Lucky","Dauntless · Lucky · Lucky · Penitence"],
            vhl:["Void Highlord","dano físico","Valiance · Lucky · Anima · Vainglory","Spiral Carve","Lucky"],
            dot:["Dragon of Time","dano contínuo e vida","Elysium · Healer · Healer · Vainglory","Health Vamp","Healer"],
            sh:["Shaman","dano mágico crescente","Elysium · Wizard · Wizard · Vainglory","Mana Vamp","Wizard"],
            af:["ArchFiend","dano e bônus físicos","Valiance · Lucky · Lucky · Penitence","Health Vamp","Lucky","Dauntless · Lucky · Lucky · Penitence"],
            yami:["Yami no Ronin","esquiva e dano","Valiance · Lucky · Vim · Lament","Mana Vamp","Lucky"]
        };
        private static const main:Array = [
            ["Ultra Ezrajal","/join ultraezrajal","loo ap lr cav","Counter Attack reflete o dano por 6 s. A preparação dura 2 s. Outro golpe atinge o grupo e cura o chefe conforme o dano causado.","Comecem com os bônus de defesa. Ao ver a preparação do contra-ataque, parem de atacar e tirem o alvo. Retomem quando a aura sumir.","Um ataque automático durante o reflexo pode matar você. Não confie apenas em parar de usar habilidades.","Void Highlord pode substituir Chaos Avenger. StoneCrusher pode cobrir o suporte de Legion Revenant.","Não há rodízio obrigatório. Chaos Avenger pode atrair ataques básicos. Usem Body Tonic se faltar vida e guardem a cura para o golpe em área."],
            ["Ultra Warden","/join ultrawarden","loo ap lr cav","A cada 5% de vida perdida, o Warden pode deixar jogadores com 1 de vida e se curar por alvo atingido.","O tanque provoca antes de cruzar cada marca. Alternem as curas de ArchPaladin e Lord of Order logo após o golpe. Reduzam o ritmo se a cura ainda estiver em recarga.","Não gastem as duas curas juntas nem atravessem duas marcas com o tanque vulnerável.","Troquem Legion Revenant por StoneCrusher para mais segurança. Um DPS com pergaminho pode assumir a provocação.","Chaos Avenger usa a provocação da classe. Se faltar cobertura, combinem o Scroll of Enrage do segundo jogador antes da próxima marca."],
            ["Ultra Engineer","/join ultraengineer","loo ap lr dot","Os drones protegem o Engineer. O Devastator Beam carrega por 4 s e divide o dano verdadeiro entre os jogadores em combate.","Derrubem os drones de defesa e ataque com dano em área. Concentrem os golpes no Engineer enquanto estiver exposto. Voltem aos drones quando reaparecerem.","Não saiam do combate durante a carga do raio. Com menos jogadores, cada um recebe mais dano.","Shaman pode ocupar o lugar de Dragon of Time. Mantenham um atacante em área para eliminar os drones.","O raio não aceita provocação. Mantenham os quatro com vida cheia antes do disparo. Body Tonic ajuda a resistir."],
            ["Ultra Avatar Tyndarius","/join ultratyndarius","loo lr cav dot","Os orbes reduzem a defesa do grupo. A armadura deles enfraquece durante a carga. Tyndarius ganha bônus de dano, esquiva e crítico.","Chaos Avenger pega o orbe direito, Dragon of Time o esquerdo. Lord of Order mantém os bônus no centro. Legion Revenant ajuda nos orbes e no chefe.","Evitem que os dois orbes reapareçam juntos. Se um lado atrasar, ajudem antes de voltar ao centro.","ArchPaladin pode substituir Dragon of Time para uma luta mais defensiva. Atribuam o orbe esquerdo a ele.","Provoquem cada orbe separadamente com Scroll of Enrage ou a habilidade da classe. O suporte no centro pode cobrir Tyndarius."],
            ["Champion Drakath","/join championdrakath","loo ap sc cav","A explosão ocorre a cada 2 milhões de vida perdida, exceto na transição dos 10 milhões e no início da corrida final aos 2 milhões.","Provoquem antes de 18, 16, 14 e 12 milhões. Após a mudança de fase, repitam antes de 8, 6 e 4 milhões. Aos 2 milhões, usem todo o dano disponível.","Esperar o anúncio para provocar pode ser tarde. Acompanhem a vida, especialmente durante os críticos.","Void Highlord com Scroll of Enrage pode ocupar a vaga de Chaos Avenger. Preservem os bônus de acerto da equipe.","O tanque usa a provocação pouco antes de cada marca. ArchPaladin reduz o dano e alterna curas com Lord of Order. Usem Body Tonic para sobreviver."],
            ["Ultra Dage","/join ultradage","loo ap cav lr","Noxious Decay inverte as curas, mas permite roubo de vida. A plataforma iluminada reduz o dano da explosão. Dage também pode regenerar vida.","Corram para o círculo aceso e permaneçam até o impacto. Legion Revenant usa a habilidade 2 para impedir a regeneração. Mantenham os bônus defensivos.","Não usem cura direta nem regeneração sob Decay. ArchPaladin e Lord of Order precisam controlar suas curas.","ArchFiend pode entrar como DPS se alguém levar Scroll of Decay para bloquear a cura de Dage.","Chaos Avenger provoca depois da zona e após Noxious Decay. Usem Health Vamp ou Dauntless e evitem consumíveis de cura."],
            ["Ultra Nulgath","/join ultranulgath","loo ap lr cav","Os ataques de Nulgath aplicam contratos progressivos. A Overfiend Blade prepara um golpe fatal. Cada queda da espada fortalece o ataque do chefe.","Chaos Avenger foca a espada a cada retorno e volta ao chefe quando ela cair. Legion Revenant e ArchPaladin alternam a provocação em Nulgath.","Não deixem a espada concluir a carga nem usem as duas provocações juntas. A defesa cai se os contratos se acumularem.","Void Highlord pode matar a espada. Deixem os dois responsáveis pelo chefe livres para trocar a provocação.","Dois Scrolls of Enrage no chefe. O próximo jogador provoca perto do fim de Focus do anterior. Guardem cura e defesa para a explosão do Abismo."],
            ["Ultra Drago","/join ultradrago","loo ap lr cav","Drago fica invulnerável enquanto um guarda viver. Quando um morre, o outro recupera a vida e fica mais forte. O julgamento final limita o tempo.","Foquem o arqueiro Algie e depois o executor Dene. Assim que os dois caírem, troquem para Drago e usem os bônus ofensivos restantes.","Dividir o dano desperdiça tempo pela cura do sobrevivente. Não tentem provocar os golpes especiais em área.","Troquem Chaos Avenger por Void Highlord com pergaminho. Um grupo coordenado também pode começar por Dene.","Um jogador provoca os ataques básicos de cada guarda para limitar os acúmulos. Usem Scroll of Enrage e alternem as curas após os golpes fortes."],
            ["Ultra Darkon","/join ultradarkon","loo sc lr lc","A primeira fase pune marcas consecutivas. Na segunda, Seed Planted evolui até causar morte. A última fase reduz a cura recebida.","Legion Revenant e StoneCrusher alternam Focus. Mantenham dano constante nas transições. Lord of Order deve reservar Quixotic para a explosão perto dos 4,5 milhões.","Evitem Vainglory na fase final. A redução extra da cura pode transformar recuperação em dano.","Lord of Order e StoneCrusher podem fazer a dupla de provocação. LightCaster fica livre para acelerar o dano e curar.","Usem Scroll of Enrage em dupla, sem sobrepor Focus. Observem as marcas de semente e alternem as curas. Body Tonic aumenta a margem de segurança."],
            ["The First Speaker","/join ultraspeaker","loo ap lr cav","Truth e Listen exigem provocações coordenadas. No aviso de igualdade, apenas o jogador da vez fica na zona. Ordem sugerida: DPS, LR, AP e LoO.","LR provoca Truth na abertura e LoO pega Listen. AP pega Truth após as zonas do DPS e de AP. LR usa a habilidade 2 em cada zona para cortar a cura.","Não fiquem dois na mesma zona. Confirmem a ordem antes da luta. O DPS assume a primeira zona e sai depois do impacto.","Void Highlord pode ser o DPS. LR é Legion Revenant, AP é ArchPaladin e LoO é Lord of Order.","Os três suportes usam Scroll of Enrage. LR pega Listen após sua zona e o segundo Listen após a do LoO. LoO cobre os demais Listen e o segundo Truth após a zona de LR."],
            ["Ultra Gramiel","/join ultragramiel","sc lr loo sh","Os cristais refletem dano. Gramiel pune Decay. Na segunda fase, todos precisam receber Vendetta sem ultrapassar cinco acúmulos.","SC e LR à esquerda, LoO e Shaman à direita. Equilibrem a vida dos cristais e destruam os dois quase juntos. Na segunda fase, quebrem a proteção quando ele tentar drenar poder.","Legion Revenant deve evitar a habilidade 2. Parem de provocar antes de 70%, 40% e 10% e retomem após a mensagem do Shadow Fiend.","Um DPS mágico experiente pode substituir Shaman se mantiver o dano equilibrado. Preservem as duas duplas.","Todos levam Scroll of Enrage. Cada dupla alterna no aviso de quebra de defesa. Depois, Shaman inicia e passa a vez a cada dois ataques básicos."],
            ["Ultra Iara","/join ultraiara · sazonal","loo ap lr sh","Lullaby aplica Drowsy ao grupo. Cada acúmulo reduz velocidade, acerto, crítico e dano e deixa todos mais vulneráveis.","Apliquem os bônus antes de acelerar o dano. Usem ataques consistentes e alternem as curas. Finalizem antes que as penalidades dominem a luta.","Esquiva não protege contra os ataques de Iara. Evitem elmos que sacrifiquem muita vida.","LightCaster no lugar de Shaman reforça a cura e o dano crescente. StoneCrusher ajuda se faltar velocidade.","Lullaby ignora Focus. Priorizem um elixir ofensivo adequado à classe e Potent Honor Potion para encurtar a luta."],
            ["Batara Kala","/join ultrakala · sazonal","loo ap lr cav","Devouring cura Kala e dobra seu dano. Feasting aumenta o dano contínuo por alvo atingido. Vulnerable aumenta o dano recebido pelo grupo.","Mantenham Decay com Legion Revenant. Reduzam o dano antes do fim da carga de Vulnerable e alternem as curas durante os 10 s seguintes.","Não deixem o chefe se regenerar livremente. Um ataque por alvo pode acelerar os acúmulos.","Void Highlord pode substituir o tanque. Sem Legion Revenant, reservem um Scroll of Decay para Devouring.","Usem a provocação de Chaos Avenger nos ataques que aceitam Focus. O suporte mantém os bônus de defesa. Body Tonic ajuda contra dano contínuo."]
        ];
        private static const legacy:Array = [
            ["Ultra Chaos Alteon","/join ultraalteon","loo ap lr cav","Chaos Bomb explode em 10 s. Safeguard bloqueia 20 mil de dano e fortalece o rei.","Guardem uma sequência de dano para quebrar a barreira durante a carga. Usem a redução de dano antes da explosão.","Não parem de atacar durante King's Shield.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Brutalcorn","Underground Lab B","loo ap lr cav","Brutal Dance prepara uma cegueira que pode reduzir o acerto em 90% por 15 s.","Acertem as gemas com dano em área. Usem golpes garantidos e guardem os bônus de acerto para a cegueira.","Não deixem as gemas vivas enquanto focam o chefe.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["SMU Brutalcorn","/join ultrabrutalcorn","loo ap lr cav","O chefe e as duas Ultra Battle Gems atacam assim que vocês entram. O chefe não pode ser atordoado.","Entrem juntos com os bônus ativos. Legion Revenant limpa as gemas enquanto Chaos Avenger mantém o chefe ocupado. Voltem às gemas quando reaparecerem.","Não entrem um de cada vez. A agressão começa na entrada.","Dragon of Time pode assumir o dano em área. Mantenham Lord of Order para reforçar o grupo.","Usem Body Tonic antes da segunda sala. O tanque pode provocar o chefe enquanto o grupo elimina as gemas."],
            ["Ultra-Carnax","/join ultracarnax","loo ap lr cav","Devastator Beam carrega por 4 s. O dano é dividido entre os jogadores que estão em combate.","Ataquem juntos. Ao iniciar a carga, encham a vida de todos. Guardem uma segunda cura para logo após o impacto.","Não saiam do combate durante a carga. Cada ausência aumenta o dano recebido pelos demais.","StoneCrusher pode substituir Legion Revenant para ajudar com a defesa e a mana.","Não concentrem o raio em um jogador. Priorizem Body Tonic e resistência."],
            ["Nightmare Carnax","Dark Carnax","loo ap lr cav","Synthesis aumenta a vida. Prismatic Burn reduz as defesas a cada acúmulo. O rugido agrava penalidades sucessivas.","Mantenham os bônus de vida e cura. Protejam o grupo durante os 5 s de carga do laser. Revezem quem recebe o rugido.","Não deixem o mesmo jogador acumular as penalidades do rugido.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Provoquem o rugido em rodízio com Scroll of Enrage. Usem Body Tonic antes do combate."],
            ["Ultra Ebil Mech Dragon","/join ultrachairman","vhl loo lr ap","O raio termonuclear bate muito mais forte que os tiros e pisões.","Reduzam o ataque do dragão e reservem a cura para depois do raio. Foquem o dano em um alvo.","Não gastem a cura por um único tiro fraco.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Dreadhaven General","/join ultradread","loo ap lr cav","Flaming Axe atinge com força e o Boss Shield reduz o excesso de dano acima de 150 mil por golpe.","Abram com redução de dano e usem ataques frequentes. Alternem as curas para manter a equipe estável.","Não dependam de um único crítico enorme.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Frankenwerepire","/join ultrafranken · sazonal","vhl loo lr ap","Plasma Shot aumenta o dano do próximo Sword Stab.","Apliquem a proteção assim que o plasma sair. Recuperem a vida antes da estocada reforçada.","Não esperem o segundo golpe para ativar a defesa.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Frost Fang","/join ultrafrostfang · sazonal","loo ap lr cav","Freezing Breath, Ice Bite e os estilhaços podem atingir cerca de 2 mil por golpe.","Entrem com defesa e vida alta. Alternem cura e redução de dano a cada sequência de mordidas.","Não entrem com vida sacrificada por um elmo ofensivo.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Lionfang","/join ultralionfang","loo ap lr cav","A maldição acumula dano contínuo. Drain Whip reduz seu dano e sua cura e fortalece o chefe.","Guardem vida antes da carga de Absorb. Usem a proteção de Lord of Order e distribuam as curas durante a redução.","Não contem apenas com a cura depois do chicote.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Lobthulhu","/join ultralob","vhl loo lr ap","Crab Pinch e Pincer Slicer alternam golpes das pinças.","Apliquem redução de defesa e mantenham os ataques de alvo único. Recuperem vida entre as sequências.","Não interrompam os bônus para trocar de alvo.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Phedra","/join ultraphedra","vhl loo lr ap","Smash e Flaming Screech causam dano direto de intensidade semelhante.","Ataquem desde o início com bônus de velocidade e usem roubo de vida para manter a pressão.","Não sacrifiquem dano para organizar um rodízio desnecessário.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Iadoa","/join ultravoid","loo ap lr cav","Astral Shift reduz sua velocidade pela metade sem a relíquia correta. Temporal Prison atordoa por 3 s.","Levem Dragonoid of Hours ou Chaotic Hourglass no inventário. Assim Astral Shift reduz o dano do próprio chefe.","O item no banco não protege o personagem.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Kathool","/join ultravoid","loo ap lr cav","Kathool's Gaze dobra o custo de mana. Mind Twist concede invulnerabilidade e regeneração por até 15 s.","Acumulem mana antes de Mind Twist. Rompam o escudo com dano concentrado e usem Decay contra a regeneração.","Não esgotem a mana antes do fim da carga de 3 s.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Aeacus","Judgement · Revenant","vhl loo lr ap","Scythe Crosscut e Stab & Slash alternam o dano da foice.","Combinem redução de defesa com ataques rápidos. Mantenham a cura ativa antes da próxima sequência de cortes.","Evitem atrair outros inimigos enquanto enfrentam Aeacus.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Akriloth","GraveStrike","vhl loo lr ap","Fire Breath e Stomp alternam fogo e impacto.","Abram com os bônus do grupo e concentrem o dano no dragão. Recuperem a vida depois do sopro.","Não gastem recursos em inimigos fora do objetivo.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Alteon","Alteon Battle","vhl loo lr ap","Esta versão usa Purified Slash e Royal Kick. A luta com Chaos Bomb é outra.","Reduzam a defesa do rei e mantenham a rotação de alvo único. Usem a cura após o chute.","Não esperem pela barreira de Ultra Chaos Alteon.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Belo","Firebird","vhl loo lr ap","A ave alterna Flame Pulse e Dive.","Mantenham a velocidade alta e recuperem vida depois do mergulho. Usem a redução de dano durante a sequência.","Não segurem habilidades esperando uma fase de escudo.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Bibliospectre","FrostSpectre","vhl loo lr ap","Word Shot e Wrapping Pulse causam dano direto.","Mantenham o ataque no espectro e usem os bônus de grupo assim que estiverem disponíveis.","Não atrasem o combate guardando recursos para um golpe especial.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Blood Titan","Blood Titan","loo ap lr cav","Os ataques recuperam vida do chefe. Blood Rage triplica o dano por 5 s.","Apliquem Decay para cortar a recuperação. Usem mitigação durante Blood Rage e retomem a ofensiva ao fim da aura.","Esquiva não substitui a defesa contra ataques garantidos.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Chaos Dragon","Swordhaven Castle Roof","vhl loo lr ap","O dragão pode ganhar crítico, dano mágico ou físico por 20 s.","Mantenham redução geral de dano e reduzam a chance de crítico com Awe Blast. Usem cura antes de outra sequência reforçada.","Não apostem em proteção exclusivamente física.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Chaos Harpy","Mirror Portal","loo ap lr cav","Chaos Venom acumula dano. Shriek derruba a resistência por 10 s se não houver proteção.","Ativem Shriekward Potion durante os 3 s do aviso. Curem o veneno acumulado e retomem o dano.","Não ocupem a vaga da poção com outro consumível.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Priorizem Shriekward Potion. O aviso do grito é a referência para usar a proteção."],
            ["Ultra Chaos Warlord","Chaos Boss","vhl loo lr ap","Chaos Hand e Chaos Slash têm dano semelhante.","Reduzam o ataque do chefe no início e mantenham a pressão durante os cortes.","Não dispersem os ataques em outros alvos.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Chaotic Server Hamster","Chaos Lab","vhl loo lr ap","Body Slam e Rollout alternam impactos.","Usem dano sustentado e roubo de vida entre as investidas.","Não gastem as curas de toda a equipe no mesmo impacto.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Cuca","Myth Perception","vhl loo lr ap","Fire Blast e Flame Breath alternam duas fontes de dano direto.","Preparem a defesa antes do sopro e mantenham o ataque concentrado em Cuca.","Evitem abrir a luta sem os bônus de defesa.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Cuddles","Love Lockdown","vhl loo lr ap","Punch e Tackle provocam dano direto frequente.","Aumentem a velocidade e apliquem redução de defesa. Usem roubo de vida durante a investida.","Não interrompam o dano por uma troca de alvo desnecessária.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra D'Wain Jonsen","Dwarf War","vhl loo lr ap","O monstro alterna Pinch e Sting.","Mantenham a mitigação ao receber a ferroada e usem dano concentrado entre os golpes.","Não gastem a cura enquanto a vida estiver cheia.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Drakonnan","Drakonnan","vhl loo lr ap","Great Fire Ball e Lava Slam alternam projétil e impacto.","Apliquem os bônus de ataque antes do primeiro impacto e mantenham redução de dano.","Evitem começar sem a proteção da equipe.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Exos","ChaosGuard","loo ap lr cav","Chaos Charge causa até 5.900 de dano dividido pelo grupo.","Entrem em grupo e iniciem juntos. Encham a vida antes da carga e curem depois do impacto.","Não tentem absorver sozinhos o dano dividido.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Kezeroth","IceRise Keep","vhl loo lr ap","Glacial Smash e Ice Beam podem ultrapassar mil de dano por golpe.","Usem a defesa antes da primeira pancada e sustentem a equipe com curas intercaladas.","Não deixem a vida abaixo do dano do próximo raio.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Maladrite","Burning Beach","yami loo ap lr","Slash of Darkness e Power Up podem ultrapassar 19 mil de dano.","Priorizem esquiva total. Com Yami no Ronin, estabilizem a esquiva antes de usar golpes que a reduzem.","Vida extra por si só não segura um corte.","Chrono Assassin pode assumir a esquiva. Os suportes só entram se houver espaço e proteção.","Use Fate Tonic e mantenha a esquiva. Não provoque sem ter a defesa pronta."],
            ["Ultra Manticore","The Venom Vaults","loo ap lr cav","Pestilence aplica dano contínuo acumulável por 10 s.","Preparem cura contínua e acelerem o dano para encerrar a luta antes de acumular veneno demais.","Não deixem para curar apenas no fim dos 10 s.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Necronaut","Necronaut","vhl loo lr ap","Toxic Pulse e Toxic Push causam dano direto.","Reduzam a defesa do alvo e mantenham os bônus de velocidade. Recuperem vida entre os pulsos.","Não abandonem a rotação ofensiva para guardar mana em excesso.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Nightmare Frostmane","Frostmane","loo ap lr cav","Nightmare Blast é mais forte que Hoof Stomp e pode passar de 2.300 de dano.","Usem defesa antes da explosão e mantenham vida para sobreviver ao pisão seguinte.","Não iniciem com equipamentos que deixem a vida baixa.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Sepulchure","Sepulchure Battle","vhl loo lr ap","Shadow Slash e Shadow Pulse têm dano parecido.","Concentrem os ataques e alternem os bônus de proteção para cobrir os pulsos.","Não troquem de alvo ao ver Shadow Pulse.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Shadowman","Ravenblight","vhl loo lr ap","Shadow Slash e Shadow Smash causam dano repetido.","Abram com redução de defesa e aproveitem ataques rápidos para recuperar vida.","Não esperem uma janela especial para começar a causar dano.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Shrade","Greymoor · Member","yami loo ap lr","Jab e Slash podem causar mais de 40 mil de dano.","Entrem com uma classe de esquiva. Estabilizem a defesa antes de arriscar dano e monitorem os acúmulos de Yami no Ronin.","Não tentem compensar um golpe letal apenas com cura.","Chrono Assassin pode assumir a esquiva. Os suportes só entram se houver espaço e proteção.","Usem Fate Tonic. Evitem Scroll of Enrage se outro jogador estiver segurando o chefe."],
            ["Ultra SN.O.W.","Extinction","vhl loo lr ap","Beam e Slash podem ultrapassar 1.400 de dano.","Mantenham a defesa ativa e usem cura entre o raio e o corte. Usem habilidades de alvo único.","Não deixem duas pancadas seguidas sem mitigação.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra-Tibicenas","Djinn","loo ap lr cav","Abaixo de 50%, Claw Swing pode deixar você com 1 de vida. Aos 30%, ele acelera. Eyebeam pode petrificar.","Guardem a cura para depois da garra. Usem os bônus de dano nos 30% finais e combinem um segundo curador para cobrir a petrificação.","Não dependam de esquiva contra a garra.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Turdrakolich","Killer Kitchen","loo ap lr cav","Acima de 50%, o voo anuncia Doom Bite, que reduz dano e cura. Depois, Foul Plague reduz a Resistência.","Protejam a equipe durante o voo e recuperem a vida antes de passar da metade. Acelerem a segunda fase.","Doom Bite não erra. Não dependam apenas da esquiva.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Tyndarius","Ultra Tyndarius · versão clássica","vhl loo lr ap","Fire Ray e Phoenix Burst aparecem na versão sem os orbes do Avatar.","Foquem o chefe e usem dano de alvo único. Mantenham os bônus de ataque durante Phoenix Burst.","Confiram a versão antes de organizar a equipe dos orbes.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Uji No Hashihime","Yokai Star River","loo ap lr cav","Crying Rivers e Tidal Slam podem alcançar 6 mil de dano.","Usem mitigação e bônus de vida antes da primeira onda. Revezem curas e mantenham a redução de ataque.","Não entrem sem proteção para a primeira pancada.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Undead Raxgore","Doom Vault B","loo ap lr cav","Counter Attack reflete o dano. Skill Locked bloqueia uma habilidade.","Retirem o alvo durante o reflexo. Ao voltar, confiram qual habilidade foi bloqueada e ajustem a rotação.","Não continuem com o ataque automático durante o contra-ataque.","StoneCrusher pode substituir Legion Revenant para reforçar a defesa. Se a sala for menor, priorizem proteção e dano.","Não há uma ordem fixa de provocação nesta estratégia. Use Body Tonic para sobreviver e mantenha um curador disponível."],
            ["Ultra Vordred","VordredBoss","vhl loo lr ap","O chefe usa Shadow Slash e Shadow Strike nesta versão.","Usem redução de defesa e mantenham o dano no chefe durante a sequência de golpes.","Não confundam esta versão com a de Epic Vordred.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Vordred (Epic)","/join epicvordred","vhl loo lr ap","Nesta versão, também conhecida como Ultra Epic Vordred, ele alterna ataques de sombra.","Mantenham os bônus e curem entre os ataques. Concentrem dano de alvo único em Vordred.","Confiram o mapa da missão antes de enfrentar a variante.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Xiang","Mirror Portal","vhl loo lr ap","As mudanças de fase aumentam o dano do chefe. Halt deixa Xiang temporariamente atordoada.","Aproveitem Halt para atacar. Quando Slow terminar, reforcem a defesa para o aumento de velocidade.","Não gastem toda a proteção durante o atordoamento.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."],
            ["Ultra Yaomo","Akiba · Ano-Novo Chinês","vhl loo lr ap","Eye Blast e Slash podem ultrapassar 1.300 de dano.","Mantenham a redução de dano e recuperem a vida antes da sequência de cortes.","Não iniciem outra sequência com a vida baixa.","Para jogar sozinho, use Void Highlord ou uma classe com cura própria, como ArchPaladin. Em grupo, acrescente os suportes conforme o limite da sala.","Não é necessário revezar provocações. Para dano físico, use Fate Tonic e Potent Destruction Elixir."]
        ];
    }
}
