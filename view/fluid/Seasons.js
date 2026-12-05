// The 72 micro-seasons of the old Japanese calendar (七十二候, the 略本暦 names), about five days each, for the Fluid
// lock's no-music poster (docs/design/lock-deck/README.md). Pure data and one lookup; tested by
// tests/test_fluid_seasons.py.
// shortcut: start days are the usual fixed dates; the real boundaries follow the solar terms and drift a day in some
// years. Compute them from the sun's longitude if anyone notices.

.pragma library

// [month, day it starts, kanji, reading, solar term and its part, English]
var KOU = [
    [2, 4, "東風解凍", "はるかぜこおりをとく", "立春　初候", "East wind melts the ice"],
    [2, 9, "黄鶯睍睆", "うぐいすなく", "立春　次候", "Bush warblers start singing in the mountains"],
    [2, 14, "魚上氷", "うおこおりをいずる", "立春　末候", "Fish emerge from the ice"],
    [2, 19, "土脉潤起", "つちのしょううるおいおこる", "雨水　初候", "Rain moistens the soil"],
    [2, 24, "霞始靆", "かすみはじめてたなびく", "雨水　次候", "Mist starts to linger"],
    [3, 1, "草木萌動", "そうもくめばえいずる", "雨水　末候", "Grass sprouts, trees bud"],
    [3, 6, "蟄虫啓戸", "すごもりむしとをひらく", "啓蟄　初候", "Hibernating insects surface"],
    [3, 11, "桃始笑", "ももはじめてさく", "啓蟄　次候", "First peach blossoms"],
    [3, 16, "菜虫化蝶", "なむしちょうとなる", "啓蟄　末候", "Caterpillars become butterflies"],
    [3, 21, "雀始巣", "すずめはじめてすくう", "春分　初候", "Sparrows start to nest"],
    [3, 26, "桜始開", "さくらはじめてひらく", "春分　次候", "First cherry blossoms"],
    [3, 31, "雷乃発声", "かみなりすなわちこえをはっす", "春分　末候", "Distant thunder"],
    [4, 5, "玄鳥至", "つばめきたる", "清明　初候", "Swallows return"],
    [4, 10, "鴻雁北", "こうがんかえる", "清明　次候", "Wild geese fly north"],
    [4, 15, "虹始見", "にじはじめてあらわる", "清明　末候", "First rainbows"],
    [4, 20, "葭始生", "あしはじめてしょうず", "穀雨　初候", "First reeds sprout"],
    [4, 25, "霜止出苗", "しもやんでなえいずる", "穀雨　次候", "Last frost, rice seedlings grow"],
    [4, 30, "牡丹華", "ぼたんはなさく", "穀雨　末候", "Peonies bloom"],
    [5, 5, "蛙始鳴", "かわずはじめてなく", "立夏　初候", "Frogs start singing"],
    [5, 10, "蚯蚓出", "みみずいずる", "立夏　次候", "Worms surface"],
    [5, 15, "竹笋生", "たけのこしょうず", "立夏　末候", "Bamboo shoots sprout"],
    [5, 21, "蚕起食桑", "かいこおきてくわをはむ", "小満　初候", "Silkworms start feasting on mulberry leaves"],
    [5, 26, "紅花栄", "べにばなさかう", "小満　次候", "Safflowers bloom"],
    [5, 31, "麦秋至", "むぎのときいたる", "小満　末候", "Wheat ripens and is harvested"],
    [6, 6, "蟷螂生", "かまきりしょうず", "芒種　初候", "Praying mantises hatch"],
    [6, 11, "腐草為螢", "くされたるくさほたるとなる", "芒種　次候", "Rotten grass becomes fireflies"],
    [6, 16, "梅子黄", "うめのみきばむ", "芒種　末候", "Plums turn yellow"],
    [6, 21, "乃東枯", "なつかれくさかるる", "夏至　初候", "Self-heal withers"],
    [6, 27, "菖蒲華", "あやめはなさく", "夏至　次候", "Irises bloom"],
    [7, 2, "半夏生", "はんげしょうず", "夏至　末候", "Crow-dipper sprouts"],
    [7, 7, "温風至", "あつかぜいたる", "小暑　初候", "Warm winds blow"],
    [7, 12, "蓮始開", "はすはじめてひらく", "小暑　次候", "First lotus blossoms"],
    [7, 17, "鷹乃学習", "たかすなわちわざをならう", "小暑　末候", "Young hawks learn to fly"],
    [7, 23, "桐始結花", "きりはじめてはなをむすぶ", "大暑　初候", "Paulownia trees produce seeds"],
    [7, 28, "土潤溽暑", "つちうるおうてむしあつし", "大暑　次候", "Earth is damp, air is humid"],
    [8, 2, "大雨時行", "たいうときどきふる", "大暑　末候", "Great rains sometimes fall"],
    [8, 7, "涼風至", "すずかぜいたる", "立秋　初候", "Cool winds blow"],
    [8, 12, "寒蝉鳴", "ひぐらしなく", "立秋　次候", "Evening cicadas sing"],
    [8, 17, "蒙霧升降", "ふかききりまとう", "立秋　末候", "Thick fog descends"],
    [8, 23, "綿柎開", "わたのはなしべひらく", "処暑　初候", "Cotton flowers bloom"],
    [8, 28, "天地始粛", "てんちはじめてさむし", "処暑　次候", "Heat starts to die down"],
    [9, 2, "禾乃登", "こくものすなわちみのる", "処暑　末候", "Rice ripens"],
    [9, 7, "草露白", "くさのつゆしろし", "白露　初候", "Dew glistens white on grass"],
    [9, 12, "鶺鴒鳴", "せきれいなく", "白露　次候", "Wagtails sing"],
    [9, 17, "玄鳥去", "つばめさる", "白露　末候", "Swallows leave"],
    [9, 22, "雷乃収声", "かみなりすなわちこえをおさむ", "秋分　初候", "Thunder ceases"],
    [9, 28, "蟄虫坏戸", "むしかくれてとをふさぐ", "秋分　次候", "Insects hole up underground"],
    [10, 3, "水始涸", "みずはじめてかるる", "秋分　末候", "Farmers drain the fields"],
    [10, 8, "鴻雁来", "こうがんきたる", "寒露　初候", "Wild geese return"],
    [10, 13, "菊花開", "きくのはなひらく", "寒露　次候", "Chrysanthemums bloom"],
    [10, 18, "蟋蟀在戸", "きりぎりすとにあり", "寒露　末候", "Crickets chirp around the door"],
    [10, 23, "霜始降", "しもはじめてふる", "霜降　初候", "First frost"],
    [10, 28, "霎時施", "こさめときどきふる", "霜降　次候", "Light rains sometimes fall"],
    [11, 2, "楓蔦黄", "もみじつたきばむ", "霜降　末候", "Maple leaves and ivy turn yellow"],
    [11, 7, "山茶始開", "つばきはじめてひらく", "立冬　初候", "Camellias bloom"],
    [11, 12, "地始凍", "ちはじめてこおる", "立冬　次候", "The land starts to freeze"],
    [11, 17, "金盞香", "きんせんかさく", "立冬　末候", "Daffodils bloom"],
    [11, 22, "虹蔵不見", "にじかくれてみえず", "小雪　初候", "Rainbows hide away"],
    [11, 27, "朔風払葉", "きたかぜこのはをはらう", "小雪　次候", "The north wind blows the leaves from the trees"],
    [12, 2, "橘始黄", "たちばなはじめてきばむ", "小雪　末候", "The tachibana citrus begin to turn yellow"],
    [12, 7, "閉塞成冬", "そらさむくふゆとなる", "大雪　初候", "The sky stays cold and winter sets in"],
    [12, 12, "熊蟄穴", "くまあなにこもる", "大雪　次候", "Bears shut themselves in their dens"],
    [12, 16, "鱖魚群", "さけのうおむらがる", "大雪　末候", "Salmon gather and swim upstream"],
    [12, 21, "乃東生", "なつかれくさしょうず", "冬至　初候", "Self-heal sprouts"],
    [12, 26, "麋角解", "さわしかのつのおつる", "冬至　次候", "Deer shed their antlers"],
    [12, 31, "雪下出麦", "ゆきわたりてむぎのびる", "冬至　末候", "Wheat sprouts under the snow"],
    [1, 5, "芹乃栄", "せりすなわちさかう", "小寒　初候", "Parsley flourishes"],
    [1, 10, "水泉動", "しみずあたたかをふくむ", "小寒　次候", "Springs thaw"],
    [1, 15, "雉始雊", "きじはじめてなく", "小寒　末候", "Pheasants start to call"],
    [1, 20, "款冬華", "ふきのはなさく", "大寒　初候", "Butterburs bud"],
    [1, 25, "水沢腹堅", "さわみずこおりつめる", "大寒　次候", "Ice thickens on streams"],
    [1, 30, "鶏始乳", "にわとりはじめてとやにつく", "大寒　末候", "Hens start laying eggs"]
];

// The micro-season a month and day fall in: the last one started on or before it, wrapping round the new year.
// `until` is its last day, the day before the next one starts (in `year`, for 29 February; any year will do else).
function at(month, day, year) {
    var key = month * 100 + day, best = -1, latest = -1;
    for (var i = 0; i < KOU.length; i++) {
        var start = KOU[i][0] * 100 + KOU[i][1];
        if (start <= key && (best < 0 || start > KOU[best][0] * 100 + KOU[best][1])) best = i;
        if (latest < 0 || start > KOU[latest][0] * 100 + KOU[latest][1]) latest = i;
    }
    var n = best >= 0 ? best : latest, k = KOU[n], next = KOU[(n + 1) % KOU.length];
    var last = new Date(year || 2001, next[0] - 1, next[1] - 1);
    return { kanji: k[2], reading: k[3], term: k[4], meaning: k[5], month: k[0], day: k[1],
             until: { month: last.getMonth() + 1, day: last.getDate() } };
}
