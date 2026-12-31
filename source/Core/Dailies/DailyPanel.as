package mugetsu {
    import flash.display.DisplayObjectContainer;
    import flash.display.Sprite;
    import flash.events.MouseEvent;
    import flash.net.URLRequest;
    import flash.net.navigateToURL;
    import flash.text.TextField;
    import flash.text.TextFormat;

    public final class DailyPanel {
        private static const ACTION:String = "mugetsuDailies";
        // Quest, goal, Wiki page, access, reset field, bit, optional Wiki tab.
        // AQW quest metadata cross-checked against AQWikiTools and the public
        // QuestData.json catalogue. Only the game's character data supplies progress.
        private static const groups:Array = [
            [
                ["Experiment 107: Elder's Blood Potion", "Void Highlord", "daily-quest-board-s-quests", false, "id0", 25],
                ["Wrong Turn at Voidbuquerque", "Recursos de Nulgath", "daily-quest-board-s-quests", false, "id4", 13],
                ["Tokens of Collection", "The Collector", "daily-quest-board-s-quests", false, "id1", 14],
                ["Glacera Ice Token", "Cryomancer", "daily-quest-board-s-quests", false, "id3", 19],
                ["LEGEND: Glacera Ice Token", "Cryomancer", "daily-quest-board-s-quests", true, "id3", 19],
                ["Shurpu Blaze Tokens", "Pyromancer", "daily-quest-board-s-quests", false, "id2", 2],
                ["MEMBER: Shurpu Blaze Tokens", "Pyromancer", "daily-quest-board-s-quests", true, "id2", 2],
                ["The Encroaching Shadows (Daily)", "NSoD · 50 Void Auras", "daily-quest-board-s-quests", false, "id2", 24],
                ["Glimpse Into The Dark (Daily)", "NSoD · 100 Void Auras", "daily-quest-board-s-quests", true, "id2", 23],
                ["Mine Crafting", "Blinding Light of Destiny", "daily-quest-board-s-quests", false, "id1", 29],
                ["Hard Core Metals", "Armadura de Sepulchure", "daily-quest-board-s-quests", true, "id1", 30],
                ["Ultra Ezrajal", "Exalted Apotheosis", "sir-cole-s-quests", false, "id4", 4],
                ["Ultra Warden", "Exalted Apotheosis", "sir-cole-s-quests", false, "id4", 5],
                ["Ultra Engineer", "Exalted Apotheosis", "sir-cole-s-quests", false, "id4", 6],
                ["Ultra Avatar Tyndarius", "Avatar Tyndarius Insignia", "galanoth-s-quests", false, "id4", 8],
                ["Ultra Iara", "Iara Insignia", "batista-s-quests", false, "id4", 9],
                ["Batara Kala", "Kala Insignia", "ki-sama-s-quests", false, "id4", 7],
                ["ShadowScythe Class Daily", "ShadowScythe General", "gravelyn-s-quests", false, "id3", 21],
                ["ShadowScythe Quest Legend", "ShadowScythe General", "gravelyn-s-quests", true, "id3", 20],
                ["A Grain of Dirt", "Pearl of Nulgath", "malakai-s-katana-pet-s-quests", false, "id5", 4],
                ["A Lovely Quest-ion (Daily)", "NCS Gem", "ncs-quests", false, "id4", 26],
                ["A Twisted Mess", "Reputação · Vampire", "brysin-s-quests", true, "id0", 18],
                ["A Wolf's Tale", "Reputação · Vampire", "brysin-s-quests", false, "id0", 17, "A Wolf's Tail"],
                ["Alarm a Llama!", "Reputação · Dwarfhold", "daily-quest-board-s-quests", false, "id0", 0],
                ["Asphodel Poppies (Daily Quest)", "Conquest's Point", "horseman-of-conquest-s-quests", false, "id5", 7, "Asphodel Poppies"],
                ["Asphodel Poppies (Legend) (Daily Quest)", "Conquest's Point", "horseman-of-conquest-s-quests", true, "id5", 7, "Asphodel Poppies (Legend)"],
                ["Asterism's Toll", "Star of the Empyrean", "empress-ai-no-miko-s-quests", false, "id4", 29],
                ["Axiom", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Bad Reputation", "Reputação · Mythsong", "jon-jett-s-quests", false, "id0", 23],
                ["Balance the Scales", "Reputação · Dwarfhold", "daily-quest-board-s-quests", false, "id0", 4],
                ["Battle Under Battleon", "Reputação · Good", "king-alteon-s-good-quests", false, "id0", 13],
                ["BeastMaster Challenge", "Reputação · BeastMaster", "faith-s-quests", true, "id3", 31],
                ["Beat Up Master For My Enjoyment", "Reputação · Grimskull Trolling", "daily-quest-board-s-quests", false, "id4", 19],
                ["Become the Desterrat Moya (Daily)", "Reputação · Evil", "knave1-s-quests", true, "id1", 28],
                ["Blessing of Order", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Blood for Darkblood", "Reputação · ThunderForge", "hindar-s-quest", false, "id2", 7],
                ["Blood-Dyed Stones", "Obsessor Commander", "teka-s-quests", false, "id4", 30],
                ["Bone Roam", "Reputação · Lycan", "faopaw-s-quests", true, "id0", 22],
                ["Brace-r Yourself!", "Reputação · Good", "king-alteon-s-good-quests", true, "id0", 14],
                ["Break Into the Hoard", "Equipamentos BoneBreaker", "shara-kinrunner-s-quests", false, "id3", 16],
                ["Bugged by Rares!", "The Collector", "daily-quest-board-s-quests", true, "id1", 17],
                ["Catering to Craftsmanship", "Reputação · Brightoak", "zephyr-wildwood-s-quests", false, "id2", 5],
                ["Chaorrupted Dark Fire", "Legion Token", "hardcore-paragon-pet-s-quests", false, "id3", 0],
                ["Chaorruption Destruction", "Reputação · Chaos", "warlic-s-quests", false, "id2", 16],
                ["Contender Challenge", "Nulgath · Uni 13 e diamantes", "nulgath-challenge-pet-s-quests", false, "id2", 21],
                ["Cryptbreaker Daily Challenge", "Razorclaw Merge", "galanoth-s-quests", true, "id3", 7],
                ["Darkblood Life's Blood", "Enchanted Dark Blood", "windren-s-quest", false, "id2", 8],
                ["Dawn Breaks (Daily Bonus)", "Sliver of Sunlight", "daily-quest-board-s-quests", false, "id4", 16],
                ["Dead-forestation", "Reputação · Doomwood", "lady-speedstyk-s-quests", true, "id1", 1],
                ["Decorate the Dance Academy", "Reputação · Troll", "samba-s-quests", true, "id1", 8],
                ["Defend the Weak", "Reputação · Northpointe", "magnus-steel-s-quests", false, "id3", 27],
                ["Delectable Desert Desserts", "Reputação · Sandsea", "bastet-s-quests", true, "id0", 30],
                ["Dogfight", "Reputação · Vampire", "brysin-s-quests", true, "id0", 21],
                ["Doom Member Free Spin", "Giro na Wheel of Doom", "wheel-of-doom", true, "id2", 14],
                ["Dragon Scales", "Dragão", "khuddar-khamundi-s-quests", false, "id5", 3],
                ["Dulcify", "Cinders of a Champion", "aleister-s-quests", false, "id5", 8],
                ["Ecto-Skeleton Armor-Enabler", "Reputação · Doomwood", "lady-speedstyk-s-quests", true, "id1", 2],
                ["Elemental Mastery: Study Session", "Reputação · Elemental Master", "warlic-s-quests", true, "id2", 19],
                ["Elemental Reagent Hunt", "Reagentes elementais", "drakor-s-quests", false, "id3", 6, "Elemental Reagant Hunt"],
                ["Embrace Your Chaos (Daily)", "Drakath's Armor", "daily-quest-board-s-quests", false, "id3", 9],
                ["Encyclopedia Trollica", "Reputação · Troll", "sokrakiis-quests", true, "id1", 5],
                ["Eve of the Reap (Daily Quest)", "Conquest's Point", "horseman-of-conquest-s-quests", false, "id5", 6],
                ["Eve of the Reap (Legend) (Daily Quest)", "Conquest's Point", "horseman-of-conquest-s-quests", true, "id5", 6],
                ["Experiment 231: Sparrow Blood Potion", "Sparrow's Blood", "daily-quest-board-s-quests", false, "id0", 26],
                ["Experiment 808: Viper's Blood Potion", "Viper's Blood", "reens-quests", false, "id0", 27],
                ["Fearsome Forest Fabrics", "Reputação · Yokai", "nekomimi-s-quest", false, "id0", 10],
                ["Feast of Famine Gauntlet (Daily)", "Famine Badge", "dage-the-evil-s-quests", false, "id3", 3],
                ["Feed the Hungry", "Reputação · Northpointe", "cleric-crystal-s-quests", true, "id3", 25],
                ["Fins up!", "Fishin' Chips", "faith-s-quests", true, "id1", 25],
                ["Fire Gem", "Burn it Down", "cleric-dawn-s-quests", false, "id0", 9],
                ["Firewater in your Veins", "Aquatica Gratia", "ll-rillor-s-quests", true, "id1", 23],
                ["Flourishes and Furbelows", "Reputação · ChronoSpan", "tek-s-quests", true, "id2", 1],
                ["Forged in Battle", "Reputação · Embersea", "makhai-s-quests", false, "id3", 30],
                ["Fossil Find Fiend", "Reputação · Troll", "sokrakiis-quests", true, "id1", 4],
                ["Free Daily Boost", "Boost diário", "ragnar-s-quests", true, "id3", 28],
                ["Frenzy Feast", "Adeptus Relic", "holothurian-s-quests", false, "id4", 18],
                ["Frogzard Legs", "Frogzard", "khuddar-khamundi-s-quests", false, "id5", 1],
                ["Frozen Cycle (Daily Bonus)", "Ecliptic Offering", "daily-quest-board-s-quests", false, "id4", 17],
                ["Fungi for a Fun Guy", "Reputação · Brightoak", "aven-greywhorl-s-quests", true, "id2", 4],
                ["Gold Digger", "Artix's Mini Golden Statue", "castle-of-bone-s-quests", false, "id0", 8],
                ["Gorillaphant Tusks", "Gorillaphant", "khuddar-khamundi-s-quests", false, "id5", 2],
                ["Grizzly Situation", "Reputação · Dwarfhold", "daily-quest-board-s-quests", false, "id0", 1],
                ["GRUMBLE, GRUMBLE...", "Nulgath · Blood Gem e Diamond", "crag-s-quests", false, "id4", 1],
                ["Guardians of the North", "Reputação · Northpointe", "magnus-steel-s-quests", true, "id3", 26],
                ["Harmony", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Heart of Servitude", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Horchid Planting", "Reputação · Horc", "kagg-s-quests", true, "id1", 10],
                ["Humiliation of Conquest Gauntlet (Daily)", "Conquest Badge", "dage-the-evil-s-quests", false, "id3", 1],
                ["Hunter Gatherers", "Reputação · Horc", "sput-s-quests", true, "id1", 11],
                ["Ice Treasure Chest Quest", "Gilded Frostedge Blade", "icy-treasure-chest-and-quest-s-quest", false, "id3", 24],
                ["Ichorus Defender Scythe", "Slimed DragonMaster Scythe", "dragonmaster-stonescythe-s-quests", false, "id3", 23],
                ["Inquisitor Inquiry", "Golden Inquisitor · conjunto", "gravelyn-s-quests", false, "id0", 15],
                ["Iona the Isolated", "Lothian's Lightning", "kieran-lathurna-s-quests", false, "id3", 14],
                ["Kaiju Naval Commander Creation", "Kaiju Naval Commander", "kaiju-corsair-chest-s-quest", false, "id3", 26, "Kaiju Naval Commander Recreation"],
                ["Kill It With Fire", "Reputação · Embersea", "kyron-s-quests", true, "id3", 29],
                ["Legendary Chaorruption Investigation", "Reputação · Chaos", "warlic-s-quests", true, "id2", 15],
                ["Legendary Elemental Reagents", "Reagentes elementais", "drakor-s-quests", true, "id3", 5, "Legendary Elemental Reagant"],
                ["Letters in Henvelopes", "Reputação · Brethwren", "lindsay-lohen-s-quest", false, "id4", 12],
                ["Links To The Past", "Cysero's SUPER Hammer", "cysero-s-quests", false, "id1", 26],
                ["Lodes of Gold", "Cysero's Golden Yogurt", "cleric-dawn-s-quests", false, "id0", 7],
                ["Lore Style Surf and Turf", "Reputação · Sandsea", "bastet-s-quests", true, "id1", 3],
                ["Lucky Clovers", "Lucky Clover", "mog-o-rahilly-s-quests", false, "id4", 3],
                ["Lucky Clovers - Leprechauns Only", "Lucky Clover", "mog-o-rahilly-s-quests", false, "id4", 3],
                ["Make a Wish", "Coleção de Fountain Notes", "wishing-statue-s-quest", false, "id1", 21],
                ["Mastery of Death Gauntlet (Daily)", "Death Badge", "dage-the-evil-s-quests", false, "id3", 4],
                ["Material Horc in a Material World", "Reputação · Horc", "sput-s-quests", true, "id1", 9],
                ["Meme Quest", "Coleção de Duck Norris", "duck-norris-quests", false, "id4", 11],
                ["Moglin Companions", "Moglin MEAL", "daily-quest-board-s-quests", false, "id1", 31],
                ["Musical Crystals", "Reputação · Etherstorm", "mido-s-quests", true, "id1", 19],
                ["Naturally Unlucky", "Mad Weaponsmith", "cysero-s-quests", true, "id2", 3],
                ["Night Falls (Daily Bonus)", "Sliver of Moonlight", "daily-quest-board-s-quests", false, "id4", 15],
                ["Nightmare Fire", "Mad Weaponsmith", "cysero-s-quests", false, "id0", 2],
                ["No Pain, No Gain", "Reputação · Skye", "lord-granville-s-quests", false, "id4", 27],
                ["Odd's 'n' Ends", "Vinara's Odd Shop", "daily-quest-board-s-quests", false, "id2", 6],
                ["Oil Spills", "Reputação · Sandsea", "bastet-s-quests", true, "id0", 31],
                ["Omnomnoms", "Paddylump's Elixir", "paddylump-s-quests", false, "id0", 29],
                ["Ordinance", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Pain in the Neck", "Reputação · Lycan", "faopaw-s-quests", false, "id0", 19],
                ["Pet Food Delivery", "Ouro e experiência", "aria-s-quests", false, "id2", 1],
                ["Philosophy of Mortality in Non-Trolls: A Study", "Reputação · Troll", "sokrakiis-quests", true, "id1", 6],
                ["Prevent the Return (Daily)", "Reputação · Good", "knave1-s-quests", true, "id1", 27],
                ["Purification of Chaos", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Putting the Sword in Swordhaven (Daily)", "Reputação · Swordhaven", "jessor-s-quests", true, "id2", 12],
                ["Rainbows All the Way", "Fishin' Chips", "faith-s-quests", false, "id1", 24],
                ["Rarely Defeated!", "The Collector", "daily-quest-board-s-quests", true, "id1", 16],
                ["Razorclaw Daily Challenge", "Razorclaw Merge", "galanoth-s-quests", false, "id3", 8],
                ["Read the Design Notes!", "Reputação · Loremaster", "valencia-s-quests", false, "id1", 12],
                ["Reclaim the Research", "Reputação · Monster Hunter", "loremaster-emily-s-quests", false, "id4", 2],
                ["Reclaim The Spirits", "Reputação · Horc", "zot-s-quests", true, "id1", 7],
                ["Rubber Duck Rescue", "Conjunto Ducky", "cysero-s-quests", true, "id2", 10],
                ["Sanguine's Terrortory", "Reputação · Lycan", "faopaw-s-quests", true, "id0", 20],
                ["Scales and Tails", "Reputação · Arcangrove", "ewa-s-quests", false, "id0", 28],
                ["Scientific Accessories", "Super-Fan Swag Token C", "doppelganger-of-they-s-quests", true, "id1", 18],
                ["Sea No Evil", "Reputação · Evil", "gravelyn-s-quests", true, "id0", 5],
                ["Seal of Darkness", "Bright Knight", "daily-quest-board-s-quests", false, "id3", 11],
                ["Seal of Light", "Bright Knight", "daily-quest-board-s-quests", false, "id3", 10],
                ["Shadow Embargo", "Legion Castle", "daily-quest-board-s-quests", false, "id0", 11],
                ["Shadow Legion Vampire Scythe", "Ice Ten Elixir", "dage-the-evil-s-quests", false, "id3", 22],
                ["Skele-tongue", "Reputação · Good", "king-alteon-s-good-quests", true, "id0", 6],
                ["SkyShip Chase Scene", "Syringe Gun", "invidia-s-quests", true, "id1", 13],
                ["Slaughter of War Gauntlet (Daily)", "War Badge", "dage-the-evil-s-quests", false, "id3", 2],
                ["Slay Desoloth", "DragonSlayer Trophy", "galanoth-s-quests", false, "id3", 13],
                ["Slay the Avatar of Desolich", "DragonSlayer Trophy", "galanoth-s-quests", false, "id3", 12],
                ["Slithering Shadows", "Reputação · Evil", "gravelyn-s-quests", true, "id0", 16],
                ["Spirit of Justice", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Spooky Lint", "Cysero's SUPER Hammer", "cysero-s-quests", true, "id3", 18],
                ["Steadfast Will", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Strike of Order", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["Subdue the Supreme Shadowscythe", "Level 40+ Shop Token", "the-ogre-s-quests", false, "id0", 0],
                ["Taking back the Shards of Secrets", "Reputação · EtherStorm", "dr-rader-s-quests", true, "id1", 22],
                ["Tenacity Challenge", "Nulgath · gemas e cristais", "nulgath-challenge-pet-s-quests", false, "id2", 20],
                ["The Final Challenge", "Lord of Order", "mirror-drakath-s-quests", false, "id2", 13],
                ["The Molten Heart", "Volcanic Essence", "anina-s-quests", false, "id4", 14],
                ["The Scarab Sandwich", "Reputação · Sandsea", "bastet-s-quests", true, "id1", 0],
                ["Thelima Training", "Reputação · Yew Mountains", "geopetal-s-quests", false, "id5", 5],
                ["Three Water Chestnuts", "Reputação · Yokai", "mitsu-bishi-s-quest", true, "id0", 12],
                ["Time to Battle On! (Daily)", "Astral Vacuum Pink", "kairos-quests", false, "id2", 22],
                ["Toil the Gargoyle (Daily)", "Reputação · Swordhaven", "sir-vival-s-quests", true, "id2", 11],
                ["Unmended Scars", "Reputação · Skye", "lord-granville-s-quests", false, "id4", 28],
                ["Unshackled Azalith (Daily)", "Divina Voluntas", "aranx-s-quests", false, "id4", 31],
                ["Victims of Circumstance", "Reputação · Mythsong", "jon-jett-s-quests", false, "id0", 24],
                ["Victory Most Deadly", "1v1 Legion PvP Trophy", "dumoose-s-quests", false, "id1", 15],
                ["Victory Most Honorable", "1v1 PvP Trophy", "dumoose-s-quests", false, "id1", 15],
                ["We Didn't Start the Fire", "Reputação · Etherstorm", "mido-s-quests", false, "id1", 20],
                ["What's Mine is Yours", "Reputação · Dwarfhold", "daily-quest-board-s-quests", false, "id0", 3],
                ["Who Let the Togs Out?", "Golden Tog", "cysero-s-orb-s-quests", true, "id2", 0, "Who Let The Togs Out?"],
                ["Your Fifth Quest: Water Creature", "Realm Gem", "realm-gem-quests", false, "id2", 9],
                ["Your First Quest: Frogzards!", "Realm Gem", "realm-gem-quests", false, "id2", 9],
                ["Your Fourth Quest: Wolves!", "Realm Gem", "realm-gem-quests", false, "id2", 9],
                ["Your Second Quest: Slimes!", "Realm Gem", "realm-gem-quests", false, "id2", 9],
                ["Your Third Quest: Spiders!", "Realm Gem", "realm-gem-quests", false, "id2", 9],
                ["Yulgar's Daily Hero Challenge", "Ouro e experiência", "yulgar-s-quests", false, "id2", 17]
            ],
            [
                ["Drakath, Champion of Chaos", "Chaos Avenger", "hero-s-quests", false, "iw0", 2],
                ["Dage, Lord of the Undead Legion", "Legion Revenant", "calamitus-quests", false, "iw0", 4],
                ["Nulgath, the Archfiend", "Void Highlord", "nulgath-s-quests", false, "iw0", 6],
                ["Drago, Tyrant of Astravia", "King Drago Insignia", "re-s-quests", false, "iw0", 3],
                ["Darkon, the Conductor", "Darkon Insignia", "la-s-quests", false, "iw0", 7],
                ["Malgor, The First Speaker", "Malgor Insignia", "vohu-s-quests", false, "iw0", 9],
                ["Resuscitated Hope", "Gramiel the Graceful", "lae-s-quests", false, "iw0", 14],
                ["2.0 No!", "Reputação · Grimskull Trolling", "mort-s-quest", false, "iw0", 12],
                ["Champion of the Coliseum", "Platinum Victory Laurel", "keelia-s-quests", false, "iw0", 15],
                ["Champion of the Coliseum (Legend)", "Platinum Victory Laurel", "keelia-s-quests", true, "iw0", 16],
                ["Echoes of a Forgotten Fate (Weekly Quest)", "Condensed Grace", "mysterious-figure-s-quests", false, "iw0", 13],
                ["Novice of the Coliseum", "Silver Victory Laurel", "keelia-s-quests", false, "iw0", 15],
                ["Novice of the Coliseum (Legend)", "Silver Victory Laurel", "keelia-s-quests", true, "iw0", 16],
                ["Trial of the Vessel (Weekly Quest)", "Condensed Grace", "mysterious-figure-s-quests", false, "iw0", 13],
                ["Warrior of the Coliseum", "Gold Victory Laurel", "keelia-s-quests", false, "iw0", 15],
                ["Warrior of the Coliseum (Legend)", "Gold Victory Laurel", "keelia-s-quests", true, "iw0", 16],
                ["Weekly Power Gem Quest", "Power Gem", "valencia-s-quests", false, "iw0", 8]
            ],
            [
                ["Free Member Magic Keys", "2 Magic Treasure Chest Keys", "twilly-s-quests", true, "im0", 0],
                ["Galactic OmniBlade Series", "OmniKnight Blade 2.0 a 5.0", "bido-s-quests", false, "im0", 2, "Galactic Omniblade Series"],
                ["Yoshino's Heroic Quest", "5 Limited Event Coins (evento)", "yoshino-s-quests", false, "im0", -1]
            ]
        ];
        private static const PAGE_SIZE:int = 11;
        private static var flags:Object = {};

        // Called by World.initAchievements. No network, timers or saved character data.
        public static function onLogin(world:Object):void {
            flags = {};
            if (!world || !world.myAvatar || !world.myAvatar.objData) return;
            var data:Object = world.myAvatar.objData;
            for each (var field:String in ["id0","id1","id2","id3","id4","id5","iw0","im0"]) {
                if (data[field] != null) flags[field] = uint(data[field]);
            }
        }

        public static function menuEntries(entries:Array):Array {
            if (!entries || entries.length != 3) return entries;
            var found:Boolean = false;
            for each (var entry:Object in entries) {
                if (entry && entry.fct == "rootClass.world.toggleQuestLog") found = true;
            }
            // The game draws from bottom to top. Preserve the caller's array.
            return found ? [{txt:"Objetivos", fct:ACTION}].concat(entries) : entries;
        }

        public static function handleMenu(game:Object, event:MouseEvent):Boolean {
            if (!event.currentTarget || event.currentTarget.name != ACTION) return false;
            if (!game || !game.world || game.world.uiLock || !game.ui) return true;
            var host:DisplayObjectContainer = game.ui as DisplayObjectContainer;
            if (!host) return true;
            var previous:Sprite = host.getChildByName(ACTION) as Sprite;
            if (previous) host.removeChild(previous);
            else open(host, game.world);
            return true;
        }

        private static function label(parent:Sprite, text:String, x:int, y:int, w:int,
                                      color:uint, size:int = 12, bold:Boolean = false):void {
            var t:TextField = new TextField();
            t.mouseEnabled = t.selectable = false;
            t.x = x;
            t.y = y;
            t.width = w;
            t.height = 24;
            do {
                t.defaultTextFormat = new TextFormat("Arial", size, color, bold);
                t.text = text;
                size--;
            } while (t.textWidth > w - 4 && size >= 9);
            parent.addChild(t);
        }

        private static function fill(s:Sprite, w:int, h:int, color:uint):void {
            s.graphics.clear();
            s.graphics.beginFill(color);
            s.graphics.drawRoundRect(0, 0, w, h, 7);
            s.graphics.endFill();
        }

        private static function button(parent:Sprite, x:int, y:int, w:int, h:int,
                                       color:uint, action:Function):Sprite {
            var b:Sprite = new Sprite();
            b.x = x;
            b.y = y;
            b.buttonMode = true;
            b.mouseChildren = false;
            fill(b, w, h, color);
            b.addEventListener(MouseEvent.ROLL_OVER, function(e:MouseEvent):void {
                fill(b, w, h, 0x075477);
            });
            b.addEventListener(MouseEvent.ROLL_OUT, function(e:MouseEvent):void {
                fill(b, w, h, color);
            });
            b.addEventListener(MouseEvent.CLICK, action);
            parent.addChild(b);
            return b;
        }

        private static function questLine(view:Sprite, row:Array, state:int, y:int, odd:Boolean):void {
            var line:Sprite = button(view, 12, y, 592, 25, odd ? 0x232323 : 0x191919,
                function(e:MouseEvent):void {
                    // Reuse the Wiki panel and its nested tab selection.
                    var url:String = "https://aqwwiki.wikidot.com/" + row[2] +
                        "?mugetsuQuest=" + encodeURIComponent(row.length > 6 ? row[6] : row[0]);
                    navigateToURL(new URLRequest(url), "_blank");
                });
            label(line, row[0], 7, 3, 248, 0xFFFFFF, 12, true);
            label(line, row[1], 258, 4, 165, 0xC7CED5, 11);
            label(line, row[3] ? "Member" : "Free", 427, 4, 56, row[3] ? 0xFFD371 : 0xB4D8EE, 11);
            label(line, state < 0 ? "—" : state == 1 ? "Concluída" : "Pendente",
                486, 3, 104, state < 0 ? 0xC7CED5 : state == 1 ? 0x74E89D : 0xFFD371, 12, true);
        }

        private static function tab(view:Sprite, index:int, selected:int, title:String, draw:Function):void {
            var b:Sprite = button(view, 12 + index * 199, 42, 194, 28,
                index == selected ? 0x704412 : 0x242424,
                function(e:MouseEvent):void { draw(index); });
            label(b, title, 12, 3, 175, index == selected ? 0xFFE09A : 0xEEEEEE, 13, true);
        }

        private static function completed(row:Array):int {
            if (!flags.hasOwnProperty(row[4])) return -1;
            var bits:uint = uint(flags[row[4]]);
            // The event quest has no published index. With no other monthly
            // bits set it is pending. Otherwise consult the game's quest cache.
            if (row[5] < 0) {
                for each (var known:Array in groups[2]) {
                    if (known[5] >= 0) bits &= ~(1 << int(known[5]));
                }
                return bits == 0 ? 0 : -1;
            }
            return (bits >>> int(row[5])) & 1;
        }

        private static function heading(view:Sprite, x:int, width:int, text:String,
                                        column:int, active:int, direction:int, sort:Function):void {
            var chosen:Boolean = active == column;
            var h:Sprite = button(view, x, 74, width, 20, chosen ? 0x41321C : 0x171717,
                function(e:MouseEvent):void { sort(column); });
            label(h, text, 5, 2, width - 13, chosen ? 0xFFE09A : 0xDBB56D, 10, true);
            // Vector arrows keep their shape regardless of the available fonts.
            var arrow:Sprite = new Sprite();
            arrow.x = width - 8;
            arrow.y = 10;
            for each (var side:int in [-1, 1]) {
                if (chosen && side != -direction) continue;
                arrow.graphics.beginFill(chosen ? 0xFFE09A : 0xA58959);
                arrow.graphics.moveTo(-3, side);
                arrow.graphics.lineTo(3, side);
                arrow.graphics.lineTo(0, 5 * side);
                arrow.graphics.endFill();
            }
            h.addChild(arrow);
        }

        private static function open(host:DisplayObjectContainer, world:Object):void {
            var panel:Sprite = new Sprite();
            panel.name = ACTION;
            panel.x = 172;
            panel.y = 42;
            panel.graphics.lineStyle(1.5, 0xC28B33);
            panel.graphics.beginFill(0x101010, 0.98);
            panel.graphics.drawRoundRect(0, 0, 616, 436, 18);
            panel.graphics.endFill();
            label(panel, "Objetivos", 15, 7, 200, 0xFFDA85, 18, true);
            label(panel, "Clique em uma missão para abrir a Wiki.", 257, 12, 298, 0xDADADA);
            var close:Sprite = button(panel, 578, 8, 26, 25, 0x951B14,
                function(e:MouseEvent):void {
                    if (panel.parent) panel.parent.removeChild(panel);
                });
            label(close, "X", 6, 2, 18, 0xFFFFFF, 14, true);
            var view:Sprite = new Sprite();
            panel.addChild(view);
            var selected:int = 0;
            var page:int = 0;
            var available:Array;
            var column:int = -1;
            var direction:int = 1;
            function compare(a:Array, b:Array):int {
                var rank:int = 0;
                if (column == 1) rank = int(a[3]) - int(b[3]);
                if (column == 2) rank = completed(b) - completed(a);
                if (rank != 0) return rank * direction;
                var left:String = a[0].toLowerCase();
                var right:String = b[0].toLowerCase();
                var byName:int = left < right ? -1 : (left > right ? 1 : 0);
                return column == 0 ? byName * direction : byName;
            }
            function orderBy(nextColumn:int):void {
                direction = column == nextColumn ? -direction : 1;
                column = nextColumn;
                page = 0;
                available.sort(compare);
                draw(selected);
            }
            function turn(step:int):void {
                if (page + step < 0 || (page + step) * PAGE_SIZE >= available.length) return;
                page += step;
                draw(selected);
            }
            function draw(index:int):void {
                if (index != selected) page = 0;
                selected = index;
                while (view.numChildren) view.removeChildAt(0);
                tab(view, 0, index, "Diárias", selectGroup);
                tab(view, 1, index, "Semanais", selectGroup);
                tab(view, 2, index, "Mensais", selectGroup);
                heading(view, 14, 94, "MISSÃO", 0, column, direction, orderBy);
                label(view, "OBJETIVO", 270, 76, 140, 0xDBB56D, 10, true);
                heading(view, 434, 57, "ACESSO", 1, column, direction, orderBy);
                heading(view, 493, 110, "SITUAÇÃO", 2, column, direction, orderBy);
                var first:int = page * PAGE_SIZE;
                var total:int = available.length;
                for (var i:int = first; i < Math.min(first + PAGE_SIZE, total); i++) {
                    var row:Array = available[i];
                    var done:int = completed(row);
                    questLine(view, row, done, 96 + 27 * (i - first), i % 2 == 1);
                }
                if (page > 0) {
                    var prev:Sprite = button(view, 12, 399, 105, 26, 0x303030,
                        function(e:MouseEvent):void { turn(-1); });
                    label(prev, "<  Anterior", 17, 3, 85, 0xFFFFFF, 12, true);
                }
                if (first + PAGE_SIZE < total) {
                    var next:Sprite = button(view, 499, 399, 105, 26, 0x303030,
                        function(e:MouseEvent):void { turn(1); });
                    label(next, "Próxima  >", 17, 3, 85, 0xFFFFFF, 12, true);
                }
                label(view, total ? "Página " + (page + 1) + " de " + Math.ceil(total / PAGE_SIZE) +
                    "   •   " + total + " missões" : "Aguardando dados do personagem",
                    217, 403, 240, 0xFFDA85, 12, true);
            }
            function selectGroup(index:int):void {
                available = [];
                for each (var item:Array in groups[index]) {
                    if (item[4] != "im0" && !flags.hasOwnProperty(item[4])) continue;
                    var row:Array = item;
                    if (item[5] < 0 && completed(item) < 0 && world.questTree) {
                        for each (var quest:Object in world.questTree) {
                            if (quest && quest.sField == item[4] && (quest.sName == item[0] || quest.strName == item[0]) &&
                                quest.iIndex != null && quest.iIndex >= 0 && quest.iIndex < 32) {
                                row = item.concat();
                                row[5] = int(quest.iIndex);
                                break;
                            }
                        }
                    }
                    available.push(row);
                }
                if (column >= 0) available.sort(compare);
                draw(index);
            }
            panel.addEventListener(MouseEvent.MOUSE_WHEEL, function(e:MouseEvent):void {
                e.stopPropagation();
                turn(e.delta > 0 ? -1 : 1);
            });
            // Refresh the completion flags on re-open after a turn-in or a character switch.
            onLogin(world);
            selectGroup(0);
            host.addChild(panel);
        }
    }
}
