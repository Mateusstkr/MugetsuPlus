package mugetsu {
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.text.TextLineMetrics;
    import flash.utils.getQualifiedClassName;

    // Only the inventory's enhancement header calls these helpers.
    public final class EnhancementTips {
        // AQW supplies each cell as a label and value, or label, old value,
        // arrow and new value. Preserve its fonts, comparison colors and hit areas.
        private static const STATS:Object = {
            STR: ["Força", 0xFF6868], INT: ["Inteligência", 0x60AFFF],
            DEX: ["Destreza", 0x61DB89], WIS: ["Sabedoria", 0xFFD36A],
            END: ["Resistência", 0xFF994F], LCK: ["Sorte", 0xC597FF]
        };

        // The embedded small caps font used by tCat has no accented glyphs.
        private static const categories:Object = {
            "Tank Melee":"Tanque corpo a corpo", "Dodge Melee":"Esquiva corpo a corpo",
            "Full Hybrid":"Estilo misto", "Power Melee":"Poder corpo a corpo",
            "Offensive Caster":"Magia ofensiva", "Defensive Caster":"Magia defensiva",
            "Power Caster":"Poder arcano", "Luck Hybrid":"Estilo misto com sorte",
            "Adventurer":"Aventureiro"
        };

        public static function overviewCategory(field:Object):void {
            if (field && categories.hasOwnProperty(field.text)) field.text = categories[field.text];
        }

        public static function overviewGear(field:Object):void {
            if (field && field.text.indexOf("None") >= 0)
                field.text = field.text.replace(/\bNone\b/g, "Nenhum");
        }

        public static function formatStats(frame:Object, item:Object):void {
            if (!item || ["Weapon", "he", "ar", "ba"].indexOf(item.sES) < 0) return;
            var grid:Sprite = frame.mcStats as Sprite;
            var column:int = int(frame.w / 3);
            if (!grid || !grid.visible || column <= 8) return;

            var rows:Array = [];
            for (var i:int = 0; i < grid.numChildren; i++) {
                var cell:Sprite = grid.getChildAt(i) as Sprite;
                if (!cell || (cell.numChildren != 2 && cell.numChildren != 4)) continue;
                var label:TextField = cell.getChildAt(0) as TextField;
                if (!label || !STATS.hasOwnProperty(label.text)) continue;
                var stat:Array = STATS[label.text];
                if (cell.name.toUpperCase() != "T" + label.text) continue;
                var fields:Array = [];
                for (var k:int = 0; k < cell.numChildren; k++) {
                    var part:TextField = cell.getChildAt(k) as TextField;
                    if (part) fields.push(part);
                }
                if (fields.length != cell.numChildren) continue;
                label.text = stat[0];
                label.textColor = stat[1];
                rows.push(fields);
            }
            if (!rows.length) return;
            alignCells(rows, column - 6);

            // The preview backdrop has different insets from the text frame.
            // Move only the stat cells, leaving boost icons and totals in place.
            if (!frame.fParent || !frame.fParent.frames) return;
            for each (var entry:Object in frame.fParent.frames) {
                var bg:Object = entry.mc;
                if (getQualifiedClassName(bg) != "LPFFrameBackdrop" ||
                    frame.y < bg.y || frame.y >= bg.y + bg.h) continue;
                var center:Number = bg.x + bg.w / 2 - frame.x - grid.x;
                var span:Number = Math.min(3, rows.length) * column - 6;
                var shift:Number = center - span / 2;
                for each (var row:Array in rows) {
                    row[0].parent.x += shift;
                }
                break;
            }
        }

        private static function alignCells(rows:Array, width:int):void {
            // Measure the full grid before positioning any field. Each column
            // uses the same label, value and comparison stops in both rows.
            var widths:Array = [0, 0, 0, 0];
            var compare:Boolean = rows[0].length == 4;
            var ascent:Number = 0;
            var descent:Number = 0;
            var fields:Array;
            var field:TextField;
            var i:int;
            for each (fields in rows) {
                for (i = 0; i < fields.length; i++) {
                    field = fields[i];
                    var fmt:TextFormat = field.getTextFormat();
                    fmt.size = compare ? (i == 3 ? 11 : 10) : (i == 0 ? 10 : 12);
                    field.setTextFormat(fmt);
                    widths[i] = Math.max(widths[i], field.textWidth);
                    var line:TextLineMetrics = field.getLineMetrics(0);
                    ascent = Math.max(ascent, line.ascent);
                    descent = Math.max(descent, line.descent);
                }
            }

            var gap:Number = compare ? 3 : 4;
            var used:Number = widths[0] + widths[1] + widths[2] + widths[3];
            var scale:Number = Math.min(1, (width - gap) / Math.max(1, used));
            var left:Number = (width - used * scale - gap) / 2;
            var baseline:Number = (20 + (ascent - descent) * scale) / 2;
            for each (fields in rows) {
                var x:Number = left;
                for (i = 0; i < fields.length; i++) {
                    field = fields[i];
                    field.scaleX = field.scaleY = scale;
                    // Left-align names, right-align numbers and share a baseline.
                    var offset:Number = i == 0 ? 0 : widths[i] - field.textWidth;
                    field.x = x + (offset - 2) * scale;
                    field.y = baseline - (field.getLineMetrics(0).ascent + 2) * scale;
                    x += widths[i] * scale;
                    if (i == 0) x += gap;
                }
            }
        }

        // Negative IDs are local to the tooltip, never written to an item.
        // The comparison view has separate Current/New headers.
        public static function passive(label:String, pattern:Object, item:Object, preview:Object):int {
            if (label != "Enhancement: " || !pattern || !item || preview) return 0;
            var helm:Boolean = item.sES == "he";
            if (!helm && item.sES != "ba") return 0;
            switch (pattern.sName) {
                case "Forge": return item.ProcID ? 0 : -10;
                case "Absolution": return helm ? 0 : -11;
                case "Avarice": return helm ? 0 : -12;
                case "Vainglory": return helm ? 0 : -24;
                case "Vim": return helm ? -25 : 0;
                case "Examen": return helm ? -26 : 0;
                case "Pneuma": return helm ? -27 : 0;
                case "Anima": return helm ? -28 : 0;
                case "Penitence": return helm ? 0 : -29;
                case "Lament": return helm ? 0 : -30;
            }
            return 0;
        }

        private static function green(s:String):String {
            return "<font color='#007A00'>" + s + "</font>";
        }
        private static function blue(s:String):String {
            return "<font color='#0033AA'>" + s + "</font>";
        }
        private static function orange(s:String):String {
            return "<font color='#AA3300'>" + s + "</font>";
        }

        private static function cape(name:String, gain:String, cost:String):String {
            return "<b>" + name + "</b>\n" + blue("Efeito passivo da capa") +
                   "\n\n" + green(gain) + "\n" + orange(cost);
        }

        private static function helm(name:String, stat:String, ether:Boolean):String {
            return "<b>" + name + (ether ? " · Ether" : " · Clairvoyance") + "</b>\n" +
                   blue("Efeito passivo do elmo") + "\n\n" +
                   green(ether ? "Reduz o custo de mana em 33%." : "Aumenta a chance de acerto em 10%.") +
                   "\n\nPrioriza " + stat + " e reduz a Resistência, diminuindo sua vida máxima.";
        }

        // Keep the original skill names, so players can match them to items and buffs.
        public static function describe(id:int, procs:Object):String {
            switch (id) {
                case -10: return "<b>Forge</b>\n" + blue("Encantamento básico") +
                    "\n\nAumenta Força, Inteligência e Sorte. Não concede um efeito especial.";
                case -11: return cape("Absolution", "+50% de potência de cura.", "-20% de dano físico causado.");
                case -12: return cape("Avarice", "+10% de velocidade.", "-35% de resistência a dano.");
                case -24: return cape("Vainglory", "+15% de dano causado.", "-50% de cura recebida.");
                case -25: return helm("Vim", "Destreza", true);
                case -26: return helm("Examen", "Sabedoria", true);
                case -27: return helm("Pneuma", "Inteligência", false);
                case -28: return helm("Anima", "Força", false);
                case -29: return cape("Penitence", "+25% de resistência a dano.", "-25% de dano contínuo causado.");
                case -30: return cape("Lament", "+20% de chance de crítico.", "-5% de velocidade.");
            }

            var p:Object = procs && procs[String(id)];
            if (!p || !p.nam) return null;
            // Some previews supply the native passive instead of our item header.
            if (id >= weaponKeys.length || id == 1) {
                switch (String(p.nam).toLowerCase()) {
                    case "ether": return "<b>Ether</b>\n\n" + green("Reduz o custo de mana em 33%.");
                    case "clairvoyance": return "<b>Clairvoyance</b>\n\n" + green("Aumenta a chance de acerto em 10%.");
                    case "absolution": return describe(-11, null);
                    case "avarice": return describe(-12, null);
                    case "vainglory": return describe(-24, null);
                    case "penitence": return describe(-29, null);
                    case "lament": return describe(-30, null);
                }
            }
            var effect:String = weapon(id, String(p.nam));
            if (!effect) return null;

            // Use the live skill data for the activation, cooldown, range and targets.
            var text:String = "<b>" + p.nam + "</b>\n";
            var slot:String = ({aa:"ataque automático", a1:"habilidade 1", a2:"habilidade 2",
                                a3:"habilidade 3", a4:"habilidade 4"})[p.ref];
            if (p.pct > 0) {
                var chance:String = String(Math.round(p.pct * 10) / 10).replace(".", ",");
                text += green(chance + "% de chance" +
                    (slot ? (p.ref == "aa" ? " no " : " na ") + slot : "")) + "\n";
            }
            if (p.mp > 0) text += blue(String(p.mp)) + " de mana · ";
            if (p.cd != null) text += orange(String(p.cd / 1000).replace(".", ",") + " s") + " de recarga\n";
            var type:String = ({p:"Físico", ph:"Físico", aa:"Físico", m:"Mágico",
                                ma:"Dano verdadeiro", pm:"Híbrido", mp:"Híbrido"})[p.typ];
            if (type) text += type + "\n";
            if (p.tgt == "s") {
                text += blue("Afeta você.");
            } else {
                var count:int = int(p.tgtMax) || 1;
                var targets:String = count > 1 ? "até " + count + " alvos" : "1 alvo";
                if (p.range != null) text += (p.range >= 808 ?
                    blue(p.range >= 3000 ? "Alcance infinito" : "Alcance longo") :
                    orange(p.range <= 301 ? "Alcance curto" : "Alcance médio")) + " · ";
                text += p.tgt == "f" ? blue(targets + (count > 1 ? " aliados" : " aliado")) : orange(targets);
            }
            return text + "\n\n" + effect;
        }

        // AQW's statsPanel.getProc uses IDs 2..15. Tooltip names can differ
        // from the pattern names, so use the same keys as the game.
        private static const weaponKeys:Array = [
            null, null, "spiral carve", "awe blast", "health vamp", "mana vamp",
            "powerword die", "lacerate", "smite", "valiance", "arcana's concerto",
            "acheron", "elysium", "praxis", "dauntless", "ravenous"
        ];

        private static function weapon(id:int, name:String):String {
            var key:String = id >= 2 && id < weaponKeys.length ? weaponKeys[id] :
                name.toLowerCase().replace(/[‘’]/g, "'").replace(/^\s+|\s+$/g, "");
            switch (key) {
                case "spitfire":
                case "one-eyed gem":
                    return "Causa 100% de dano mágico.";
                case "spiral carve":
                    return "Causa 200% de dano híbrido.\n\nSua chance de crítico aumenta em 25% por 10 s.";
                case "awe blast":
                    return "Causa 100% de dano híbrido.\n\nReduz a defesa e a chance de crítico do alvo em 15% por 10 s.";
                case "health vampire":
                case "health vamp":
                    return "Causa 80% de dano híbrido como dano verdadeiro.\n\nVocê recupera 125% do dano base em vida, antes dos bônus de atributos.";
                case "mana vampire":
                case "mana vamp":
                    return "Causa 50% de dano verdadeiro, calculado com base no dano híbrido.\n\nVocê recupera 10 de mana.";
                case "power word die":
                case "powerword die":
                    return "Causa 999.999 de dano verdadeiro.";
                case "laceration":
                case "lacerate":
                    return "O golpe sempre acerta e causa 80% de dano físico crítico.\n\nReduz em 10% a esquiva, a chance de acerto e a velocidade do alvo por 15 s.";
                case "smite":
                    return "Causa 500% de dano híbrido.";
                case "valiance":
                    return "Por 20 s, aumenta sua Força, Destreza, Inteligência, Sabedoria e Resistência em 30% e sua Sorte em 15%.\n\nEsses bônus multiplicam os demais bônus de atributos.";
                case "arcana's concerto":
                    return "Causa 50% de dano híbrido.\n\nPor 22 s, cada acúmulo aumenta em 2% o dano físico e mágico recebido pelo alvo. Máximo de 11 acúmulos (22%).";
                case "acheron":
                    return "Causa 80% de dano mágico. Sempre acerta e é crítico.\n\nCada alvo concede 1 acúmulo de Stygian (até 30). Você sofre dano contínuo com base na vida máxima.\n\nPor 6 s, ganha 30% de dano e de chance de acerto. Stygian impede Arcane Shield e Safeguard.";
                case "elysium":
                    return "Causa de 250% a 1.125% de dano mágico. Quanto menos mana, maior o dano. Sempre acerta e nunca é crítico.\n\nPor 8 s, ganha 10% de dano e recupera 4 de mana por segundo. Cada alvo concede uma cura contínua que se acumula até 3 vezes.";
                case "praxis":
                    return "Causa 70% de dano híbrido.\n\nDurante 2 s, Spinning Dragon anula o próximo golpe do alvo.\n\nPor 8 s, Praxis reduz a esquiva do alvo em 5% e impede uma nova aplicação de Spinning Dragon. Cada acerto seguinte de Praxis no mesmo alvo causa 10% a mais de dano.";
                case "dauntless":
                    return "Causa de 190% a 570% de dano físico. Quanto menos vida, maior o dano. Sempre acerta, é crítico e rouba vida.\n\nPor 12 s, ganha 15% de chance de crítico e 25% de velocidade. O custo de mana cai pela metade.\n\nDecay impede que você receba cura por 6 s.";
                case "ravenous":
                    return "Causa de 75% a 338% de dano híbrido. Quanto menor a porcentagem de vida do alvo, maior o dano.\n\nPor 10 s, ganha 10% de dano e 25% de chance de crítico.\n\nConsumed reduz o dano e a chance de crítico do alvo em 10% por 10 s, mais 1% por acúmulo, até 30%.";
            }
            return null;
        }
    }
}

include "Consumables.as"
