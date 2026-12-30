-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/config/sh_kg_romaji.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ROMAJI VERS KATAKANA — LE NOM DU JOUEUR, ECRIT POUR ETRE LU
--
--  La voix de l'annonce est japonaise. Elle lit correctement un nom a condition
--  qu'on le lui ecrive en katakana : le japonais s'ecrit par syllabes, et
--  chaque syllabe romaji a un katakana unique. C'est mecanique et fiable,
--  contrairement a une transcription phonetique francaise — essayee, abandonnee.
--
--  PORTAGE FIDELE DE `katakana.ps1`, valide a l'oreille par Slayn. La table des
--  syllabes, l'ordre des regles et les cinq garde-fous en viennent tels quels.
--  Le seul ecart est technique : Lua n'a pas de regex, donc la « passe unique de
--  gauche a droite » que PowerShell obtenait par un `[regex]::Replace` avec
--  alternatives triees se fait ici a la main — ce qui la rend plus explicite.
--
--  POURQUOI CE CODE VIT DANS LE JEU. La fabrication du son se fait ailleurs,
--  sur le VPS. Mais le serveur doit savoir AVANT de la demander si le nom est
--  convertible : un pseudo purement numerique ne doit pas produire une annonce
--  amputee de son sujet (garde-fou 5). Cette decision se prend ici.
-- ============================================================================

--- Les syllabes, des plus longues aux plus courtes.
---
--- L'ORDRE EST LA REGLE, PAS UNE COMMODITE. En essayant « u » avant « ju », le
--- « ju » de « Junko » se casse en deux et rend du charabia. On parcourt donc
--- toujours du plus long au plus court, a chaque position.
local KANA = {
    kya = "キャ", kyu = "キュ", kyo = "キョ",
    gya = "ギャ", gyu = "ギュ", gyo = "ギョ",
    sha = "シャ", shu = "シュ", sho = "ショ", shi = "シ",
    ja  = "ジャ", ju  = "ジュ", jo  = "ジョ", ji  = "ジ",
    cha = "チャ", chu = "チュ", cho = "チョ", chi = "チ",
    nya = "ニャ", nyu = "ニュ", nyo = "ニョ",
    hya = "ヒャ", hyu = "ヒュ", hyo = "ヒョ",
    bya = "ビャ", byu = "ビュ", byo = "ビョ",
    pya = "ピャ", pyu = "ピュ", pyo = "ピョ",
    mya = "ミャ", myu = "ミュ", myo = "ミョ",
    rya = "リャ", ryu = "リュ", ryo = "リョ",
    tsu = "ツ",

    ka = "カ", ki = "キ", ku = "ク", ke = "ケ", ko = "コ",
    ga = "ガ", gi = "ギ", gu = "グ", ge = "ゲ", go = "ゴ",
    sa = "サ", su = "ス", se = "セ", so = "ソ",
    za = "ザ", zu = "ズ", ze = "ゼ", zo = "ゾ",
    ta = "タ", te = "テ", to = "ト",
    -- `do` EST UN MOT-CLE LUA : il ne peut pas etre une cle nue dans un
    -- constructeur de table. Ecrit ainsi, le fichier entier refuse de se
    -- charger — et un fichier de config qui ne charge pas est un systeme muet,
    -- pas une erreur visible.
    da = "ダ", di = "ディ", du = "ドゥ", de = "デ", ["do"] = "ド",
    na = "ナ", ni = "ニ", nu = "ヌ", ne = "ネ", no = "ノ",
    ha = "ハ", hi = "ヒ", fu = "フ", he = "ヘ", ho = "ホ",
    ba = "バ", bi = "ビ", bu = "ブ", be = "ベ", bo = "ボ",
    pa = "パ", pi = "ピ", pu = "プ", pe = "ペ", po = "ポ",
    ma = "マ", mi = "ミ", mu = "ム", me = "メ", mo = "モ",
    ya = "ヤ", yu = "ユ", yo = "ヨ",
    ra = "ラ", ri = "リ", ru = "ル", re = "レ", ro = "ロ",
    wa = "ワ", wo = "ヲ",
    va = "ヴァ", vi = "ヴィ", vu = "ヴ", ve = "ヴェ", vo = "ヴォ",
    fa = "ファ", fi = "フィ", fe = "フェ", fo = "フォ",

    a = "ア", i = "イ", u = "ウ", e = "エ", o = "オ",
    n = "ン",

    -- CONSONNES SANS VOYELLE, en dernier recours. Le japonais leur en ajoute
    -- une : « Ishkan » donne イシュカン, et non イカン comme le ferait une table
    -- qui ignorerait le « sh » orphelin.
    sh = "シュ", ch = "チ", ts = "ツ",
    k = "ク", s = "ス", t = "ト", g = "グ", z = "ズ", d = "ド",
    b = "ブ", p = "プ", m = "ム", h = "フ", f = "フ",
    r = "ル", l = "ル", y = "イ", w = "ウ", j = "ジ",
    v = "ヴ", c = "ク", q = "ク", x = "クス",
}

