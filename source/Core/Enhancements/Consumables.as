package mugetsu {
    public final class Consumables {
        // Only known usable items. Materials like Treasure Potion also have
        // sType "Item" and can share the same preview art as consumables.
        private static const flasks:Object = {
            "accuracy elixir":true, "aim elixir":true, "angelic elixir":true, "anointed elixir":true,
            "balance elixir":true, "barrier potion":true, "battle elixir":true,
            "black sludge potion":true, "blessed elixir":true, "body tonic":true, "brave tonic":true,
            "brawn tonic":true, "bright tonic":true, "brilliance tonic":true, "brute tonic":true,
            "caffeinator potion":true, "chance tonic":true, "courage tonic":true,
            "crusader elixir":true, "cunning tonic":true, "curtain potion":true, "dark potion":true,
            "destruction elixir":true, "divine elixir":true, "dragon's blessing brew":true, "dragonheart philtre":true,
            "dragonscale draught":true, "dragonspirit elixir":true, "elders' blood":true,
            "elixir of haste":true, "elixir of regeneration":true, "elusion elixir":true,
            "endurance draught":true, "eradication elixir":true, "essence potion":true,
            "fate tonic":true, "felicitous philtre":true, "finesse tonic":true,
            "fleet foot philtre":true, "foresight tonic":true, "fortitude tonic":true,
            "fortune tonic":true, "globrush (r) lightbeam elixir":true,
            "globrush sparklebeam elixir":true, "greater health potion":true, "guard potion":true,
            "healer elixir":true, "health potion":true, "health potion???":true, "heart potion":true,
            "honor potion":true, "insight tonic":true, "judgment tonic":true, "karma tonic":true,
            "keen elixir":true, "life potion":true, "lightbeam elixir":true, "malevolence elixir":true,
            "malice potion":true, "mana potion":true, "mastery tonic":true, "might tonic":true,
            "mind tonic":true, "piercing elixir":true, "potion of evasion":true,
            "potion of inscrutable mutation":true, "potion of sleeping":true, "potion of speed":true,
            "power tonic":true, "protection potion":true, "renew elixir":true, "resolve potion":true,
            "revitalize elixir":true, "sage tonic":true, "sharp elixir":true, "shield potion":true,
            "shriekward potion":true, "skill tonic":true, "soul potion":true,
            "sparklebeam elixir":true, "spiritual elixir":true, "stinging elixir":true,
            "striking elixir":true, "swiftness elixir":true, "trueshot elixir":true,
            "twilly's go-go potion":true, "velocity elixir":true, "vigor potion":true,
            "warm hug potion":true, "water elf philtre":true, "wise tonic":true
        };

        private static const descriptions:Object = {
            "scroll of acid rain": "Invoca uma chuva ácida que causa dano ao alvo por 8 s.",
            "scroll of arc lightning": "Lança uma descarga elétrica que atinge até 3 alvos e ganha dano a cada salto.",
            "scroll of bane": "Causa dano e aplica um efeito conforme o tipo do alvo.",
            "scroll of blessed shard": "Se o alvo for um morto-vivo, perfura sua armadura e o deixa muito vulnerável a todos os ataques por 10 s.",
            "scroll of blinding light": "Causa dano a todos os inimigos ao alcance e pode cegar o alvo.",
            "scroll of cantor's lament": "Encanta a arma com Crescendo, um veneno mágico que causa dano crescente por 10 s. Limite de 50 pergaminhos.",
            "scroll of chain lightning": "Um raio salta entre até 4 alvos e perde dano a cada salto.",
            "scroll of chains": "Atinge até 3 alvos com dano moderado e pode reduzir muito a Velocidade deles. O dano aumenta com o Poder de Ataque.",
            "scroll of chaos fog": "Uma névoa venenosa causa dano e pode atordoar ou provocar insanidade. Alvos insanos têm menos Esquiva e chance de crítico.",
            "scroll of charged flare": "Uma descarga elétrica causa dano alto aos 2 alvos mais próximos e pode atordoar o alvo.",
            "scroll of corrosion": "Envenena o alvo e enfraquece suas defesas por 4 s.",
            "scroll of cripple": "Causa dano moderado e reduz a velocidade de ataque do alvo por 6 s.",
            "scroll of crushing wave": "Invoca uma onda gigante para esmagar o alvo. O dano aumenta com o Poder Mágico.",
            "scroll of dark arc": "Um arco mágico causa dano leve a até 4 alvos e pode cegar cada um deles.",
            "scroll of dark energy": "Concentra energia sombria em um projétil e o lança contra o inimigo.",
            "scroll of dark flare": "Uma torrente de energia sombria causa dano moderado a até 5 alvos próximos.",
            "scroll of dark grip": "Reduz a Velocidade do alvo e aumenta todo o dano que ele recebe.",
            "scroll of death pact": "Quanto menor a sua vida, maior o dano causado. O dano também aumenta com o Poder de Ataque.",
            "scroll of decay": "Impede que o alvo recupere vida por 10 s.",
            "scroll of diamond cage": "Cerca o alvo com diamantes afiados que o ferem. O dano aumenta com o Poder de Ataque.",
            "scroll of dissonance": "Por 15 s, reduz o dano e a Velocidade do alvo em 15% e a chance de crítico em 5%. Quem o ataca recebe mana extra.",
            "scroll of distracting hugs": "Um abraço confunde o alvo e faz com que ele erre a maioria dos ataques por 8 s.",
            "scroll of doom flare": "Uma torrente de energia sombria causa dano moderado a até 5 alvos próximos.",
            "scroll of eclipse": "Um pequeno eclipse solar queima um grupo de inimigos. O dano aumenta a cada alvo atingido.",
            "scroll of enrage": "Força o alvo a atacar você e reduz o dano que ele causa por 10 s.\nA provocação não funciona contra jogadores.",
            "scroll of ethereal curse": "Prende o alvo parcialmente no plano etéreo e reduz sua Velocidade e seu dano total por 6 s.",
            "scroll of ethereal slumber": "O alvo adormece no plano etéreo por 10 s. Enquanto dorme, fica atordoado e recebe 90% menos dano.",
            "scroll of exorcise": "Ataque de luz à distância que causa dano alto a mortos-vivos.",
            "scroll of fire flare": "Uma explosão de fogo causa dano alto a até 3 alvos próximos. O dano aumenta com o Poder Mágico.",
            "scroll of fire storm": "Invoca uma tempestade de fogo que causa dano proporcional ao Poder Mágico, mas também queima e assusta você.",
            "scroll of fireball": "Lança uma bola de fogo que causa dano moderado ao atingir o alvo.",
            "scroll of fireblast": "Lança chamas que causam dano leve a até 4 alvos.",
            "scroll of firebolt": "Lança um projétil de fogo que causa dano alto e pode incendiar o alvo, causando dano dobrado.",
            "scroll of freezing flame": "Causa dano moderado e queima o alvo ao longo do tempo ou o congela e atordoa por 4 s. Elemental Grasp intensifica o efeito.",
            "scroll of frost flare": "Uma explosão de neve causa dano moderado a até 4 alvos.",
            "scroll of frostbite": "Causa dano moderado de gelo, com uma pequena chance de congelar e atordoar o alvo por 6 s.",
            "scroll of furious gale": "Um golpe elemental pode desacelerar os ataques do alvo. O dano aumenta com o Poder Mágico.",
            "scroll of geyser": "Um jato de água fervente queima o alvo. O dano aumenta com o Poder Mágico.",
            "scroll of guardian blast": "Invoca poderosas chamas de dragão para queimar os inimigos.",
            "scroll of heartbeat": "Causa dano equivalente a 10% da vida atual, além de dano mágico moderado.",
            "scroll of holy bolt": "Lança uma esfera de luz contra mortos-vivos e pode cegar o alvo.",
            "scroll of holy flare": "Atinge até 5 alvos com energia sagrada. Causa dano extra a mortos-vivos.",
            "scroll of ice shard": "Um fragmento de gelo causa dano moderado e reduz a velocidade e o poder de ataque do alvo.",
            "scroll of life steal": "Rouba parte da vida do alvo e a transfere para você.",
            "scroll of mystify": "Uma névoa confunde o alvo e faz com que ele erre a maioria dos ataques por 8 s.",
            "scroll of nightmares": "Atordoa o alvo por 4 s. Nesse período, ele recebe 10% menos dano. Recarga de 60 s.",
            "scroll of pangs": "Aplica Pangs. A cada intervalo, causa dano equivalente a uma porcentagem crescente do dano da arma.",
            "scroll of petrify": "Transforma o alvo em madeira e o atordoa. Enquanto durar o efeito, ele recebe 10% menos dano.",
            "scroll of plague flare": "Uma explosão de pestilência causa dano alto a até 3 alvos. O dano aumenta com o Poder de Ataque.",
            "scroll of plasma bolt": "Ataque de energia à distância que causa dano físico e mágico.",
            "scroll of psychic wave": "Ondas psíquicas causam dano moderado a 1 ou 2 inimigos próximos. O dano aumenta com o Poder Mágico.",
            "scroll of pulse compression": "Ataque forte à distância que aplica Pulse Compression e reduz a Velocidade do alvo em 15% por 6 s.",
            "scroll of purge": "Arranca o mal do alvo, causa dano moderado e pode enfraquecê-lo.",
            "scroll of satisfying snooze": "O alvo adormece no plano etéreo por 10 s. Enquanto dorme, fica atordoado e recebe 90% menos dano.",
            "scroll of scorched steel": "Encanta a arma com chamas para um golpe devastador. O dano aumenta com o Poder de Ataque.",
            "scroll of shadow bolt": "Lança energia sombria capaz de atravessar carne e aço. O dano aumenta com o Poder Mágico.",
            "scroll of shadowblade": "Encanta a arma com sombras, causa dano físico e mágico e pode cegar completamente o alvo.",
            "scroll of shadowburn": "Causa dano moderado de arma e dano mágico, com 50% de chance de atordoar o alvo.",
            "scroll of shiftburn": "Causa dano leve e pode aplicar até 6 efeitos diferentes, desde aumentar a Velocidade até causar dano muito alto.",
            "scroll of soul crush": "Golpe rápido de dano físico e mágico. Pode aplicar Soulless e aumentar muito o custo de mana do alvo por 6 s.",
            "scroll of spirit rend": "Uma rajada sagrada salta entre até 3 alvos. O dano aumenta a cada salto e com o Poder Mágico.",
            "scroll of ssikari's breath": "Cospe fogo, causa dano moderado e aplica DragonBurn, que causa dano ao longo do tempo.",
            "scroll of torment": "Causa dano leve e reduz a chance de crítico do alvo em 200% por 3 s.",
            "scroll of underworld": "Uma bomba espiritual salta entre até 6 alvos e ganha dano a cada salto.",
            "scroll of void strike": "Golpe forte que soma ao dano da arma um bônus baseado na sua vida e mana atuais.",
            "scroll of weaken": "Causa dano leve e reduz o dano que o alvo causa por 6 s.",
            "scroll of wind strike": "Rajadas de vento causam dano alto ao alvo.",
            "scroll of wither": "Enfraquece o alvo, reduzindo o dano dos ataques dele em 30% por 4 s.",
            "speed bracer bites": "Aumenta a Velocidade em 40%.",
            "senna's buns": "Aumenta muito o dano por pouco tempo.",
            "snacks": "Aumenta sua vida.",
            "inspiration brand energy drink (™)": "Dá energia! Mas nada de asas, viu?",
            "inspiration brand energy drink (tm)": "Dá energia! Mas nada de asas, viu?",
            "clarity cordial": "Aumenta a Sabedoria em 50%.",
            "sparrow's blood": "Esquiva +50% e Velocidade +20%. Também regenera sua vida ao longo do tempo.",
            "viper's blood": "Velocidade +50% e chance de crítico +50%.",
            "airther vitae": "Recupera toda a mana.",
            "aqua lumina": "Reduz o dano recebido de mortos-vivos e regenera sua vida ao longo do tempo.",
            "ashray water": "Regenera muita vida ao longo do tempo e reduz o dano recebido.",
            "bloodspice": "Regenera muita vida ao longo do tempo e reduz o dano recebido.",
            "mog water": "Regenera muita vida ao longo do tempo e reduz o dano recebido.",
            "water of life": "Regenera muita vida ao longo do tempo e reduz o dano recebido.",
            "wind at your back": "Aumenta a Velocidade em 20%.",
            "winds of fury": "Aplica WindFury, que causa dano ao longo do tempo com base em uma porcentagem crescente do dano da arma.",
            "bottled lightning": "Lança um raio que atinge até 4 alvos e perde dano a cada salto.",
            "breath of life": "Recupera vida com base no dano da sua arma.",
            "steal their breath": "Rouba parte da vida do alvo e a transfere para você.",
            "ae energy drink": "Uma dose de vitamina B12 que aumenta a Esquiva. Por um curto período, nenhum ataque acerta você.",
            "ae str boost": "Aumenta o dano por pouco tempo.",
            "anti-con rot cookies": "Biscoitos com uma cobertura especial que regenera sua vida ao longo do tempo.",
            "astravian bun": "Aumenta o dano e a defesa em 5% por 15 s. Recarga de 60 s.",
            "bananach's last will": "O cristal de Bananach escureceu, mas ainda protege você dos raios mais fortes de Iona.",
            "bixx bento": "Recupera vida com base no dano da sua arma.",
            "blessed coffee of the lightguard": "Aumenta seu dano e sua defesa contra mortos-vivos.",
            "boar's feet in salted-butter sauce": "Regenera sua vida ao longo do tempo e reduz o dano recebido.",
            "braised boar with oishii's secret spices": "O tempero secreto de Oishii aumenta seu dano por pouco tempo.",
            "caramel egg": "Recupera toda a mana e dá um brilho saudável.",
            "chaotic egg": "Escove mais rápido! MAIS RÁPIDO! Acerte um crítico ou algo assim!",
            "chocolate egg": "Recupera vida com base no dano da sua arma.",
            "clawgurt": "Aumenta o dano em 75% por 15 s.",
            "coconut milk": "Que delícia! O coco é mesmo o fruto da vida!",
            "crawling chaos": "Uma massa de tentáculos que reduz todo o dano recebido em 25% por 15 s.",
            "creeping horror": "Um lanche roxo e borbulhante que aumenta a Resistência e a Força.",
            "creme egg": "Recupera uma quantidade moderada de vida e dá um brilho saudável por pouco tempo.",
            "cuppycake": "Nossa, quanto açúcar! Uau!",
            "damage donuts": "Rosquinhas que aumentam o dano por pouco tempo.",
            "diseased drachma": "Uma moeda contaminada que afeta até mortos-vivos. Use enquanto o Devourer of Souls estiver coletando almas.",
            "golden egg": "Recupera vida e aplica Righteous, que aumenta a cura recebida em 25% por 10 s.",
            "haunted muffin": "Um bolinho assombrado que recupera vida com base no dano da sua arma.",
            "healthy munchies": "Aumenta a Esquiva. Por um curto período, nenhum ataque acerta você.",
            "healthy snacks": "Aumenta sua vida.",
            "hole-y cheese": "As proteínas deste queijo aumentam a Resistência e a Força.",
            "holy wasabi": "Dobra o dano contra mortos-vivos enquanto estiver equipado.",
            "kalamitous kalimari": "Força e Resistência +40% por 30 s. Recarga de 60 s.",
            "kraken energy drink": "Uma dose de energia que aumenta sua Esquiva.",
            "light yogurt": "Aumenta a Velocidade em 40%.",
            "meat": "Carne dá força! Aumenta muito seu dano por pouco tempo.",
            "popping \"boba tea\"": "Um chá doce que regenera sua vida ao longo do tempo. As bolinhas parecem estar de olho em você.",
            "rainbow egg": "Aumenta o Poder de Cura em 25% por 10 min.",
            "shadow egg": "Aumenta o dano em 75% e o custo de mana em 15% por 35 s.",
            "taro cake": "Aumenta sua vida.",
            "trollola terrine": "As folhas de Trollola dão tanta energia que nada consegue atingir você!",
            "vigil": "Evita pesadelos. Não funciona se você já estiver tendo um.",
            "vulture meat with burrberry juice": "Aumenta a Esquiva. Por um curto período, nenhum ataque acerta você.",
            "wasabi": "Dobra o dano contra mortos-vivos enquanto estiver equipado."
        };

        private static function itemName(item:Object):String {
            return String(item.sName).toLowerCase().replace(/^\s+|\s+$/g, "").replace(/’/g, "'");
        }

        private static function matches(item:Object):Boolean {
            if (!item || !("sType" in item) || !("sName" in item)) return false;
            var type:String = String(item.sType).toLowerCase();
            if (type != "item" && type != "equip item" && type != "serveruse" && type != "clientuse")
                return false;
            var name:String = itemName(item);
            return descriptions.hasOwnProperty(name)
                || flasks.hasOwnProperty(name.replace(/^(basic|potent|unstable) /, ""));
        }

        public static function iconView(item:Object):Object {
            // resolveLinkage already checks the class and falls back to sIcon
            // for client-use items. Only this temporary view goes to the resolver.
            if (!matches(item) || !("sFile" in item) || !item.sFile || String(item.sFile).toLowerCase() == "none")
                return item;
            return {sType:"clientuse", sFile:item.sFile,
                sIcon:(!item.sIcon || item.sIcon == "none") ? "iibag" : item.sIcon};
        }

        public static function descriptionView(item:Object):Object {
            if (!matches(item) || !("sDesc" in item) || !item.sDesc) return item;
            var name:String = itemName(item);
            var pt:String = descriptions.hasOwnProperty(name)
                ? descriptions[name] : translate(name, String(item.sDesc));
            if (!pt) return item;
            if (/\b(?:potions?|scrolls?|food items?) must be equipped/i.test(String(item.sDesc)))
                pt += "\nEquipe para usar na barra de ações.";
            var view:Object = {};
            for (var key:String in item) view[key] = item[key];
            view.sDesc = pt;
            return view;
        }

        private static const attributes:Object = {
            "dodge":"Esquiva", "all damage":"Dano causado", "all mana costs":"Custo de mana",
            "all incoming damage":"Dano recebido", "damage output":"Dano causado",
            "physical damage":"Dano físico", "magical damage":"Dano mágico",
            "magic damage":"Dano mágico", "healing received":"Cura recebida",
            "heal power":"Poder de cura", "healing potential":"Poder de cura",
            "hit chance":"Precisão", "hit":"Precisão", "evasion":"Esquiva",
            "critical strike damage":"Dano crítico", "critical strike chance":"Chance de crítico",
            "critical chance":"Chance de crítico", "haste":"Velocidade",
            "strength":"Força", "intelligence":"Inteligência", "wisdom":"Sabedoria",
            "endurance":"Resistência", "luck":"Sorte", "dexterity":"Destreza",
            "hit and critical strike chance":"Precisão e chance de crítico",
            "hit and critical chance":"Precisão e chance de crítico"
        };

        private static function translate(name:String, original:String):String {
            var s:String = original.toLowerCase().split("\uFEFF").join("").replace(/\s+/g, " ")
                .replace(/^\s+|\s+$/g, "").replace("ten minutes", "10 minutes");
            // One published description lists two incompatible haste values.
            // Keep both visible instead of choosing a bonus for the player.
            if (name == "unstable swiftness elixir" && s.indexOf("35% 10%") >= 0)
                return "Velocidade +35% ou +10% (o jogo informa ambos).\nEsquiva -5% por 10 min.";
            var m:Array = /^(?:used? to )?(increase|reduce) (?:your )?(.+?) by (\d+%)(?:,? (.+?))? (?:for|in) (\d+) (minutes?|seconds?)\.?/.exec(s);
            if (m && attributes[m[2]]) {
                var effect:String = attributes[m[2]] + (m[1] == "increase" ? " +" : " -") + m[3];
                var extra:String = m[4] || "";
                if (extra == "but slightly reduces your chance to dodge")
                    effect += ", com leve queda na esquiva";
                else if (extra == "but slightly increase all mana costs")
                    effect += ", com leve aumento no custo de mana";
                else if (extra) {
                    var mod:Array = /^(and|but) (?:also )?(?:(?:reduces?|decreases?|lower|increase) )?(?:your )?(.+) by (\d+%)$/.exec(extra);
                    if (!mod || !attributes[mod[2]]) return null;
                    var positive:Boolean = mod[1] == "and" || mod[2] == "all mana costs";
                    effect += "  |  " + attributes[mod[2]] + (positive ? " +" : " -") + mod[3];
                }
                return effect + (extra ? "\nDuração de " : " por ") + m[5] + (m[6].charAt(0) == "m" ? " min." : " s.");
            }
            m = /^used? to regenerate health for (\d+) minutes?/.exec(s);
            if (m) return "Regenera sua vida por " + m[1] + " min.";
            m = /^restores? all mana and reduces all mana costs? by (\d+%) for (\d+) seconds\.?(?: \((\d+) sec[^)]*\))?/.exec(s);
            if (m) return "Recupera toda a mana e reduz o custo de mana em " + m[1] + " por " + m[2] + " s."
                + (m[3] ? "\nRecarga de " + m[3] + " s." : "");
            m = /^restores (.+?) and applies righteous increasing all healing (?:received|recieved) by (\d+%) for (\d+) seconds/.exec(s);
            if (m) {
                var heal:String = m[1].indexOf("3 friendly") >= 0 ? "Recupera muita vida de até 3 aliados."
                    : (m[1] == "health" ? "Recupera vida." : "Recupera muita vida.");
                return heal + "\nRighteous aumenta a cura recebida em " + m[2] + " por " + m[3] + " s.";
            }
            switch (name) {
                case "elders' blood":
                    return "Aumenta muito seu poder de combate, mas causa dano a você ao longo do tempo.";
                case "health potion": return "Recupera vida com base no dano da arma. Equipe antes de usar.";
                case "health potion???": return "\"Recupera toda a sua vida.\" - Grimskull";
                case "mana potion": return "Recupera toda a mana. Equipe antes de usar.";
                case "heart potion": return "Recupera vida.";
                case "life potion": return "Recupera uma quantidade excepcional de vida.";
                case "greater health potion": case "vigor potion": return "Recupera muita vida.";
                case "essence potion": return "Recupera mana.";
                case "resolve potion": return "Recupera muita mana.";
                case "soul potion": return "Recupera toda a mana.";
                case "endurance draught": return "Aumenta a Resistência em 50%.";
                case "felicitous philtre": return "Aumenta a Sorte em 50%.";
                case "fleet foot philtre": return "Velocidade +15% e Esquiva +50% por 15 s.";
                case "potion of evasion": return "Velocidade +15% e Esquiva +50%.";
                case "potion of speed": return "Aumenta a Velocidade em 20%.";
                case "potion of sleeping": return "Faz você dormir e recupera sua vida.";
                case "potion of inscrutable mutation": return "Aumenta um atributo aleatório entre Velocidade, Crítico, Esquiva e Precisão.";
                case "dark potion": return "Abra a caixa sombria de Twilly, se tiver coragem! Equipe a poção para causar muito mais dano por pouco tempo.";
                case "globrush (r) lightbeam elixir": case "lightbeam elixir":
                    return "Recupera uma quantidade moderada de vida e dá um brilho saudável por pouco tempo.";
                case "globrush sparklebeam elixir": case "sparklebeam elixir": return "Recupera toda a mana e dá um brilho saudável.";
                case "elixir of haste": return "Escove mais rápido! MAIS RÁPIDO! Acerte um crítico ou algo assim!";
                case "elixir of regeneration": return "Ninguém leva a sério um herói sem gengivas saudáveis. É verdade!";
                case "shriekward potion": return "Beba sob o efeito do grito de uma Harpy Naga. Se beber antes, pode não funcionar.";
            }
            return null;
        }
    }
}