--- Les longueurs presentes dans la table, decroissantes.
local LONGUEURS = {}
do
    local vues = {}
    for cle in pairs(KANA) do vues[#cle] = true end
    for n in pairs(vues) do LONGUEURS[#LONGUEURS + 1] = n end
    table.sort(LONGUEURS, function(a, b) return a > b end)
end

--- Les consonnes qui, doublees, donnent le petit tsu : « Hattori » → ハットリ.
local DOUBLABLES = { k = true, s = true, t = true, p = true,
                     g = true, z = true, d = true, c = true }

-- ── LES ACCENTS ─────────────────────────────────────────────────────────────
--
--  GARDE-FOU 3. Sans ca, « Étienne » perd son E initial — le nettoyage
--  `[^a-z]` mange l'accent avec la lettre — et devient « tienne », lu ティエンヌ.
--
--  PowerShell normalisait en NFD et retirait les marques ; Lua n'a pas de
--  normalisation Unicode, donc on translittere. La table couvre le latin-1
--  etendu, c'est-a-dire tout ce qu'un nom francais, espagnol ou allemand peut
--  porter.
local ACCENTS = {
    ["à"]="a",["á"]="a",["â"]="a",["ã"]="a",["ä"]="a",["å"]="a",["ā"]="a",["ă"]="a",["ą"]="a",
    ["è"]="e",["é"]="e",["ê"]="e",["ë"]="e",["ē"]="e",["ĕ"]="e",["ė"]="e",["ę"]="e",["ě"]="e",
    ["ì"]="i",["í"]="i",["î"]="i",["ï"]="i",["ī"]="i",["į"]="i",["ı"]="i",
    ["ò"]="o",["ó"]="o",["ô"]="o",["õ"]="o",["ö"]="o",["ø"]="o",["ō"]="o",["ŏ"]="o",
    ["ù"]="u",["ú"]="u",["û"]="u",["ü"]="u",["ū"]="u",["ŭ"]="u",["ů"]="u",
    ["ç"]="c",["ć"]="c",["č"]="c",["ñ"]="n",["ń"]="n",["ň"]="n",
    ["ý"]="y",["ÿ"]="y",["š"]="s",["ś"]="s",["ž"]="z",["ź"]="z",["ż"]="z",
    ["ł"]="l",["ř"]="r",["ť"]="t",["ď"]="d",["ğ"]="g",
    ["æ"]="ae",["œ"]="oe",["ß"]="ss",["þ"]="th",["ð"]="d",

    -- LES MAJUSCULES SONT ECRITES, PAS DEDUITES.
    --
    --  Une premiere version derivait la minuscule par arithmetique sur les
    --  octets. Ca marche dans le supplement latin-1 (« É » → « é » : second
    --  octet + 0x20) et ca ECHOUE dans le latin etendu-A, ou les paires ne
    --  suivent pas toutes le meme decalage : « Ł » (C5 81) y perdait sa ligne,
    --  et « Łukasz » revenait « ukasz ».
    ["À"]="a",["Á"]="a",["Â"]="a",["Ã"]="a",["Ä"]="a",["Å"]="a",["Ā"]="a",["Ă"]="a",["Ą"]="a",
    ["È"]="e",["É"]="e",["Ê"]="e",["Ë"]="e",["Ē"]="e",["Ĕ"]="e",["Ė"]="e",["Ę"]="e",["Ě"]="e",
    ["Ì"]="i",["Í"]="i",["Î"]="i",["Ï"]="i",["Ī"]="i",["Į"]="i",["I"]="i",["Ò"]="o",["Ó"]="o",
    ["Ô"]="o",["Õ"]="o",["Ö"]="o",["Ø"]="o",["Ō"]="o",["Ŏ"]="o",["Ù"]="u",["Ú"]="u",["Û"]="u",
    ["Ü"]="u",["Ū"]="u",["Ŭ"]="u",["Ů"]="u",["Ç"]="c",["Ć"]="c",["Č"]="c",["Ñ"]="n",["Ń"]="n",
    ["Ň"]="n",["Ý"]="y",["Ÿ"]="y",["Š"]="s",["Ś"]="s",["Ž"]="z",["Ź"]="z",["Ż"]="z",["Ł"]="l",
    ["Ř"]="r",["Ť"]="t",["Ď"]="d",["Ğ"]="g",["Æ"]="ae",["Œ"]="oe",["Þ"]="th",["Ð"]="d",
}

--- Retire les accents d'une chaine UTF-8.
---
--- `string.lower` NE CONNAIT PAS L'UTF-8. Il ne touche qu'a l'ASCII : « É »
--- reste « É », ne trouve pas sa ligne dans la table des minuscules, et se fait
--- manger par le nettoyage `[^a-z]`. « Étienne » devenait « tienne » — le
--- defaut meme que ce garde-fou existe pour empecher.
---
--- La table porte donc LES DEUX CASSES, ecrites l'une et l'autre. C'est
--- verbeux et c'est sur : deriver la minuscule par arithmetique marche dans le
--- supplement latin-1 et echoue dans le latin etendu-A, ou les paires ne
--- suivent pas toutes le meme decalage.
local function SansAccents(s)
    -- Les caracteres accentues du latin-1 etendu font deux octets en UTF-8 : on
    -- parcourt en tenant compte de la longueur, sinon on coupe au milieu.
    local out, i, n = {}, 1, #s
    while i <= n do
        local c = s:byte(i)
        local taille = 1
        if     c >= 0xF0 then taille = 4
        elseif c >= 0xE0 then taille = 3
        elseif c >= 0xC0 then taille = 2 end

        local morceau = s:sub(i, i + taille - 1)

        -- LA TABLE PORTE LES DEUX CASSES, donc rien a calculer ici. Une
        -- premiere version derivait la minuscule par arithmetique sur les
        -- octets ; elle est devenue du code mort le jour ou les majuscules ont
        -- ete ecrites, et du code mort ment sur son intention.
        out[#out + 1] = ACCENTS[morceau] or morceau:lower()
        i = i + taille
    end
    return table.concat(out)
end

-- ── DEJA EN JAPONAIS ────────────────────────────────────────────────────────
--
--  GARDE-FOU 2. Un joueur nomme « ヒロウ » produisait une annonce SANS NOM, et
--  sans erreur : le nettoyage `[^a-z]` supprimait purement et simplement les
--  caracteres non latins. On le detecte et on rend le nom tel quel.
--
--  Les trois ecritures, en points de code :
--    hiragana   3040–309F     katakana   30A0–30FF
--    ideogrammes CJK          4E00–9FFF
local function EstDejaJaponais(s)
    local i, n = 1, #s
    while i <= n do
        local c = s:byte(i)
        if c < 0x80 then
            i = i + 1
        elseif c >= 0xE0 and c < 0xF0 then
            -- Trois octets : on reconstruit le point de code.
            local b2, b3 = s:byte(i + 1), s:byte(i + 2)
            if b2 and b3 then
                local cp = (c - 0xE0) * 4096 + (b2 - 0x80) * 64 + (b3 - 0x80)
                if (cp >= 0x3040 and cp <= 0x30FF)
                or (cp >= 0x4E00 and cp <= 0x9FFF) then return true end
            end
            i = i + 3
        elseif c >= 0xC0 then
            i = i + 2
        else
            i = i + 1
        end
    end
    return false
end

-- ── LA CONVERSION D'UN MOT ──────────────────────────────────────────────────

--- Un mot romaji en katakana.
---
--- REND UNE CHAINE VIDE PLUTOT QUE DE LEVER (garde-fou 1). L'appelant doit
--- pouvoir decider de ne pas annoncer ; jamais planter en pleine partie.
function ARK_RomajiKatakanaMot(mot)
    if not isstring(mot) or mot == "" then return "" end

    -- Garde-fou 2 : deja en japonais, on ne touche a rien.
    if EstDejaJaponais(mot) then return mot end

    -- Garde-fou 3 : les accents d'abord, le nettoyage ensuite.
    local t = SansAccents(mot):lower():gsub("[^a-z]", "")
    if t == "" then return "" end

    -- ── LA PASSE UNIQUE, DE GAUCHE A DROITE ─────────────────────────────────
    --
    --  ENCHAINER DES REMPLACEMENTS CASSE TOUT : « ju » → ジュ puis « u » → ウ
    --  redonne du charabia. On avance caractere par caractere, en essayant a
    --  chaque position la plus longue syllabe qui colle.
    local out, i, n = {}, 1, #t
    while i <= n do
        -- Consonne doublee → petit tsu, avant de chercher une syllabe.
        local c = t:sub(i, i)
        if DOUBLABLES[c] and t:sub(i + 1, i + 1) == c then
            out[#out + 1] = "ッ"
            i = i + 1
        end

        local trouve = false
        for _, taille in ipairs(LONGUEURS) do
            local bout = t:sub(i, i + taille - 1)
            if #bout == taille and KANA[bout] then
                out[#out + 1] = KANA[bout]
                i = i + taille
                trouve = true
                break
            end
        end

        -- Rien ne colle : on saute. Mieux vaut omettre un son que faire epeler
        -- une lettre latine a une voix japonaise.
        if not trouve then i = i + 1 end
    end

    return table.concat(out)
end

--- Un nom complet en katakana.
---
--- @return string les katakana, ou "" si le nom ne donne rien d'exploitable
function ARK_RomajiKatakana(nom)
    if not isstring(nom) or nom == "" then return "" end

    -- Les espaces, tirets et soulignes separent les mots.
    local bruts = {}
    for mot in nom:gmatch("[^%s%-_]+") do bruts[#bruts + 1] = mot end
    if #bruts == 0 then return "" end

    -- GARDE-FOU 4 : les initiales isolees (« H. ») sont ecartees — la voix les
    -- epellerait. Sauf si le nom n'est QUE ca, auquel cas on la garde faute de
    -- mieux : un nom approximatif vaut mieux qu'une annonce sans nom.
    local mots = {}
    for _, m in ipairs(bruts) do
        if not m:match("^%a%.?$") then mots[#mots + 1] = m end
    end
    if #mots == 0 then mots = bruts end

    local parts = {}
    for _, m in ipairs(mots) do
        local k = ARK_RomajiKatakanaMot(m)
        if k ~= "" then parts[#parts + 1] = k end
    end

    -- Le point milieu separe prenom et nom en japonais.
    return table.concat(parts, "・")
end

--- Le nom est-il annoncable ?
---
--- GARDE-FOU 5. Un pseudo purement numerique, ou fait de symboles, ne donne
--- aucun katakana : il ne doit PAS produire une annonce amputee de son sujet.
--- Mieux vaut se taire que sonner les carillons pour personne.
function ARK_NomAnnoncable(nom)
    local k = ARK_RomajiKatakana(nom)
    return k ~= "", k
end

