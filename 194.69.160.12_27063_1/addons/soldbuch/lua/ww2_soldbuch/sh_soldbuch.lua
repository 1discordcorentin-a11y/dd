-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/sh_soldbuch.lua
--[[ ============================================================================
    WW2 SOLDBUCH — sh_soldbuch.lua  (PARTAGÉ client + serveur)
    ----------------------------------------------------------------------------
    Tout ce qui doit exister des DEUX côtés vit ici :
      - Définition unique des médailles (us / axis)  -> plus de double système
      - Détection du camp / médecin / feldgendarme   -> via le champ `side`
        des jobs DarkRP (fiable) + secours par mots-clés
      - Petits helpers de texte partagés

    Pourquoi un fichier partagé ? L'ancien addon avait DEUX listes de médailles
    incompatibles (chaînes côté livret, tables côté sv_medals). Ici il n'y en a
    qu'UNE seule, lue par le serveur ET le client. Aucune divergence possible.
============================================================================ ]]

WW2_SB = WW2_SB or {}

-- Version de données : sert aux migrations propres des anciennes sauvegardes.
WW2_SB.DATA_VERSION = 2

-- [C46] Marqueur de BUILD, partagé client+serveur. À incrémenter à chaque livraison.
-- Pourquoi : on a perdu du temps le 24/07 à diagnostiquer un bug sans savoir quelle version
-- tournait réellement en prod (elle avait plusieurs jours de retard sur le livrable).
-- Vérifier côté serveur : `lua_run print(WW2_SB.BUILD)` · côté client : `ww2_soldbuch_diag`.
WW2_SB.BUILD = "2026-08-30-C66"
WW2_SB.MAX_PERSOS   = 6
WW2_SB.DEFAULT_DATE = "06.06.1944"

----------------------------------------------------------------------
-- 1) DÉTECTION DU CAMP / RÔLE
----------------------------------------------------------------------
-- On s'appuie d'abord sur le champ `side` que TES jobs définissent déjà
-- ("US" / "ALL"). C'est la source de vérité la plus fiable.
-- Les anciennes heuristiques par mots-clés ne servent plus que de secours.

local function JobTable(ply)
    if not IsValid(ply) then return nil end
    if not RPExtraTeams then return nil end
    return RPExtraTeams[ply:Team()]
end

function WW2_SB.JobName(ply)
    if IsValid(ply) and ply.getDarkRPVar then
        return ply:getDarkRPVar("job") or "Soldat"
    end
    return "Soldat"
end

function WW2_SB.Category(ply)
    local t = JobTable(ply)
    if t then return t.category or "Aucune catégorie" end
    return "Aucune catégorie"
end

-- Renvoie "us" ou "axis" pour un joueur, en privilégiant job.side.
function WW2_SB.Side(ply)
    local t = JobTable(ply)
    if t and t.side then
        local s = string.upper(tostring(t.side))
        if s == "US" then return "us" end
        if s == "ALL" or s == "AXIS" or s == "GER" then return "axis" end
    end
    -- Secours : ancien comportement par mots-clés.
    local txt = string.lower((WW2_SB.Category(ply) or "") .. " " .. (WW2_SB.JobName(ply) or ""))
    local usKeys = {"506th","505th","pir","airborne","armored","military police",
                    "us army","united states","2nd armored","41st","67th"}
    for _, k in ipairs(usKeys) do
        if string.find(txt, k, 1, true) then return "us" end
    end
    return "axis"
end

-- Camp pour le SKIN du livret (couverture US/ALL). Priorité au camp du PERSO actif networké
-- (`sb_side`, fiable même en sandbox sans job) ; repli sur le camp du job.
function WW2_SB.SkinSide(ply)
    if IsValid(ply) then
        local s = ply:GetNW2String("sb_side", "")
        if s == "us" or s == "axis" then return s end
    end
    return WW2_SB.Side(ply)
end

-- Nom du livret selon le camp : le Soldbuch est allemand ; le GI portait son Individual Pay Record
-- (WD Form 28), d'ou « Pay Record » cote US. Camp = celui du PROPRIETAIRE du livret (comme la couverture).
-- Refonte 30/11 : « Papiers militaires » partout où le joueur lit quelque chose (arme, messages, menus).
-- « Soldbuch » / « Pay Record » ne restent qu'imprimés sur le papier, comme sur les vrais livrets.
function WW2_SB.NomLivret(ply)
    return "Papiers militaires"
end

-- Police militaire du camp de `ply` : Military Police (US) ou Feldgendarmerie (Axe).
function WW2_SB.NomPolice(ply)
    return (IsValid(ply) and WW2_SB.Side(ply) == "us") and "Military Police" or "Feldgendarmerie"
end

-- [SIG] Encodage COMPACT des traits de signature (anti-overflow réseau). Un point = 2 octets (x,y quantifiés
-- 0..255 depuis 0..1000). Sortie = base64 (sûr pour JSON + réseau). ~15× plus léger qu'une table de nombres.
function WW2_SB.EncodeSig(strokes)
    if not istable(strokes) then return "" end
    local buf = {}
    for _, st in ipairs(strokes) do
        local np = math.min(math.floor(#st / 2), 65535)
        if np >= 2 then
            buf[#buf + 1] = string.char(math.floor(np / 256), np % 256)   -- longueur du trait sur 2 OCTETS (uint16)
            for i = 1, np * 2 do
                buf[#buf + 1] = string.char(math.Clamp(math.Round((tonumber(st[i]) or 0) * 255 / 1000), 0, 255))
            end
        end
    end
    if #buf == 0 then return "" end
    return util.Base64Encode(table.concat(buf), true)
end

-- [SIG] Décode -> table de traits (nombres 0..1000), pour le rendu.
function WW2_SB.DecodeSig(str)
    if not isstring(str) or str == "" then return {} end
    local bin = util.Base64Decode(str) or ""
    local strokes, pos, n = {}, 1, #bin
    while pos + 1 <= n do
        local hi, lo = string.byte(bin, pos), string.byte(bin, pos + 1); pos = pos + 2
        if not (hi and lo) then break end
        local np = hi * 256 + lo   -- longueur sur 2 octets
        local st = {}
        for _ = 1, np do
            local bx, by = string.byte(bin, pos), string.byte(bin, pos + 1); pos = pos + 2
            if not (bx and by) then break end
            st[#st + 1] = bx * 1000 / 255
            st[#st + 1] = by * 1000 / 255
        end
        if #st >= 4 then strokes[#strokes + 1] = st end
    end
    return strokes
end

-- Détermine le camp à partir d'un libellé brut (utilisé pour les vieux fichiers).
function WW2_SB.SideFromText(txt)
    txt = string.lower(txt or "")
    local usKeys = {"506th","505th","pir","airborne","armored","military police",
                    "us army","united states","2nd armored","41st","67th"}
    for _, k in ipairs(usKeys) do
        if string.find(txt, k, 1, true) then return "us" end
    end
    return "axis"
end

----------------------------------------------------------------------
-- 1bis) MODÈLE DE RÔLES — grades / staff (refonte P0-B, 2026-07-02)
-- Remplace les heuristiques par mots-clés (cassées pour les grades Waffen-SS)
-- par des listes EXPLICITES issues de jobs.lua (cf jobs-mapping §3).
----------------------------------------------------------------------

-- Normalisation : minuscules + suppression des diacritiques. INDISPENSABLE : les jobs
-- écrivent "Unterscharfuhrer" (sans ü) ET "Rottenführer" (avec ü).
local SB_DIACRITICS = {
    ["à"]="a",["â"]="a",["ä"]="a",["á"]="a",["ã"]="a",
    ["é"]="e",["è"]="e",["ê"]="e",["ë"]="e",
    ["î"]="i",["ï"]="i",["í"]="i",
    ["ô"]="o",["ö"]="o",["ó"]="o",["õ"]="o",
    ["ù"]="u",["û"]="u",["ü"]="u",["ú"]="u",
    ["ç"]="c",["ñ"]="n",
}
function WW2_SB.Norm(s)
    s = string.lower(tostring(s or ""))
    s = string.gsub(s, "[%z\1-\127\194-\244][\128-\191]*", function(ch)
        return SB_DIACRITICS[ch] or ch
    end)
    return s
end

WW2_SB.ROLES = WW2_SB.ROLES or {}
-- Grades par tier, tels qu'ils apparaissent dans le nom du job (normalisés au
-- chargement). Les libellés de la refonte 2026 viennent EN TÊTE de chaque liste ;
-- les anciens (Private, Sergeant, Unterscharführer…) sont conservés pour que les
-- actes déjà signés au livret, qui ont figé le nom du grade de l'époque, restent
-- lisibles et comparables.
--
-- ⚠️ Ces listes ne servent plus que de FILET : `WW2_SB.TierOf` lit d'abord le
-- champ `rankTier` du job (jobs.lua), qui ne bouge pas quand un grade est renommé.
WW2_SB.ROLES.officer_grades = {
    "commissioned officer","general officer",                                                  -- US 2026
    "offizier","general",                                                                      -- ALL 2026
    "second lieutenant","first lieutenant","lieutenant-colonel","captain","major","colonel",   -- US ancien
    "oberst-leutnant","oberleutnant","hauptmann","leutnant","oberst",                          -- Heer ancien
    "obersturmbannfuhrer","untersturmfuhrer","obersturmfuhrer","hauptsturmfuhrer",
    "sturmbannfuhrer","standartenfuhrer",                                                      -- Waffen-SS ancien
}
WW2_SB.ROLES.so_grades = {
    "junior nco","senior nco",                                                                      -- US 2026
    "unteroffizier ohne portepee","unteroffizier mit portepee",                                     -- ALL 2026
    "staff sergeant","technical sergeant","first sergeant","master sergeant","corporal","sergeant", -- US ancien
    "unterfeldwebel","oberfeldwebel","stabsfeldwebel","feldwebel","unteroffizier","unteroffizer",   -- Heer ancien
    "unterscharfuhrer","oberscharfuhrer","hauptscharfuhrer","sturmscharfuhrer","scharfuhrer",       -- Waffen-SS ancien
}
WW2_SB.ROLES.rank_grades = {
    "recruit","enlisted man",                                                       -- US 2026
    "anwarter","mannschaft","mannshaft",                                            -- ALL 2026 (mannshaft = graphie de jobs.lua)
    "private first class","private",                                                -- US ancien
    "fallschirmjager","obergefreiter","stabsgefreiter","gefreiter",                 -- Heer ancien
    "obergrenadier","grenadier","panzermann","obermann","sturmmann","rottenfuhrer", -- Waffen-SS ancien
}
WW2_SB.ROLES.staff_min_rank      = "Moderateur Junior"  -- [C14] OBSOLÈTE : IsStaff lit désormais le JOB (isStaff), plus l'usergroup. Gardé pour info.
WW2_SB.ROLES.medic_all_qualified = true                 -- les 3 jobs médicaux qualifient (réponse user)

-- Index {grade -> tier} trié par longueur décroissante (matche le plus spécifique
-- d'abord : "private first class" avant "private", "oberst-leutnant" avant "oberst").
local SB_GRADES = {}
do
    local function feed(list, tier)
        for _, g in ipairs(list) do SB_GRADES[#SB_GRADES + 1] = { g = WW2_SB.Norm(g), tier = tier } end
    end
    feed(WW2_SB.ROLES.officer_grades, "officer")
    feed(WW2_SB.ROLES.so_grades, "so")
    feed(WW2_SB.ROLES.rank_grades, "rank")
    table.sort(SB_GRADES, function(a, b) return #a.g > #b.g end)
end

-- Classe un NOM de grade brut -> tier (exposé pour test unitaire hors-serveur) :
--   lua_run print(WW2_SB.TierOfName("Untersturmfuhrer"))  --> "officer"
function WW2_SB.TierOfName(name)
    local jn = WW2_SB.Norm(name)
    for _, e in ipairs(SB_GRADES) do
        if string.find(jn, e.g, 1, true) then return e.tier end
    end
    return "rank"
end

-- Normalisation du champ `rankTier` de jobs.lua vers les tiers du livret.
local SB_RANKTIER = {
    ["enlisted"] = "rank", ["enlisted man"] = "rank", ["rank"] = "rank",
    ["homme du rang"] = "rank", ["hommes du rang"] = "rank", ["troupe"] = "rank",

    ["nco"] = "so", ["so"] = "so",
    ["sous-officier"] = "so", ["sous-officiers"] = "so",
    ["sous officier"] = "so", ["sous officiers"] = "so",

    ["officer"] = "officer", ["officier"] = "officer", ["officiers"] = "officer",
}

-- Tier du grade porté par le JOB du joueur : "officer" > "so" > "rank". Défaut sûr = "rank".
--
-- La refonte des grades a rendu la reconnaissance par le NOM insuffisante :
-- « ✪ Junior NCO », « ✪ Commissioned Officer » et « ✠ Offizier » ne contenaient
-- aucun des mots-clés historiques — tous les sous-officiers et officiers des deux
-- camps retombaient donc en « rank », et perdaient d'un coup l'avertissement, le
-- rapport d'incident, la remise de médaille et la formation. On lit désormais
-- d'abord `rankTier`, que chaque job de grade porte dans jobs.lua ; renommer un
-- grade ne casse plus rien.
function WW2_SB.TierOf(ply)
    local t = JobTable(ply)

    if istable(t) and t.rankTier ~= nil then
        local tier = SB_RANKTIER[string.Trim(WW2_SB.Norm(t.rankTier))]
        if tier then return tier end
    end

    return WW2_SB.TierOfName((istable(t) and t.name) or WW2_SB.JobName(ply))
end

-- Sous-officier ET au-dessus (= "SO" du cahier des charges).
function WW2_SB.IsSO(ply) local t = WW2_SB.TierOf(ply) return t == "so" or t == "officer" end

--[[ Ordre FIN des grades par camp (bas -> haut) : formations « qui forme quoi »,
     avertissements, rétrogradations, chef de régiment, carrière.

     REFONTE 2026-08 — chaque camp est passé de 14-21 grades à SIX crans, les
     mêmes pour tous ses régiments :

        US   : Recruit · Enlisted Man · Junior NCO · Senior NCO ·
               Commissioned Officer · General Officer
        AXE  : Anwärter · Mannschaft · Unteroffizier ohne Portepee ·
               Unteroffizier mit Portepee · Offizier · General

     L'échelle listait encore Private / Sergeant / Unterscharführer… : plus aucun
     job ne correspondait, `GradeRankIndex` renvoyait 0 pour presque tout le monde
     et TOUTE la hiérarchie du livret cessait de discriminer (personne n'était chef
     de régiment, personne ne pouvait avertir ni rétrograder, la carrière
     n'enregistrait plus une seule promotion). C'est l'avertissement laissé plus
     bas dans ce fichier, sur `CanVoidAct` : il est arrivé.

     `GRADE_ORDER[side][i]` porte le libellé CANONIQUE du cran i — c'est lui qui
     s'affiche (rétrogradation, page carrière). Les anciens grades restent
     reconnus via GRADE_ALIASES : les actes signés avant la refonte ont figé le
     nom du grade de l'époque, et les fiches de formation les citent encore
     (`formableBy = "sergeant"`…). ]]
WW2_SB.GRADE_ORDER = {
    us = {
        "Recruit",                    -- 1
        "Enlisted Man",               -- 2
        "Junior NCO",                 -- 3
        "Senior NCO",                 -- 4
        "Commissioned Officer",       -- 5
        "General Officer",            -- 6
    },
    axis = {
        "Anwärter",                          -- 1
        "Mannschaft",                        -- 2
        "Unteroffizier ohne Portepee",       -- 3
        "Unteroffizier mit Portepee",        -- 4
        "Offizier",                          -- 5
        "General",                           -- 6
    },
}

-- Motifs SUPPLÉMENTAIRES reconnus pour chaque cran : anciens grades d'avant la
-- refonte, et graphies alternatives. Le tri par longueur décroissante (GRANK)
-- règle les sous-chaînes : « lieutenant-colonel » avant « colonel »,
-- « unteroffizier ohne portepee » avant « offizier », « stabsgefreiter » avant
-- « gefreiter », « major general » avant « major ».
WW2_SB.GRADE_ALIASES = {
    us = {
        [1] = { "private" },
        [2] = { "private first class", "pfc" },
        [3] = { "corporal", "sergeant", "staff sergeant" },
        [4] = { "technical sergeant", "first sergeant", "master sergeant",
                "warrant officer", "chief warrant officer" },
        [5] = { "second lieutenant", "first lieutenant", "lieutenant-colonel",
                "lieutenant", "captain", "major", "colonel" },
        [6] = { "general of the army", "lieutenant general", "brigadier general",
                "major general", "general" },
    },
    axis = {
        [1] = { "recrue", "grenadier", "panzermann", "fallschirmjager" },
        [2] = { "mannshaft", "obergrenadier", "obermann", "sturmmann", "gefreiter" }, -- mannshaft = graphie de jobs.lua
        [3] = { "unterscharfuhrer", "rottenfuhrer", "obergefreiter", "stabsgefreiter",
                "unteroffizier", "unteroffizer", "scharfuhrer", "unterfeldwebel" },
        [4] = { "oberscharfuhrer", "hauptscharfuhrer", "sturmscharfuhrer",
                "feldwebel", "oberfeldwebel", "stabsfeldwebel" },
        [5] = { "untersturmfuhrer", "obersturmfuhrer", "hauptsturmfuhrer",
                "sturmbannfuhrer", "obersturmbannfuhrer",
                "leutnant", "oberleutnant", "hauptmann", "major", "oberst-leutnant", "oberst" },
        [6] = { "standartenfuhrer", "oberfuhrer" },
    },
}
-- [C6/rétro] Famille d'un grade. Il n'y a plus qu'UNE échelle par camp depuis la
-- refonte (le 8. Fallschirmjäger, seule famille « heer » distincte, a été
-- supprimé) : tous les grades d'un camp se comparent entre eux. La fonction est
-- conservée — InferiorGrades s'en sert encore — et renvoie simplement le camp.
function WW2_SB.GradeFamily(side, _token)
    return side
end
-- Index {camp -> liste {n=norm, i=position}} triée par longueur décroissante (matche le plus spécifique
-- d'abord : "lieutenant-colonel" avant "colonel", "unteroffizier ohne portepee" avant "offizier").
local GRANK = {}
for side, list in pairs(WW2_SB.GRADE_ORDER) do
    local arr = {}
    for i, g in ipairs(list) do arr[#arr + 1] = { n = WW2_SB.Norm(g), i = i } end
    for i, tokens in pairs((WW2_SB.GRADE_ALIASES or {})[side] or {}) do
        for _, tok in ipairs(tokens) do arr[#arr + 1] = { n = WW2_SB.Norm(tok), i = i } end
    end
    table.sort(arr, function(a, b) return #a.n > #b.n end)
    GRANK[side] = arr
end
-- Position (1..N, haut = grand grade) d'un nom de grade dans l'ordre de son camp ; 0 si inconnu.
function WW2_SB.GradeRankOfName(side, name)
    local arr = GRANK[side]; if not arr then return 0 end
    local jn = WW2_SB.Norm(name or "")
    for _, e in ipairs(arr) do if string.find(jn, e.n, 1, true) then return e.i end end
    return 0
end
-- Position du grade porté par le JOB du joueur, dans l'ordre de SON camp.
function WW2_SB.GradeRankIndex(ply)
    local t = JobTable(ply)
    return WW2_SB.GradeRankOfName(WW2_SB.Side(ply), (istable(t) and t.name) or WW2_SB.JobName(ply))
end

-- [audit #6] NIVEAU d'équivalence. Il servait à ne pas faire dominer un grade
-- Heer par un grade SS de même échelon, quand l'échelle `axis` mélangeait deux
-- familles sur seize crans. Depuis la refonte il n'y a plus qu'une échelle de
-- six crans par camp, où chaque cran EST un niveau : niveau = position, et les
-- grades d'un même cran (les alias) sont déjà égaux entre eux. Le concept reste
-- exposé pour ne pas casser les appelants (« ordre de mission », scope SUPERIOR).
function WW2_SB.GradeLevelOfName(side, name)
    return WW2_SB.GradeRankOfName(side, name)
end
function WW2_SB.GradeLevelIndex(ply)
    local t = JobTable(ply)
    return WW2_SB.GradeLevelOfName(WW2_SB.Side(ply), (istable(t) and t.name) or WW2_SB.JobName(ply))
end

-- Majuscule à chaque mot, pour les libellés stockés en minuscules.
-- Depuis la refonte, GRADE_ORDER porte les libellés déjà capitalisés tels qu'ils
-- s'écrivent dans jobs.lua : les repasser à la moulinette rendrait « Junior NCO »
-- en « Junior Nco » et « Unteroffizier ohne Portepee » en « Unteroffizier Ohne
-- Portepee ». Une chaîne qui contient déjà une majuscule est donc rendue telle quelle.
function WW2_SB.TitleCase(s)
    s = tostring(s or "")
    if string.find(s, "%u") then return s end
    return (string.gsub(" " .. string.lower(s), "%W%l", string.upper)):sub(2)
end
-- Grades STRICTEMENT inférieurs au grade actuel de `ply`, du plus proche au plus bas, cap `maxBelow`
-- (code pénal Heer : rétrogradation max -2 grades ; jamais sous le grade minimum). Libellés bruts (minuscule).
function WW2_SB.InferiorGrades(ply, maxBelow)
    local side  = WW2_SB.Side(ply)
    local order = WW2_SB.GRADE_ORDER[side]
    if not order then return {} end
    local idx = WW2_SB.GradeRankIndex(ply)
    if idx <= 1 then return {} end                      -- inconnu (0) ou grade minimum (1) -> pas de rétro
    -- [Échelle unifiée] On descend l'échelle mais on ne retient que les grades de la MÊME famille
    -- (SS vs Heer) que le joueur, sinon on proposerait un grade SS pour rétrograder un Heer, etc.
    local myFam = WW2_SB.GradeFamily(side, order[idx])
    local out, want = {}, (maxBelow or 2)
    for i = idx - 1, 1, -1 do
        if WW2_SB.GradeFamily(side, order[i]) == myFam then
            out[#out + 1] = order[i]
            if #out >= want then break end
        end
    end
    return out
end

-- Libellé "Corps" (page 4).
function WW2_SB.RankTier(ply)
    local t = WW2_SB.TierOf(ply)
    if t == "officer" then return "Officier" end
    if t == "so"      then return "Sous-officier" end
    return "Militaire du rang"   -- [C1] terme aligné sur le catalogue (sh:751) et le vocabulaire user
end

-- Régiment = catégorie du job normalisée (scope "même régiment").
function WW2_SB.RegimentOf(ply) return WW2_SB.Norm(WW2_SB.Category(ply)) end
function WW2_SB.SameRegiment(a, b)
    if not (IsValid(a) and IsValid(b)) then return false end
    local ra = WW2_SB.RegimentOf(a)
    return ra ~= "" and ra == WW2_SB.RegimentOf(b)
end

-- Formateur. [C66 · 2026-08-30] La refonte des jobs a créé DEUX JOBS « Formateur » dédiés
-- (✪ us_formateur / ✠ all_formateur, accès par whitelist GAS via l'addon lbdh_formateur) : être
-- DANS ce job vaut délégation de formation complète pour son camp — c'est sa seule raison d'être.
-- Sans cette reconnaissance, le rôle `formateur` du moteur de grants restait mort (WW2_SB.Delegated
-- n'a jamais été posée par personne) et un joueur whitelisté Formateur n'avait AUCUN droit de plus
-- qu'un soldat. Détection par `command` (stable), filet par le nom. La table de délégation
-- serveur reste consultée en premier si un addon la fournit un jour.
function WW2_SB.IsFormateur(ply)
    if WW2_SB.Delegated and WW2_SB.Delegated(ply, "formateur") then return true end
    local t = JobTable(ply)
    if istable(t) then
        local cmd = string.lower(tostring(t.command or ""))
        if cmd == "us_formateur" or cmd == "all_formateur" then return true end
        if string.find(WW2_SB.Norm(t.name), "formateur", 1, true) then return true end
    end
    return false
end

-- Médecin ? On lit le specialityGroup du job (us_medical / all_medical),
-- défini directement dans tes jobs.lua, puis on retombe sur des mots-clés.
function WW2_SB.IsMedic(ply)
    local t = JobTable(ply)
    if t then
        local sg = string.lower(tostring(t.specialityGroup or ""))
        if string.find(sg, "medical", 1, true) then return true end
        local cmd = string.lower(tostring(t.command or ""))
        if string.find(cmd, "medic", 1, true) then return true end
    end
    local n = string.lower(WW2_SB.JobName(ply) or "")
    return string.find(n, "medic", 1, true) ~= nil
        or string.find(n, "brancardier", 1, true) ~= nil
        or string.find(n, "sanit", 1, true) ~= nil
        or string.find(n, "médecin", 1, true) ~= nil
end

-- Médecin habilité ("médecin SO"). Réponse user : les 3 jobs médicaux (Sanitäter,
-- Krankenträger/Brancardier, Krankenschwester/Infirmier, Doktor/Docteur) ont TOUS les
-- droits médicaux -> tout médecin qualifie. Bascule sur un seuil SO si medic_all_qualified=false.
function WW2_SB.IsMedicSO(ply)
    if not WW2_SB.IsMedic(ply) then return false end
    if WW2_SB.ROLES.medic_all_qualified then return true end
    return WW2_SB.IsSO(ply)
end

-- Police militaire ? Feldgendarmerie (ALL) OU Military Police (US) — symétrie confirmée.
-- Détection par CATÉGORIE du job (source fiable), plus robuste que nom/commande.
function WW2_SB.IsFeld(ply)
    local t = JobTable(ply)
    if not t then return false end
    local cat = WW2_SB.Norm(t.category)
    return string.find(cat, "feldgendarmerie", 1, true) ~= nil
        or string.find(cat, "military police", 1, true) ~= nil
end
WW2_SB.IsFeldgendarme = WW2_SB.IsFeld  -- alias rétro-compatible (ancien nom)

-- Feld habilité ("Feld SO") = police militaire ET grade ≥ sous-officier.
function WW2_SB.IsFeldSO(ply) return WW2_SB.IsFeld(ply) and WW2_SB.IsSO(ply) end

-- Officier ? Liste EXPLICITE de grades (fin des mots-clés qui rataient TOUS les grades
-- Waffen-SS : Untersturmführer, Hauptsturmführer, Standartenführer…).
-- NE dépend PLUS de ply:IsAdmin() : un admin n'est pas un officier RP (faille corrigée).
function WW2_SB.IsOfficer(ply)
    if not IsValid(ply) then return false end
    return WW2_SB.TierOf(ply) == "officer"
end

-- [C14] Staff Soldbuch = joueur DANS LE JOB « staff en service » (job DarkRP porteur de
-- `isStaff = true`), et NON plus l'usergroup SAM ni le flag admin permanent. Un superadmin /
-- modérateur en job RP normal n'a AUCUN pouvoir staff : il doit basculer sur le job Staff
-- (command « staff ») pour modérer. Anti-abus : on sépare le POUVOIR de modération (job en
-- service) du STATUT technique (usergroup). Le superadmin natif garde ses échappatoires
-- TECHNIQUES via les checks `IsSuperAdmin()` directs du serveur (suppression de perso, retrait
-- de médaille…), jamais via IsStaff. Design figé 2026-07-15 (job réf : TEAM_STAFF, jobs.lua).
-- ⚠️ Dégradation gracieuse : sans DarkRP (sandbox nue), RPExtraTeams est absent → personne n'est
--    staff (les pouvoirs staff supposent de toute façon les jobs/grades du serveur RP).
function WW2_SB.IsStaff(ply)
    if not IsValid(ply) then return false end
    local t = JobTable(ply)
    if not t then return false end
    if t.isStaff then return true end
    -- Fallbacks si le job du serveur ne porte pas (encore) le flag isStaff (cf jobs-mapping) :
    if string.lower(tostring(t.command or ""))  == "staff" then return true end
    if string.lower(tostring(t.category or "")) == "staff" then return true end
    return false
end

-- [C6] Grade SOMMET ABSOLU d'un régiment = le grade le plus élevé DÉFINI dans ses jobs (le poste de
-- chef existe qu'il soit connecté ou non), et NON « le plus haut gradé actuellement en ligne » (bug :
-- un simple sous-officier devenait chef quand il était seul connecté → il pouvait condamner à mort).
-- Calculé une fois depuis RPExtraTeams (jobs statiques), mémoïsé. Camp inféré du champ job.side.
local function SB_JobSide(job)
    local s = string.upper(tostring(job and job.side or ""))
    if s == "US" then return "us" end
    if s == "ALL" or s == "AXIS" or s == "GER" then return "axis" end
    return nil
end
local SB_regTop = nil
local function SB_BuildRegTop()
    SB_regTop = {}
    if not RPExtraTeams then return end
    for _, job in pairs(RPExtraTeams) do
        if istable(job) then
            local reg  = WW2_SB.Norm(job.category or "")
            local side = SB_JobSide(job)
            if reg ~= "" and side then
                local idx = WW2_SB.GradeRankOfName(side, job.name or "")
                if idx > 0 then
                    local key = side .. "|" .. reg
                    if idx > (SB_regTop[key] or 0) then SB_regTop[key] = idx end
                end
            end
        end
    end
end
-- Index du grade-chef (sommet) du régiment `reg` du camp `side`, ou 0 si régiment sans grade classé.
function WW2_SB.RegimentTopRank(side, reg)
    if not SB_regTop or not next(SB_regTop) then SB_BuildRegTop() end   -- (re)build tant que vide (RPExtraTeams pas prêt)
    return SB_regTop[side .. "|" .. reg] or 0
end

-- Le joueur `actor` est-il le CHEF (grade sommet absolu) du régiment de `target` ? Server-authoritative
-- (peine de mort, attribution de tampon). `>=` par sûreté même si un seul job porte le grade sommet.
function WW2_SB.IsRegimentChief(actor, target)
    if not (IsValid(actor) and IsValid(target)) then return false end
    local reg = WW2_SB.RegimentOf(target)
    if reg == "" or WW2_SB.RegimentOf(actor) ~= reg then return false end
    local myRank = WW2_SB.GradeRankIndex(actor)
    if myRank <= 0 then return false end
    local top = WW2_SB.RegimentTopRank(WW2_SB.Side(actor), reg)
    return top > 0 and myRank >= top
end

-- [Lot C] ÉCHELLE DES CONDAMNATIONS (code pénal Heer) — ÉMISSION + DOUBLE VALIDATION (retours 2026-07-21) :
--   mise en rappel  -> tout Feld (DIRECT) · rapport d'incident -> tout SO (DIRECT, pris en charge par la Feld)
--   rétrogradation  -> chef du régiment du condamné OU officier Feld       → validée par l'AUTRE autorité
--   peine de mort   -> chef du régiment du condamné OU chef de la Feld      → validée par l'AUTRE autorité
-- Contre-pouvoir : une rétro/peine de mort n'est JAMAIS décidée par une seule personne (double validation).
WW2_SB.CONVICT_LEVELS = {
    { id = "rappel",   label = "Mise en rappel" },
    { id = "demotion", label = "Rétrogradation" },
    { id = "death",    label = "Peine de mort" },
}
WW2_SB.CONVICT_NEEDS_VALIDATION = { demotion = true, death = true }   -- niveaux passant par la double validation
function WW2_SB.CanConvictLevel(actor, target, id)
    if WW2_SB.StaffBypass(actor, target) then return true end   -- [C16] staff = autorité neutre (jamais sur soi, hors SA)
    if id == "rappel"   then return WW2_SB.IsFeld(actor) end
    if id == "demotion" then
        return WW2_SB.IsRegimentChief(actor, target) or (WW2_SB.IsFeld(actor) and WW2_SB.IsOfficer(actor))
    end
    if id == "death" then
        return WW2_SB.IsRegimentChief(actor, target) or (WW2_SB.IsFeld(actor) and WW2_SB.IsRegimentChief(actor, actor))
    end
    return false
end
function WW2_SB.ConvictLevels(actor, target)
    local out = {}
    for _, lv in ipairs(WW2_SB.CONVICT_LEVELS) do
        if WW2_SB.CanConvictLevel(actor, target, lv.id) then out[#out + 1] = lv end
    end
    return out
end
-- [Lot C] Rôle de l'ÉMETTEUR (détermine QUI doit valider) : "chief" = chef du régiment du condamné ·
-- "feldchief" = chef de la Feldgendarmerie (peine de mort) · "feldofficer" = officier Feld (rétrogradation).
function WW2_SB.ConvictRole(actor, target, id)
    if WW2_SB.IsRegimentChief(actor, target) then return "chief" end
    if id == "death" and WW2_SB.IsFeld(actor) and WW2_SB.IsRegimentChief(actor, actor) then return "feldchief" end
    if WW2_SB.IsFeld(actor) and WW2_SB.IsOfficer(actor) then return "feldofficer" end
    return nil
end
-- [Lot C] `validator` peut-il VALIDER la condamnation en attente `req` sur `target` ? Contre-pouvoir :
-- JAMAIS l'émetteur (bySid). Staff = autorité neutre. Sinon l'autorité OPPOSÉE à l'émetteur (cf ConvictRole).
function WW2_SB.CanValidateConvict(validator, target, req)
    if not (IsValid(validator) and istable(req)) then return false end
    if req.validated then return false end
    if validator == target then return false end   -- le condamné ne valide JAMAIS sa propre condamnation
    if req.bySid and WW2_SB.SidOf and req.bySid == WW2_SB.SidOf(validator) then return false end   -- pas l'émetteur
    if WW2_SB.IsStaff(validator) then return true end   -- staff = autorité neutre (le bySid ci-dessus garantit 2 personnes)
    local role, lvl = req.byRole, req.level
    local feldOffic = WW2_SB.IsFeld(validator) and WW2_SB.IsOfficer(validator)
    local feldChief = WW2_SB.IsFeld(validator) and WW2_SB.IsRegimentChief(validator, validator)
    local tgtChief  = IsValid(target) and WW2_SB.IsRegimentChief(validator, target)   -- chef du régiment du condamné
    local anyChief  = WW2_SB.IsRegimentChief(validator, validator)
    -- conflit : émetteur (Feld) et condamné du MÊME régiment -> le chef du régiment du condamné serait
    -- l'émetteur lui-même -> n'importe quel chef de régiment peut valider (contre-pouvoir préservé).
    local conflict  = req.byReg and IsValid(target) and req.byReg == WW2_SB.RegimentOf(target)
    if lvl == "demotion" then
        if role == "chief"       then return feldOffic end
        if role == "feldofficer" then return tgtChief or (conflict and anyChief) end
    elseif lvl == "death" then
        if role == "chief"     then return feldChief end
        if role == "feldchief" then return tgtChief or (conflict and anyChief) end
    end
    return false
end

-- [P9] Paquetage auto : classes d'armes EXCLUES de l'affichage (le livret + outils sandbox + armes HL2
-- par défaut qui polluent le paquetage en sandbox). Seules les vraies armes RP/combat restent.
WW2_SB.WEAPON_EXCLUDE = {
    -- [V1.1] Livret / papiers / porte-doc = OUTILS, pas des armes de combat -> exclus du paquetage
    -- (ils s'affichaient à tort comme "arme principale"). Le held est de toute façon transitoire.
    sb_soldbuch = true, weapon_ww2_soldbuch = true,
    -- outils sandbox / physique
    gmod_tool = true, gmod_camera = true, gmod_toolgun = true, weapon_physgun = true, weapon_physcannon = true,
    keys = true, weapon_fists = true, arrest_stick = true, unarrest_stick = true, weapon_medkit = true,
    gmod_hands = true,   -- [C2/C3] les « mains » (gmod_hands) ne sont pas une arme -> hors paquetage
    mvp_perfecthands = true,   -- [C42] « Mains » (Perfect Hands, LBDH) : même raison — s'affichait dans le paquetage
    -- armes Half-Life 2 par défaut (sandbox)
    weapon_crowbar = true, weapon_stunstick = true, weapon_pistol = true, weapon_357 = true,
    weapon_smg1 = true, weapon_ar2 = true, weapon_shotgun = true, weapon_crossbow = true,
    weapon_frag = true, weapon_rpg = true, weapon_slam = true, weapon_bugbait = true,
    weapon_annabelle = true, weapon_alyxgun = true, weapon_brickbat = true, weapon_flaregun = true,
    weapon_citizenpackage = true, weapon_citizensuitcase = true, weapon_extinguisher = true,
}

----------------------------------------------------------------------
-- 1ter) MOTEUR DE PERMISSIONS (P0-C, 2026-07-02)
-- Un DROIT = RÔLE (qui) × TIER (seuil de grade) × SCOPE (lien à la cible).
-- Décision UNIQUE : CanEditField (champs) / CanDoAction (commandes).
-- Whitelist : tout champ absent de FIELD_RULES est NON éditable (AUTO/inconnu) -> refus.
----------------------------------------------------------------------

-- Prédicats de rôle appliqués au VIEWER.
local SB_ROLE_PRED = {
    everyone  = function(v) return true end,
    so        = function(v) return WW2_SB.IsSO(v) end,       -- sous-off ET +
    officer   = function(v) return WW2_SB.IsOfficer(v) end,
    medic     = function(v) return WW2_SB.IsMedicSO(v) end,  -- gère le mode "tous médecins"
    feld      = function(v) return WW2_SB.IsFeld(v) end,
    formateur = function(v) return WW2_SB.IsFormateur(v) end,
    staff     = function(v) return WW2_SB.IsStaff(v) end,
}
local SB_TIER_ORD = { rank = 1, so = 2, officer = 3 }
local function sbTierOK(v, minTier)
    if not minTier then return true end
    return (SB_TIER_ORD[WW2_SB.TierOf(v)] or 1) >= (SB_TIER_ORD[minTier] or 1)
end
local function sbScopeOK(v, t, scope)
    if not scope or scope == "ANY" then return true end
    if scope == "SELF" then return v == t end
    if scope == "SIDE" then return WW2_SB.Side(v) == WW2_SB.Side(t) end
    if scope == "REG"  then return WW2_SB.SameRegiment(v, t) end
    if scope == "SUPERIOR" then
        -- Même camp + grade STRICTEMENT supérieur. [audit #6] On compare par NIVEAU d'équivalence (pas la
        -- position brute) : deux grades de familles différentes au même échelon (ex. Fallschirmjäger Heer ≈
        -- Grenadier SS) ne se dominent pas. Le viewer doit avoir un grade RECONNU (niveau > 0).
        if WW2_SB.Side(v) ~= WW2_SB.Side(t) then return false end
        local rv = WW2_SB.GradeLevelIndex(v)
        return rv > 0 and rv > WW2_SB.GradeLevelIndex(t)
    end
    return false
end

-- Un grant = { role=, tier=(optionnel), scope=(optionnel) }. Matche si les trois passent.
function WW2_SB.GrantMatches(viewer, target, g)
    if g.role == "owner" then return IsValid(target) and viewer == target end
    local pred = SB_ROLE_PRED[g.role]
    if not pred or not pred(viewer) then return false end
    if not sbTierOK(viewer, g.tier) then return false end
    return sbScopeOK(viewer, target, g.scope)
end

-- Whitelist ORDONNÉE des champs éditables. L'INDEX = identifiant réseau (wire) pour FieldSet
-- en P0-D (le client enverra un UInt, jamais une clé string). {clé, grants, maxlen, type}.
-- [C26+ retour test 2026-07-21] Les champs de signalement médical (blood/height/weight/build/hair/
-- eyes/beard/shoeSize/marks) sont éditables par le médecin ET le Feld SO (même camp), pas médecin only.
-- [C49 · 2026-08-07] Le seuil `tier="so"` est RETIRÉ de tous les grants `feld` : la police militaire
-- contrôle les papiers en tant que CORPS, pas en tant que grade. Un Grenadier de la Feldgendarmerie
-- (feld01) ou un Private de la Military Police (mp01) est un policier en service : il doit pouvoir
-- corriger un livret sur le terrain. Le seuil sous-officier interdisait ça à 4 grades sur 15 côté
-- Feld et 3 sur 14 côté MP — soit la quasi-totalité des joueurs réellement présents en patrouille.
-- Le contre-pouvoir n'est pas le grade : c'est la TRAÇABILITÉ (WW2_SB.Audit sur chaque field_set).
-- Le grant `feld` est étendu à TOUS les champs (tailles, notes, engagements, distinctions) : « modifier
-- toutes les informations » (décision user 2026-08-07).
local SB_FIELD_DEFS = {
    {"name",         { {role="owner"}, {role="feld", scope="SIDE"} },            48},
    {"birthDate",    { {role="owner"}, {role="feld", scope="SIDE"} },            24, "birthyear"},
    {"birthPlace",   { {role="owner"}, {role="feld", scope="SIDE"} },            48},
    {"blood",        { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                       8},
    {"status",       { {role="owner"}, {role="feld", scope="SIDE"}, {role="so", scope="REG"} }, 64},
    {"height",       { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      16},
    {"weight",       { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      16},
    {"build",        { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      32},
    {"face",         { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} }, 32}, -- [C26+] forme du visage : owner + médecin + Feld (l'UI édite "face", pas "religion")
    {"hair",         { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      32},
    {"eyes",         { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      32},
    {"beard",        { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                      32},
    {"shoeSize",     { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                       8},
    {"marks",        { {role="owner"}, {role="medic", scope="SIDE"}, {role="feld", scope="SIDE"} },                     300},
    {"clothingSize", { {role="owner"}, {role="feld", scope="SIDE"} },                                    8},
    {"helmetSize",   { {role="owner"}, {role="feld", scope="SIDE"} },                                    8},
    {"gasMaskSize",  { {role="owner"}, {role="feld", scope="SIDE"} },                                    8},
    {"bootSize",     { {role="owner"}, {role="feld", scope="SIDE"} },                                    8},
    {"equipmentNotes",{ {role="owner"}, {role="feld", scope="SIDE"} },                                 600},
    {"engagements",  { {role="officer", scope="SIDE"}, {role="feld", scope="SIDE"} },                  600},
    {"distinctions", { {role="officer", scope="SIDE"}, {role="feld", scope="SIDE"} },                  600},
    {"history",      { {role="owner"}, {role="feld", scope="SIDE"} },          4000},
}
WW2_SB.FIELD_KEYS  = {}   -- liste ordonnée (index wire)
WW2_SB.FIELD_RULES = {}   -- map clé -> def
for i, d in ipairs(SB_FIELD_DEFS) do
    WW2_SB.FIELD_KEYS[i] = d[1]
    WW2_SB.FIELD_RULES[d[1]] = { grants = d[2], maxlen = d[3], vtype = d[4] }
end

-- [C50] Libellé lisible d'un champ, pour les messages de verrouillage (chat serveur + bulles client).
-- « Champ verrouillé » doit nommer le champ tel que le joueur le voit dans son livret, pas sa clé interne.
WW2_SB.FIELD_LABELS = {
    name = "Nom", birthDate = "Date de naissance", birthPlace = "Lieu de naissance",
    blood = "Groupe sanguin", status = "Statut", height = "Taille", weight = "Poids",
    build = "Corpulence", face = "Visage", hair = "Cheveux", eyes = "Yeux", beard = "Barbe",
    shoeSize = "Pointure", marks = "Signes particuliers", clothingSize = "Taille de vareuse",
    helmetSize = "Taille de casque", gasMaskSize = "Taille de masque", bootSize = "Taille de bottes",
    equipmentNotes = "Notes d'équipement", engagements = "Engagements",
    distinctions = "Distinctions", history = "Historique",
}

-- [C16] Passe-droit staff : un staff EN SERVICE bypass les règles métier sur AUTRUI, mais PAS sur
-- SON PROPRE livret (anti-abus : il ne s'auto-décore / s'auto-édite pas avec ses pouvoirs staff).
-- Le superadmin natif garde le bypass partout, y compris sur lui-même (échappatoire technique).
-- Décision re-validée serveur (IsSuperAdmin fiable côté serveur ; côté client = self donc fiable aussi).
function WW2_SB.StaffBypass(viewer, target)
    if not WW2_SB.IsStaff(viewer) then return false end
    if viewer == target and not viewer:IsSuperAdmin() then return false end
    return true
end

----------------------------------------------------------------------
-- [C50 · 2026-08-07] VALIDATION OFFICIELLE & VERROU DE CHAMP
-- Deux crans distincts, tous deux à la main de la police militaire (Feld ALL / MP US, TOUT grade) :
--
--   1. VALIDATION OFFICIELLE du livret (`data.official`) — le contrôle a été fait, l'état civil est
--      certifié : le TITULAIRE ne peut plus retoucher son identité ni son signalement. Les autres
--      autorités (police militaire, médecin, officier, staff) gardent leurs droits : un livret
--      officiel reste corrigeable par qui de droit, il n'est figé QUE pour son porteur.
--   2. VERROU DE CHAMP (`data.locks[key]`) — outil anti-troll CIBLÉ : un policier fige un champ précis
--      qu'un joueur remplit n'importe comment, sans toucher au reste de son livret. C'est la réponse
--      chirurgicale demandée (« sans déranger les joueurs sérieux ») : on ne verrouille que ce qui pose
--      problème, pas tout le carnet.
--
-- Le gel ne s'applique QU'AU TITULAIRE. Poser ET lever exigent `viewer ~= target` : personne ne se
-- dégèle soi-même, il faut toujours un second joueur — même contre-pouvoir que la validation de
-- signature. Seul le superadmin fait exception (échappatoire technique, cf. CanLockField).
--
-- Les deux vivent au niveau JOUEUR (`data`, cf. LoadFile) et NON dans le perso : un joueur possède
-- six persos et choisit lequel est actif, il lui suffirait d'en créer un vierge et de l'épingler pour
-- effacer tout gel — par l'interface normale, sans rien forger. Même raison que `data.warnings`.
----------------------------------------------------------------------

-- Champs figés par la VALIDATION OFFICIELLE : état civil + signalement physique (décision user
-- 2026-08-07). Volontairement HORS liste : tailles d'équipement, notes, historique — le soldat
-- continue de tenir son propre carnet. Pour ceux-là, le verrou ciblé (`data.locks`) reste disponible.
WW2_SB.OFFICIAL_FROZEN = {
    name = true, birthDate = true, birthPlace = true, blood = true,
    height = true, weight = true, build = true, face = true,
    hair = true, eyes = true, beard = true, shoeSize = true, marks = true,
}

-- `prof` = conteneur de niveau JOUEUR : le fichier de sauvegarde côté serveur, la vue du livret côté
-- client — les deux portent `locks` et `official`, donc la même règle s'évalue des deux côtés.
-- Surtout PAS un perso : le gel doit survivre au changement de personnage et de camp.
-- Serveur autoritaire malgré tout — le client ne s'en sert que pour griser les champs.
function WW2_SB.FieldFrozen(prof, key)
    if not istable(prof) then return false end
    -- Refonte 30/11 : les verrous champ par champ (`locks`) ne figent plus rien ; seule la validation des
    -- papiers compte. Les anciens verrous restent dans les fichiers, sans effet.
    if istable(prof.official) and WW2_SB.OFFICIAL_FROZEN[key] then return true end
    return false
end

-- Qui peut valider officiellement un livret / poser-lever un verrou de champ : la police militaire du
-- MÊME CAMP (tout grade — cf C49) ou le staff en service (toutes nationalités : c'est de la modération).
-- Jamais sur son propre livret : sinon un policier se dégèlerait lui-même et le garde-fou tombe.
-- SEULE exception, l'échappatoire technique du superadmin, cohérente avec `StaffBypass` : sans elle,
-- un superadmin dont un champ a été gelé resterait bloqué tant qu'aucun policier n'est connecté — le
-- chemin d'écriture du titulaire (`S()`) consulte `FieldFrozen` en direct, sans passer par les grants.
function WW2_SB.CanLockField(viewer, target)
    if not (IsValid(viewer) and IsValid(target) and target:IsPlayer()) then return false end
    if viewer == target then return viewer:IsSuperAdmin() end
    if WW2_SB.IsStaff(viewer) then return true end
    return WW2_SB.IsFeld(viewer) and WW2_SB.Side(viewer) == WW2_SB.Side(target)
end

----------------------------------------------------------------------
-- [C57] ANNULATION D'UN ACTE DE TROLL
-- Un acte porté au livret (note, avertissement, rapport…) ne se MODIFIE pas — mais la police
-- militaire doit pouvoir neutraliser un troll. On n'efface donc rien : on RAYE.
--
--   « on ne déchire pas une page d'un registre, on la raye et on signe »
--
-- L'acte reste visible, barré, avec qui l'a annulé et pourquoi. Trois bénéfices : l'historique
-- reste intact, l'abus d'annulation devient traçable, et le livret garde la mémoire de son passé.
--
-- Règle de grade : un policier n'annule que l'acte d'un auteur de grade INFÉRIEUR au sien.
-- Le staff garde le bypass (modération) et l'auteur peut toujours rayer son propre acte.
--
-- ⚠️ DÉPENDANCE CONNUE : la comparaison repose sur `GradeRankIndex`. La refonte des grades
-- annoncée ici a bien eu lieu (2026-08) et l'index était effectivement retombé à 0 pour
-- presque tous les jobs — tout policier pouvait alors tout annuler. `GRADE_ORDER` a été
-- réécrite sur les six crans actuels et la règle discrimine de nouveau ; toute nouvelle
-- refonte des grades doit passer par GRADE_ORDER / GRADE_ALIASES, pas par ce fichier.
----------------------------------------------------------------------
-- [C54] Ne garde que le DERNIER acte de chaque `id`. Les évaluations s'empilent dans la
-- sauvegarde (historique immuable), mais le client n'affiche que l'acte en vigueur : envoyer les
-- dix reprises d'une spécialité gonflerait le message d'ouverture du livret pour rien — et ce
-- message a une limite dure de 64 Ko au-delà de laquelle le livret ne s'ouvre plus du tout.
-- Partagé pour que le payload d'ouverture et les mises à jour en direct disent la même chose.
function WW2_SB.LastActs(list)
    local last, out = {}, {}
    for _, f in ipairs(istable(list) and list or {}) do
        if istable(f) and f.id then last[f.id] = f end
    end
    for _, f in pairs(last) do out[#out + 1] = f end
    return out
end

-- `target` = porteur du livret. OBLIGATOIRE : sans lui, `StaffBypass(ply, nil)` renvoie vrai et le
-- trou d'auto-blanchiment décrit plus bas se rouvre en entier. D'où le `IsValid(target)` en tête.
-- `hardDelete` = suppression définitive plutôt qu'annulation.
function WW2_SB.CanVoidAct(ply, act, target, hardDelete)
    if not (IsValid(ply) and istable(act) and IsValid(target)) then return false end
    -- On ne barre pas deux fois — mais un acte barré reste SUPPRIMABLE (décision user 2026-08-08,
    -- après test en jeu) : barrer d'abord puis constater que c'était du troll pur est un cas réel,
    -- et le graver au livret pour toujours n'aurait pas de sens. Les trois mêmes personnes y ont
    -- droit : l'auteur de l'acte, la police militaire, le staff.
    -- ⚠️ Contrepartie assumée : l'auteur d'un acte abusif peut le supprimer APRÈS qu'un supérieur
    -- l'a annulé, effaçant du livret la trace de la sanction. `WW2_SB.Audit` conserve les deux
    -- gestes avec leur texte — la modération garde donc de quoi remonter l'abus.
    if act.voided and not hardDelete then return false end
    -- Son propre acte : toujours, quel que soit le livret. C'est le cas que V1.1-B6 tenait à préserver.
    local sid = (WW2_SB.SidOf and WW2_SB.SidOf(ply)) or ply:SteamID64()
    if act.bySid and sid and act.bySid == sid then return true end
    -- [C62] AUTO-BLANCHIMENT. Le handler n'exige ni session ni proximité (retirées en V1.1-B6) : sans
    -- ce qui suit, un Feld gradé — ou n'importe quel staff — effaçait TOUT son propre casier à distance,
    -- en boucle, en une douzaine de secondes. `StaffBypass` refuse déjà `ply == target` hors superadmin ;
    -- la ligne d'après ferme la même porte pour la police militaire.
    if WW2_SB.StaffBypass(ply, target) then return true end   -- modération, sans condition de grade
    if target == ply then return false end
    if not WW2_SB.IsFeld(ply) then return false end
    -- Grade de l'auteur AU MOMENT de la signature (`byRank`). Absent des actes anciens : on refuse
    -- plutôt que de supposer — un acte non comparable ne doit pas devenir annulable par défaut.
    local mine   = WW2_SB.GradeRankIndex(ply)
    local theirs = tonumber(act.byRank)
    if not (mine and mine > 0 and theirs) then return false end
    return mine > theirs
end

-- Peut éditer CE champ sur CETTE cible ? (whitelist + staff bypass + grants)
-- `prof` (optionnel) = profil/vue de la cible : fourni, il applique en plus le gel C50 au TITULAIRE.
function WW2_SB.CanEditField(viewer, target, key, prof)
    if not IsValid(viewer) then return false end
    local def = WW2_SB.FIELD_RULES[key]
    if not def then return false end                        -- champ AUTO/inconnu -> refus
    if WW2_SB.StaffBypass(viewer, target) then return true end   -- [C16] staff bypass, sauf sur son propre livret (hors SA)
    -- [C50] Gel : le TITULAIRE perd la main sur un champ verrouillé ou couvert par la validation
    -- officielle. Les autres autorités (police militaire, médecin, officier) ne sont PAS concernées —
    -- c'est justement à elles de corriger ce que le porteur ne peut plus toucher.
    if viewer == target and WW2_SB.FieldFrozen(prof, key) then return false end
    for _, g in ipairs(def.grants) do
        if WW2_SB.GrantMatches(viewer, target, g) then return true end
    end
    return false
end

-- Commandes (mêmes prédicats). super_only = superadmin ; no_staff_bypass = pas de passe-droit staff.
WW2_SB.ACTION_RULES = {
    -- WW2_Remark_Add : [C20] règle dédiée WW2_SB.CanWarn (grade≥Rottenführer + cible inférieure même régiment, OU Feld). Le CARNET DE NOTE (tout le monde) est séparé (isNote côté net).
    WW2_Remark_Erase       = { grants = { {role="officer", scope="SIDE"} } }, -- efface avert. feld/so du proprio
    WW2_Formation_Validate = { grants = { {role="formateur", scope="SIDE"} } },
    WW2_Report_Medical     = { grants = { {role="medic",   scope="ANY"} } },  -- [C23] rapport médical : médecins des DEUX camps
    WW2_Medical_Fitness    = { grants = { {role="medic",   scope="SIDE"} } }, -- apte/inapte, tout médecin
    WW2_Medical_VaccAdd    = { grants = { {role="medic",   scope="SIDE"} } },
    -- [Lot C] émis par TOUT SO (même camp) ; la Feld le prend en charge et décide de la suite.
    -- [C49] + grant `feld` SANS seuil de grade : constater une infraction et rédiger le PV est LE métier
    -- de la police militaire. Le réserver aux sous-officiers privait de leur outil principal les 4 grades
    -- du rang de la Feldgendarmerie et les 2 premiers de la Military Police — ceux qui patrouillent.
    WW2_Report_Incident    = { grants = { {role="so", scope="SIDE"}, {role="feld", scope="SIDE"} } },
    WW2_Medal_Award        = { grants = { {role="officer", scope="REG"} }, no_staff_bypass = true }, -- +superadmin au handler
    WW2_Medal_Remove       = { grants = { {role="feld", tier="so", scope="SIDE"} } }, -- sous-officier Feld/MP+ : retrait dans son camp
    WW2_Journal_Add        = { grants = { {role="everyone", scope="ANY"} } }, -- proximité/session ajoutés au handler
    WW2_Stamp_Apply        = { grants = { {role="officer", scope="REG"}, {role="feld", scope="SIDE"} } }, -- régiment pour officier+, contrôle pour Feld
    WW2_Order_Add          = { grants = { {role="everyone", scope="SUPERIOR"} } }, -- ordre de mission : grade supérieur même camp (page 12)
    WW2_Career_Demote      = { grants = { {role="officer", scope="SIDE"} } }, -- rétrograder (carrière p.4) : officier même camp + staff
    -- (condamner = échelle par niveau, voir WW2_SB.ConvictLevels — pas une simple ACTION_RULE)
}
function WW2_SB.CanDoAction(viewer, target, action)
    if not IsValid(viewer) then return false end
    local def = WW2_SB.ACTION_RULES[action]
    if not def then return false end
    if def.super_only then return viewer:IsSuperAdmin() end
    if not def.no_staff_bypass and WW2_SB.StaffBypass(viewer, target) then return true end   -- [C16] pas de bypass staff sur son propre livret (hors SA)
    if not def.grants then return false end
    for _, g in ipairs(def.grants) do
        if WW2_SB.GrantMatches(viewer, target, g) then return true end
    end
    return false
end

-- [C20] AVERTISSEMENT officiel — règle DÉDIÉE (le moteur grants ne sait pas exprimer
-- « grade ≥ Rottenführer + cible strictement inférieure + même régiment »). Design figé 2026-07-15 :
--   · émetteur FELD (police militaire) : large — tout régiment, tout camp (cf C34), tout grade.
--   · sinon : grade ≥ seuil (Rottenführer axis / Sergeant US), cible du MÊME
--     RÉGIMENT et de grade STRICTEMENT INFÉRIEUR à l'émetteur.
--   · PAS de bypass staff : un staff ne POSE pas d'avertissement (action RP — moitié « poser » de C15) ;
--     il peut seulement en retirer (modération, chemin WW2_Remark_Erase).
-- [Échelle unifiée] Seuil défini par TOKEN (résolu à la volée) et non par index dur :
-- une refonte des grades décale les positions, un index fixe pointerait sur le
-- mauvais cran. Le seuil est le PREMIER cran de sous-officier de chaque camp
-- (cran 3) — c'est là que se trouvaient Sergeant et Rottenführer avant la refonte,
-- l'exigence RP est donc inchangée.
WW2_SB.WARN_MIN_TOKEN = { us = "Junior NCO", axis = "Unteroffizier ohne Portepee" }
function WW2_SB.WarnMinIdx(side)
    return WW2_SB.GradeRankOfName(side, WW2_SB.WARN_MIN_TOKEN[side] or "")
end
function WW2_SB.CanWarn(viewer, target)
    if not (IsValid(viewer) and IsValid(target)) then return false end
    if viewer == target then return false end
    if WW2_SB.IsFeld(viewer) then return true end
    local side   = WW2_SB.Side(viewer)
    local rv     = WW2_SB.GradeRankIndex(viewer)
    local minIdx = WW2_SB.WarnMinIdx(side)
    if minIdx <= 0 or rv < minIdx then return false end
    if not WW2_SB.SameRegiment(viewer, target) then return false end
    return rv > WW2_SB.GradeRankIndex(target)
end

----------------------------------------------------------------------
-- CATALOGUE DE TAMPONS (chantier 2 / A1) — PNG par régiment + 2 contrôle Feld.
-- Images = PNG dans materials/ww2_soldbuch/stamps/ (livrés par le Workshop), chargées via
-- WW2_SB.TamponMat(id) côté client. Index réseau = STAMP_WIRE.
----------------------------------------------------------------------
-- `img` = nom du matériau dans materials/ww2_soldbuch/stamps/<img>.png · `side` = camp (couleur/filtre).
WW2_SB.STAMPS = {
    -- ===== AXE (ALL) =====
    reg_37      = { label = "37. Panzergrenadier",  kind = "regiment", side = "axis", token = "panzergrenadier", img = "reg_37" },
    reg_17pz    = { label = "17. Panzer-Abteilung", kind = "regiment", side = "axis", token = "panzer",          img = "reg_17pz" },
    reg_8fj     = { label = "8. Fallschirmjäger",   kind = "regiment", side = "axis", token = "fallschirm",      img = "reg_8fj", scale = 1.5 },
    reg_feld    = { label = "Feldgendarmerie",      kind = "regiment", side = "axis", token = "feldgendarmerie", img = "reg_feld" },
    medic       = { label = "Service de santé",     kind = "medic",    side = "axis", img = "medic" },
    ctrl_pass   = { label = "Laissez-passer",       kind = "control",  side = "axis", result = "accept", img = "ctrl_pass" },
    ctrl_refuse = { label = "Accès refusé",         kind = "control",  side = "axis", result = "refuse", img = "ctrl_refuse" },
    -- ===== US (les tampons _us gardent leur index wire ; les régiments US sont AJOUTÉS EN FIN) =====
    ctrl_pass_us   = { label = "Laissez-passer (MP)", kind = "control", side = "us", result = "accept", img = "ctrl_pass_us" },
    ctrl_refuse_us = { label = "Accès refusé (MP)",   kind = "control", side = "us", result = "refuse", img = "ctrl_refuse_us" },
    reg_41      = { label = "2nd Armored Division",  kind = "regiment", side = "us", token = "armored",         img = "reg_41" },
    reg_506     = { label = "506th PIR",            kind = "regiment", side = "us", token = "506",             img = "reg_506" },
    reg_67      = { label = "67th Armored Regiment", kind = "regiment", side = "us", token = "67",              img = "reg_67" },
    reg_mp_us   = { label = "Military Police",       kind = "regiment", side = "us", token = "military police", img = "reg_mp_us" },
    medic_us    = { label = "Medical Corps",         kind = "medic",    side = "us", img = "medic_us" },
}
-- Liste ORDONNÉE = identifiant réseau. AJOUTER EN FIN (ne jamais réordonner : l'index = le wire).
WW2_SB.STAMP_WIRE  = { "reg_37", "reg_17pz", "reg_8fj", "reg_feld", "unit916", "medic", "ctrl_pass", "ctrl_refuse", "ctrl_pass_us", "ctrl_refuse_us",
    "reg_41", "reg_506", "reg_67", "reg_mp_us", "medic_us" }
WW2_SB.STAMP_INDEX = {}
for i, id in ipairs(WW2_SB.STAMP_WIRE) do WW2_SB.STAMP_INDEX[id] = i end

-- Tampons que `viewer` peut apposer (selon régiment / rôle). Renvoie une liste d'ids.
-- Staff/superadmin = tous (test). Officier/SO = tampon de SON régiment. Feld = 2 contrôle.
-- Médecin = tampon médical. (Paliers plus fins = Q-A1b/c, à affiner.)
function WW2_SB.AvailableStamps(viewer, target)
    local out = {}
    if not IsValid(viewer) then return out end
    -- 2 tampons de CONTRÔLE selon le CAMP DU VISEUR (IsFeld couvre déjà Feldgendarmerie ALL + Military
    -- Police US) : côté US -> tampons MP US, côté ALL -> tampons Feldgendarmerie. Régiment/sanction = plus tard.
    if WW2_SB.IsFeld(viewer) or WW2_SB.IsStaff(viewer) then
        if WW2_SB.Side(viewer) == "us" then
            out[1] = "ctrl_pass_us"; out[2] = "ctrl_refuse_us"
        else
            out[1] = "ctrl_pass"; out[2] = "ctrl_refuse"
        end
    end
    if WW2_SB.IsOfficer(viewer) and WW2_SB.SameRegiment(viewer, target) then
        local rid = WW2_SB.RegimentStampOf(viewer)
        if rid then out[#out + 1] = rid end
    end
    return out
end

-- [C8] Tampon de RÉGIMENT d'un joueur : match par token le PLUS SPÉCIFIQUE (le plus long), et UN SEUL.
-- Bug corrigé : « panzer » (17.) est une sous-chaîne de « panzergrenadier » (37.) → l'ancien
-- find-all donnait les tampons 37 ET 17 au chef du 37.
function WW2_SB.RegimentStampOf(ply)
    local reg = WW2_SB.RegimentOf(ply)
    if reg == "" then return nil end
    local best
    for _, id in ipairs(WW2_SB.STAMP_WIRE) do
        local d = WW2_SB.STAMPS[id]
        if d and d.kind == "regiment" and d.token and string.find(reg, d.token, 1, true)
           and (not best or #d.token > #WW2_SB.STAMPS[best].token) then best = id end
    end
    return best
end

-- [SIG étape 3] Tampons du CATALOGUE que `ply` peut apposer en drag&drop (renvoie {id,label,side}).
-- staff/superadmin = TOUS (test/gestion) · Feld = contrôle (par camp) · médecin = tampon médical (par camp) ·
-- officier = tampon de SON régiment · tamponer = le tampon ATTRIBUÉ ([C9], repli régiment si perm legacy).
function WW2_SB.DragTampons(ply)
    local out, seen = {}, {}
    if not IsValid(ply) then return out end
    local side = WW2_SB.Side(ply)
    local function add(id)
        local d = WW2_SB.STAMPS[id]
        if d and not seen[id] then seen[id] = true; out[#out + 1] = { id = id, label = d.label, side = d.side } end
    end
    if WW2_SB.IsStaff(ply) then
        for _, id in ipairs(WW2_SB.STAMP_WIRE) do add(id) end
        return out
    end
    if WW2_SB.IsFeld(ply) then
        if side == "us" then add("ctrl_pass_us"); add("ctrl_refuse_us") else add("ctrl_pass"); add("ctrl_refuse") end
    end
    if WW2_SB.IsMedic(ply) then add(side == "us" and "medic_us" or "medic") end
    -- [C38] tampon de RÉGIMENT : perm explicite attribuée à SON PERSO ACTIF, avec verrou régiment
    -- (TamponGranted). Les officiers et grades supérieurs ont automatiquement le tampon de leur
    -- régiment ; les autres membres doivent recevoir une permission explicite.
    local gid = WW2_SB.TamponGranted and WW2_SB.TamponGranted(ply) or nil
    if gid and WW2_SB.STAMPS[gid] then add(gid) end
    if WW2_SB.IsRegimentChief and WW2_SB.IsRegimentChief(ply, ply) then
        local rid = WW2_SB.RegimentStampOf(ply)   -- tampon du régiment dont il est le chef (grade sommet)
        if rid and rid ~= gid and WW2_SB.STAMPS[rid] then add(rid) end
    end
    return out
end

----------------------------------------------------------------------
-- RAPPORTS STRUCTURÉS (PV) — schéma partagé : pilote le formulaire (client), la validation +
-- stockage (serveur) et le rendu détail. `short`=champ 1 ligne, sinon bloc multiligne.
----------------------------------------------------------------------
-- [Date] Affiche les 2 dates. À partir de "JJ/MM/AAAA" (ou "JJ/MM/AAAA HH:MM") du serveur, rend
-- "JJ-MM-1944[ HH:MM] - AAAA" : date RP (année 1944) + année IRL réelle à la fin.
function WW2_SB.RPFormat(s)
    local d, m, y, rest = string.match(tostring(s or ""), "^(%d%d)/(%d%d)/(%d%d%d%d)%s*(.-)%s*$")
    if not d then return tostring(s or "") end
    return d .. "-" .. m .. "-1944" .. (rest ~= "" and (" " .. rest) or "") .. " - " .. y
end

WW2_SB.REPORT_FIELDS = {
    incident = {
        { id = "title",  label = "Objet / titre",              ph = "Ex : Altercation au poste 3",       short = true,  max = 80  },
        { id = "place",  label = "Lieu",                       ph = "Ex : Caserne, secteur B",           short = true,  max = 60  },
        { id = "body",   label = "Faits constatés / infraction", ph = "Description de l'infraction constatée…", short = false, max = 800 },
    },
    medical = {
        { id = "title",  label = "Objet",                      ph = "Ex : Passage infirmerie — premiers soins", short = true,  max = 80  },
        { id = "injury", label = "Blessure / motif",           ph = "Ex : Éclat au bras gauche",         short = true,  max = 120 },
        { id = "body",   label = "Soins effectués",            ph = "Soins prodigués, prescriptions, suite à donner…", short = false, max = 800 },
    },
}

----------------------------------------------------------------------
-- DOSSIER MÉDICAL (B3) — critères notés /20, moyenne → apte (≥10) / inapte (<10).
-- Partagé : le formulaire client et la validation serveur utilisent le MÊME barème + calcul.
----------------------------------------------------------------------
WW2_SB.MEDICAL_CRITERIA = {
    { id = "physique",  label = "Examen physique" },
    { id = "condition", label = "Endurance / condition" },
    { id = "sensoriel", label = "Vue & audition" },
    { id = "mental",    label = "État psychologique" },
    { id = "vaccins",   label = "Vaccinations à jour" },
}
WW2_SB.MEDICAL_PASS = 10   -- seuil apte

-- Moyenne /20 (1 décimale) des critères présents. `scores` = { [id] = 0..20 }.
function WW2_SB.MedicalAverage(scores)
    local sum, n = 0, 0
    for _, c in ipairs(WW2_SB.MEDICAL_CRITERIA) do
        local v = math.Clamp(tonumber(scores and scores[c.id]) or 0, 0, 20)
        sum = sum + v; n = n + 1
    end
    if n == 0 then return 0 end
    return math.Round(sum / n, 1)
end
function WW2_SB.MedicalFitness(avg) return (avg >= WW2_SB.MEDICAL_PASS) and "apte" or "inapte" end

----------------------------------------------------------------------
-- FORMATIONS DE SPÉCIALITÉ (Part 1) — vraies spécialités du 7AC (spécialité.txt). Chaque spécialité a une
-- GRILLE de critères : kind="score" (noté /5) ou kind="check" (règle RP à cocher). Validée si la moyenne des
-- critères /5 ≥ FORMATION_PASS ET tous les "check" respectés. Partagé (formulaire + validation + détail).
----------------------------------------------------------------------
-- [C51 · 2026-08-07] 3.0 -> 2.5. Le code exigeait 3/5 alors que la règle appliquée par les formateurs
-- du serveur est « la moyenne, soit 2,5/5 ». Deux barèmes en parallèle, celui du code étant invisible :
-- une note de 2,5 à 2,9 était refusée sans que personne comprenne pourquoi.
WW2_SB.FORMATION_PASS = 2.5   -- moyenne /5 minimale pour valider
WW2_SB.FORMATIONS_SPEC = {
    -- ===== 4 spécialités DOCUMENTÉES (spécialité.txt) =====
    { id="engineer", name="Pionnier / Génie", sub="Pionier / Combat Engineer",
      desc="Génie de combat : pose de mines dans les limites, constructions défensives réalistes, franchissement d'obstacles anti-char, dans le respect des règles de sécurité.",
      criteria={
        { label="Pose de mines (limite 4 par type, placement pertinent)", kind="score" },
        { label="Constructions défensives réalistes (pas d'abus)",        kind="score" },
        { label="Déploiement d'échelle / franchissement anti-char",       kind="check" },
        { label="Sécurité du chantier (ne bloque pas les alliés)",        kind="check" },
        { label="Connaissance des règles de génie",                       kind="check" } } },
    { id="recon", name="Reconnaissance", sub="Aufklärer / Reconnaissance",
      desc="Infiltration et renseignement en avant de l'armée, priorisation stricte des cibles, remontée d'informations au commandement.",
      criteria={
        { label="Infiltration / progression discrète",                    kind="score" },
        { label="Respect « +1 secteur devant l'armée »",                  kind="check" },
        { label="Priorisation des cibles (officier/SO/spécialiste/para)", kind="score" },
        { label="Remontée d'informations au commandement",                kind="score" },
        { label="Discipline de feu (pas de tir non prioritaire)",         kind="check" } } },
    { id="antitank", name="Anti-Tank", sub="Panzerjäger / Anti-Tank",
      desc="Destruction des blindés à courte portée : tir accroupi, gestion des charges, avance accompagnée, discipline d'emploi du lance-roquette.",
      criteria={
        { label="Tir antichar accroupi",                                  kind="score" },
        { label="Respect du maximum de 5 charges",                        kind="check" },
        { label="Avance accompagné en secteur ennemi",                    kind="check" },
        { label="Pas de tir sur l'infanterie (sauf en main + urgence)",   kind="check" },
        { label="Identification et engagement du blindé",                 kind="score" } } },
    { id="artillery", name="Artillerie", sub="Artillerie / Artillery",
      desc="Appui feu indirect : positionnement à l'arrière, respect de la cadence et des salves, précision, interdits (phosphore, tir direct) et emploi de la fumée.",
      criteria={
        { label="Positionnement du canon (≤ 1 secteur en arrière)",       kind="check" },
        { label="Respect de la cadence (3 min, salve = 10 obus)",         kind="check" },
        { label="Précision / coordination du bombardement",               kind="score" },
        { label="Interdits respectés (phosphore, tir direct char)",       kind="check" },
        { label="Emploi de la fumée (cooldown indépendant)",              kind="score" } } },
    -- ===== 5 spécialités RÉALISTES (règles à confirmer par le dev) =====
    { id="mg", name="Mitrailleur", sub="MG-Schütze / Machine Gunner",
      desc="Sert l'arme automatique : mise en batterie, tir par rafales courtes, changement de canon, coordination avec le pourvoyeur.",
      criteria={
        { label="Mise en batterie et champs de tir",                      kind="score" },
        { label="Tir par rafales courtes (économie des munitions)",       kind="score" },
        { label="Changement de canon à chaud",                            kind="check" },
        { label="Coordination tireur / pourvoyeur",                       kind="check" },
        { label="Sécurité (pas de tir fratricide)",                       kind="check" } } },
    { id="radio", name="Opérateur radio", sub="Funker / Radioman",
      desc="Liaisons radio de l'unité : procédures, chiffrement, discipline des transmissions, entretien du poste et fiabilité des comptes rendus.",
      criteria={
        { label="Procédures radio et indicatifs",                         kind="score" },
        { label="Chiffrement / déchiffrement des messages",               kind="score" },
        { label="Discipline des transmissions (brièveté)",                kind="check" },
        { label="Entretien et déploiement du poste",                      kind="check" },
        { label="Fiabilité des comptes rendus",                           kind="score" } } },
    { id="medic", name="Secouriste / Médical", sub="Sanitäter / Combat Medic",
      desc="Premiers soins sous le feu, triage, évacuation, statut protégé (ne combat pas) et traçabilité des soins.",
      criteria={
        { label="Premiers soins sous le feu",                             kind="score" },
        { label="Triage et priorisation des blessés",                     kind="score" },
        { label="Évacuation / brancardage",                               kind="score" },
        { label="Ne prend pas les armes (statut protégé)",                kind="check" },
        { label="Traçabilité des soins (rapport médical)",                kind="check" } } },
    { id="assault", name="Assaut / Sturmtrupp", sub="Sturmtrupp / Assault",
      desc="Combat rapproché et prise de position : progression en binôme, nettoyage de bâtiments et tranchées, grenades, discipline et appui feu.",
      criteria={
        { label="Progression et couverture en binôme",                    kind="score" },
        { label="Nettoyage de bâtiments / tranchées",                     kind="score" },
        { label="Emploi des grenades en localité",                        kind="score" },
        { label="Ne s'expose pas inutilement (discipline)",               kind="check" },
        { label="Coordination avec l'appui feu",                          kind="check" } } },
    { id="flame", name="Lance-flammes", sub="Flammenwerfer / Flamethrower",
      desc="Emploi du lance-flammes sur positions fortifiées : sécurité, gestion de l'autonomie, ciblage pertinent et coordination avec l'assaut.",
      criteria={
        { label="Emploi sur position fortifiée / retranchée",             kind="score" },
        { label="Sécurité (distance alliés, souffle)",                    kind="check" },
        { label="Gestion du réservoir (autonomie limitée)",               kind="check" },
        { label="Ne cible pas à découvert sans raison",                   kind="check" },
        { label="Coordination avec l'assaut",                             kind="score" } } },
}
WW2_SB.FORMATION_WIRE, WW2_SB.FORMATION_BYID, WW2_SB.FORMATION_INDEX = {}, {}, {}
for i, f in ipairs(WW2_SB.FORMATIONS_SPEC) do
    WW2_SB.FORMATION_WIRE[i] = f.id; WW2_SB.FORMATION_BYID[f.id] = f; WW2_SB.FORMATION_INDEX[f.id] = i
end

-- Résultat d'une grille : moyenne des critères /5 (1 décimale), tous les "check" respectés, et validée
-- (moyenne ≥ FORMATION_PASS ET tous cochés). `scores`/`checks` = tables indexées par n° de critère.
-- [C51] 4e retour : les LIBELLÉS des règles non cochées. Une formation peut être refusée avec 4/5 de
-- moyenne — il suffit d'une case oubliée — et jusqu'ici l'écran disait seulement « règles incomplètes ».
-- Le formateur n'avait aucun moyen de savoir laquelle : refus vécu comme un bug de calcul.
function WW2_SB.FormationResult(spec, scores, checks)
    local sum, n, allChecked, missing = 0, 0, true, {}
    for i, c in ipairs(spec.criteria or {}) do
        if c.kind == "score" then sum = sum + math.Clamp(tonumber(scores and scores[i]) or 0, 0, 5); n = n + 1
        elseif c.kind == "check" and not (checks and checks[i]) then
            allChecked = false
            missing[#missing + 1] = c.label
        end
    end
    local avg = (n > 0) and math.Round(sum / n, 1) or 0
    -- [C65] SEULE LA MOYENNE décide (décision user 2026-08-08, après test en jeu). Les cases « règle »
    -- restent notées et affichées — le formateur voit ce qui n'a pas été coché, et l'acte en garde la
    -- trace — mais elles ne bloquent plus la validation. `allChecked` et `missing` continuent d'être
    -- renvoyés : ils servent maintenant d'AVERTISSEMENT, plus de motif de refus.
    return avg, allChecked, (avg >= WW2_SB.FORMATION_PASS), missing
end

----------------------------------------------------------------------
-- FORMATIONS DE GRADE (Part 2). Partagé. Chaque grade = un MANUAL (sections consultables dans le livret) +
-- des STEPS (fiche de validation : coche + commentaire, note /5 si `scored`) + des GLOBALS (dimensions /5).
-- Validée = toutes les étapes cochées ET moyenne des notes (étapes notées + globales) ≥ FORMATION_PASS.
-- `auto=true` (Obergrenadier) : la validation déclenche l'auto-promotion (best-effort, hook whitelist).
----------------------------------------------------------------------
WW2_SB.FORMATIONS_GRADE = {
    { id="pfc", grade="Private First Class", side="us", sub="US Army · Militaire du rang", auto=false, formableBy="sergeant",
      desc="Former le militaire du rang à exécuter les ordres de base au sein de la 2nd Armored Division : mettre les hommes en position et faire respecter les consignes élémentaires. La formation renforce ses aptitudes tactiques, techniques et de commandement, dans la discipline et l'exemplarité. À l'issue, la recrue maîtrise la hiérarchie, la sécurité de l'arme, les ordres serrés et le Code du Soldat.",
      manual={
        { title="Rôle du Private First Class",
          body="Le Private First Class est un militaire du rang occupant une position essentielle au sein de l'unité, alliant discipline, compétence et exemplarité dans l'exécution des missions. Son rôle n'est pas celui d'un sous-officier : il exécute des ordres basiques, comme mettre les hommes en position et faire respecter les consignes de base. La présente formation, réservée aux formateurs, développe et renforce les aptitudes tactiques, techniques et de commandement nécessaires à l'accomplissement efficace des opérations." },
        { title="La hiérarchie US Army",
          body="Le formateur a le devoir de présenter à la recrue la composition complète de la hiérarchie. Officiers généraux : General of the Army, General, Lieutenant General, Major General, Brigadier General. Officiers supérieurs : Colonel, Lieutenant Colonel, Major. Officiers subalternes : Captain, First Lieutenant, Second Lieutenant. Sous-officiers supérieurs : Master Sergeant, First Sergeant, Technical Sergeant. Sous-officiers : Staff Sergeant, Sergeant. Militaires du rang : Corporal, Private First Class, Private." },
        { title="Régiments & spécialisations du CCA",
          body="La recrue doit être informée de l'organisation du Combat Command A (CCA), articulé autour de la 2nd Armored Division. Ses spécialisations sont au nombre de six : Anti-Tank, Flammentroop, Machinegun, Sniper, Engineer et Radioman. Chacune correspond à un emploi de combat précis que le soldat pourra rejoindre selon les besoins du régiment." },
        { title="Les règles de l'ISTC",
          body="Les Instructions Spéciales de Tirs et de Combat (ISTC) fixent les quatre règles de sécurité de l'arme, à faire apprendre par cœur. Règle n°1 : une arme doit toujours être considérée comme chargée. Règle n°2 : ne jamais pointer ni laisser pointer le canon d'une arme sur quelque chose que l'on ne veut pas détruire. Règle n°3 : garder l'index hors de la détente tant que les organes de visée ne sont pas sur l'objectif. Règle n°4 : être sûr de son objectif et de son environnement." },
        { title="Ordres de pied ferme & ordres de formation [hand]",
          body="Ordres de pied ferme, exécutés au garde à vous : « Gauche, gauche ! » (quart de tour à gauche), « Droite, droite ! » (quart de tour à droite), « Demi-tour, droite ! » (demi-tour vers la droite). ATTENTION : le demi-tour gauche n'existe pas dans nos rangs — c'est la question piège à poser à la recrue. Ordres de formation [hand] : « Repos ! » (bras croisés dans le dos, en attente d'instruction), « Garde à vous ! » (bras le long du corps, talons serrés), « Au salut militaire ! » (main au niveau de la tempe)." },
        { title="Présentation de la base, construction & tenue réglementaire",
          body="Le formateur fait visiter la base à la recrue et lui explique les différents bâtiments ainsi que leur fonctionnement. Il lui apprend les bases de la construction afin de se défendre et de protéger une zone, dans le respect des règles en vigueur. Il lui présente enfin la tenue réglementaire (tenue de combat, tenue de sortie) via les documents dédiés ; le port des médailles décernées est autorisé, mais tout port abusif est sévèrement sanctionné." },
        { title="Entrer dans un bureau",
          body="Procédure de présentation militaire en entrant dans un bureau : tenue impeccable et couvre-chef retiré, frapper deux coups fermes et attendre l'ordre « Entrez ! ». Avancer à un mètre du bureau, se mettre au repos, puis au garde à vous et saluer en annonçant « [Grade], [Nom], à vos ordres ! ». Ne prendre la parole que lorsqu'elle est donnée. À la sortie : garde à vous, salut, attendre « Rompez », effectuer un demi-tour à 180° et refermer la porte." },
        { title="Le Code du Soldat",
          body="Le Code du Soldat se décline en quatre parties. I — La conduite : droiture, discipline, loyauté, galanterie, perfectionnisme ; aucun juron ni familiarité, civils non hostiles intouchables, désertion punie de mort, ordres de manœuvre connus en anglais (Left/Right Face!, About Face!, Form the Line!, Tactical Column!, Disperse!, Regroup!). II — Le salut militaire : main à la tempe en criant « Sir ! », le gradé répond « At Ease! ». III — Le garde à vous : exécuté uniquement sur ordre (« ATTENTION! »), levé au « At ease! ». IV — Langage & comportement : vocabulaire clair, neutre et courtois, ne jamais interrompre ni bloquer un officier, se tenir à 5 pas et saluer pour demander la parole." },
      },
      steps={
        { label="Connaît la hiérarchie US Army et l'organisation du CCA (six spécialisations)", kind="check" },
        { label="Récite les 4 règles de sécurité de l'ISTC", kind="check" },
        { label="Exécute correctement les ordres serrés et de formation (garde à vous, repos, salut, quarts de tour, demi-tour droite)", kind="score" },
        { label="Réalise la présentation militaire en entrant dans un bureau (entrée, salut, prise de parole, sortie)", kind="score" },
        { label="Sait construire une défense de base pour protéger une zone dans les règles", kind="score" },
        { label="Connaît le Code du Soldat et porte la tenue réglementaire (combat / sortie)", kind="check" },
      },
      globals={ "Dextérité", "Réactivité", "Discipline", "Comportement", "Exemplarité" } },
    { id="obergrenadier", grade="Obergrenadier", side="axis", sub="Waffen-SS · Homme du rang", auto=true, report=true, formableBy="sturmmann",
      desc="Formation de base du Grenadier promu Obergrenadier : maîtriser les ordres serrés, connaître la hiérarchie et les fonctions de la Waffen-SS, et porter correctement les trois tenues réglementaires. À l'issue, le soldat s'intègre durablement dans l'armée via le Discord, un peloton et un vœu de carrière consignés dans le rapport de formation.",
      manual={
        { title="Ordres serrés — positions",
          body="Garde à vous : les bras le long du corps, les jambes serrées, le torse bombé, la tête haute. Repos : position détendue, les bras derrière le dos. Aucun ordre de manœuvre n'est effectué dans la position de repos." },
        { title="Ordres serrés — mouvements",
          body="À gauche, gauche ! : quart de tour sur la gauche. À droite, droite ! : quart de tour sur la droite. Demi-tour droite ! : demi-tour effectué par la droite. Attention : le demi-tour par la gauche est formellement interdit." },
        { title="Grades et fonctions de la Waffen-SS",
          body="L'armée se structure en six catégories. Hommes du rang, le gros de l'armée, subordonnés à la hiérarchie : Grenadier, Obergrenadier. Caporaux, qui aident à l'encadrement des hommes et à la cohésion : Sturmmann, Rottenführer. Sous-officiers subalternes, fer de lance et principale force de commandement sur le terrain : Unterscharführer, Scharführer. Sous-officiers supérieurs, aux responsabilités administratives et plus expérimentés : Oberscharführer, Hauptscharführer, Sturmscharführer. Officiers subalternes, corps encadrant encore un peu présent au front mais en arrière-ligne : Untersturmführer, Obersturmführer, Hauptsturmführer. Officiers supérieurs, haut commandement rarement vu et jamais sur le front : Sturmbannführer, Obersturmbannführer, Standartenführer, Oberführer." },
        { title="Tenue de combat et tenue de repos",
          body="Tenue de combat : ayez un casque ainsi que des cartouchières adaptées, obligatoires ; bien qu'il soit RP de porter un autre couvre-chef, attendez-vous à ce que la Feld vous retrouve vite un casque pour protéger votre tête. Vous avez plus ou moins de liberté sur le reste (bottes, manches, camouflage). Tenue de repos : vous vous allégez — troquez le casque pour un calot ou rien, posez cartouchières et paquetage, retirez le camouflage. Cette tenue reste assez libre suivant le contexte (formation, entraînement, casernement)." },
        { title="Tenue de cérémonie",
          body="Pour la cérémonie vous porterez une cravate et troquerez le casque pour un calot. Vous retirerez le camouflage, les cartouchières, le paquetage ainsi que les Y-straps, puis vous enfilerez des gants noirs. C'est la tenue où vous avez le moins de liberté : le but est d'obtenir une tenue formelle et la plus allégée possible." },
        { title="Progression à long terme",
          body="Discord : vous devez inviter les Grenadier formés en Obergrenadier sur le Discord afin qu'ils y demandent leur rôle. Affectation peloton : chaque Obergrenadier doit être affecté à un peloton, de préférence ensemble s'ils sont venus sur le serveur entre amis. Vœu : à la fin de sa formation, chaque Obergrenadier donne son objectif dans l'armée (rejoindre la Panzer, devenir sous-officier, etc.). Une fois la formation terminée, le formateur remet son rapport de formation dans le channel Formation du Discord." },
      },
      steps={
        { label="Exécute correctement les ordres serrés (garde à vous, repos, quarts de tour, demi-tour droite) et connaît l'interdit du demi-tour gauche", kind="score" },
        { label="Connaît la hiérarchie et les fonctions des six catégories de la Waffen-SS", kind="check" },
        { label="Connaît les trois tenues (combat, repos, cérémonie) et les porte correctement", kind="score" },
        { label="Progression accomplie : Discord rejoint, peloton assigné, vœu de carrière formulé", kind="check" },
      },
      globals={ "Dextérité", "Réactivité", "Discipline", "Comportement", "Présentation (tenue)" } },
    { id="sturmmann", grade="Sturmmann", side="axis", sub="Waffen-SS · Caporal (adjoint de chef d'escouade)", auto=false, formableBy="unterscharfuhrer",
      desc="Former le Sturmmann à sa fonction d'adjoint du chef d'escouade (Stellvertreter Gruppenführer). Il apprend à seconder l'Unterscharführer, à veiller à la bonne application de ses directives et à maintenir la cohésion de l'escouade en toutes circonstances. À l'issue, il est capable de décharger son chef et de tenir les hommes rassemblés, disciplinés et galvanisés.",
      manual={
        { title="Fonction d'adjoint au sein de l'escouade",
          body="Une escouade d'infanterie Waffen-SS classique est commandée par un chef d'escouade, le plus souvent un Unterscharführer. Ce chef d'escouade dispose auprès de lui d'un adjoint qui l'épaule dans la gestion de l'escouade : ce poste est tenu par le Sturmmann. On désigne cette fonction sous le terme de Stellvertreter Gruppenführer, l'adjoint du Gruppenführer (chef d'escouade). Le Sturmmann est donc le second de l'escouade et le premier relais de son chef." },
        { title="Délégation et application des directives",
          body="Le rôle de l'adjoint est d'assister le chef d'escouade et de veiller à la bonne application de ses directives. Le chef d'escouade est surchargé : la mission du Sturmmann est de lui retirer une part de cette charge de travail. Concrètement, il supervise l'exécution des ordres, par exemple lors des préparations de cérémonie, la mise en tenue des hommes ou la supervision des fortifications. Pour faire simple : le chef d'escouade donne les directives dans les grandes lignes, et l'adjoint s'assure de leur bonne application sur le terrain." },
        { title="Maintien de la cohésion",
          body="Il arrive que dans certaines situations les hommes soient dispersés ou perdus ; le Sturmmann doit alors être capable de donner les bonnes directives pour les reprendre en main. Sur base, en dehors des quartiers libres, les hommes doivent être en rang. Les escouades ne doivent jamais se disperser ni se dissoudre, et l'adjoint veille activement à empêcher cela. Le maintien de la cohésion est l'une de ses responsabilités premières." },
        { title="Motivation des hommes",
          body="Il fait partie des missions du Sturmmann de motiver les hommes. Ceux-ci doivent toujours être galvanisés et prêts à combattre. L'adjoint entretient ce moral au quotidien, en soutenant l'autorité de son chef d'escouade et en gardant les hommes soudés autour de leur mission." },
      },
      steps={
        { label="Comprend sa fonction d'adjoint (Stellvertreter Gruppenführer) et la structure de l'escouade", kind="check" },
        { label="Applique et fait appliquer les directives du chef d'escouade sur le terrain (tenue, fortifications, cérémonie)", kind="score" },
        { label="Maintient la cohésion : regroupe une escouade dispersée, fait respecter les rangs, empêche la dissolution", kind="score" },
        { label="Motive et galvanise les hommes, entretient le moral de l'escouade", kind="score" },
      },
      globals={ "Réactivité", "Discipline", "Comportement", "Commandement", "Cohésion" } },
    { id="unterscharfuhrer", grade="Unterscharführer", side="axis", sub="Waffen-SS · Sous-officier subalterne", auto=false, formableBy="oberscharfuhrer",
      desc="Former le futur chef d'escouade, fer de lance du commandement sur le terrain. À l'issue de la formation, l'Unterscharführer sait attribuer et gérer les spécialités de son escouade, placer ses hommes selon la situation tactique, coordonner l'action avec les autres régiments via son Funker, et incarner le maniérisme du sous-officier allemand (rigueur tranquille et exemplarité).",
      manual={
        { title="Gestion d'une escouade — attribution des spécialités",
          body="Quand vous attribuez les spécialités de votre escouade, certaines sont extrêmement importantes et doivent être pourvues avant toutes les autres, dans cet ordre : le Funker d'abord, car il assure la communication avec les autres escouades et régiments ; puis le Maschinengewehrschütze, pilier de la puissance de feu de l'escouade allemande ; enfin le Sturmtrupp, deuxième pilier, porteur des grenades. Les spécialités que vous distribuez peuvent ensuite varier selon la mission confiée à votre escouade par le commandement." },
        { title="Tactique et stratégies",
          body="Le placement de vos unités sur le terrain dépend de la situation et de leur armement : le Kar98k domine à longue distance, le MP40 à courte distance. Sachez reconnaître le bon moment pour une contre-attaque : après un assaut, le point ennemi est desservi et la contre-attaque devient propice. La défense de votre point doit être organisée en collaboration avec les autres régiments — par exemple la Panzer tient la route principale, la reconnaissance le champ, la 37e le bâtiment et le muret." },
        { title="Importance du Funker",
          body="Votre Funker est votre seul moyen de communication avec les autres escouades et régiments. Le négliger, c'est vous retrouver coupé de toutes les autres unités. Il doit donc rester constamment à votre portée." },
        { title="Coordination stratégique",
          body="La coordination de toute l'armée peut reposer sur vous : vous serez très probablement le commandant des forces sur Cavigny, chargé d'assurer la liaison entre la 37e et les autres régiments. Ne menez jamais aucun assaut sans avoir prévenu les régiments et établi un plan d'attaque au préalable. Attaquer sans reconnaissance, sans blindé et sans appui, c'est envoyer ses hommes à la mort." },
        { title="Cohésion au sein de l'escouade",
          body="Vous êtes un véritable chef pour vos hommes et il vous revient de les garder motivés. Un bon chef d'escouade reste proche de ses hommes et sait comprendre leur état d'esprit. Une escouade sans cohésion ni motivation se disperse et handicape gravement l'armée." },
        { title="Comportement d'un sous-officier",
          body="Le sous-officier allemand, quel que soit le corps d'armée, est un homme bien éduqué, au vocabulaire soutenu et courtois. Son autorité ne repose pas sur la peur mais sur une rigueur tranquille et une exemplarité constante. Il s'exprime avec mesure, d'une voix posée mais ferme — crier, c'est déjà perdre une part de son autorité ; pas de jurons ni de grossièretés, un reproche se fait avec précision et froideur, jamais avec colère. Il connaît ses subordonnés, corrige une faute sur le moment puis n'y revient plus, et ne rabaisse jamais pour asseoir son autorité. Premier levé, dernier couché, il partage les épreuves de ses hommes sans se plaindre : c'est cette cohérence entre parole et action, plus que le grade, qui fonde son autorité." },
      },
      steps={
        { label="Gestion d'escouade : attribue les spécialités dans le bon ordre (Funker > MG-Schütze > Sturmtrupp)", kind="check" },
        { label="Tactique : place ses unités selon l'armement et le terrain, contre-attaque au bon moment", kind="score" },
        { label="Coordination inter-régiment via le Funker (jamais d'assaut sans plan, reconnaissance et appui)", kind="score" },
        { label="Maintient la cohésion et la motivation de son escouade, reste proche de ses hommes", kind="score" },
        { label="Incarne le maniérisme du sous-officier : voix posée, aucun juron, reproche mesuré, exemplarité", kind="score" },
      },
      globals={ "Commandement", "Tactique", "Communication", "Discipline", "Comportement" } },
}
WW2_SB.GRADE_WIRE, WW2_SB.GRADE_BYID, WW2_SB.GRADE_INDEX = {}, {}, {}
for i, f in ipairs(WW2_SB.FORMATIONS_GRADE or {}) do
    WW2_SB.GRADE_WIRE[i] = f.id; WW2_SB.GRADE_BYID[f.id] = f; WW2_SB.GRADE_INDEX[f.id] = i
end

function WW2_SB.GradeResult(spec, stepScores, stepChecks, globalScores)
    local sum, n, allChecked, missing = 0, 0, true, {}   -- [C51] `missing` : cf. FormationResult
    for i, s in ipairs(spec.steps or {}) do
        if s.kind == "score" then sum = sum + math.Clamp(tonumber(stepScores and stepScores[i]) or 0, 0, 5); n = n + 1
        elseif s.kind == "check" and not (stepChecks and stepChecks[i]) then
            allChecked = false
            missing[#missing + 1] = s.label
        end
    end
    for i = 1, #(spec.globals or {}) do
        sum = sum + math.Clamp(tonumber(globalScores and globalScores[i]) or 0, 0, 5); n = n + 1
    end
    local avg = (n > 0) and math.Round(sum / n, 1) or 0
    return avg, allChecked, (avg >= WW2_SB.FORMATION_PASS), missing   -- [C65] cf. FormationResult
end

-- Joueur VISÉ par `ply` (cône tolérant) — partagé client+serveur pour le maintien-USE.
-- Plus permissif qu'un trace fin : on prend le joueur le mieux aligné dans le cône.
function WW2_SB.LookTarget(ply, maxDist, dotMin)
    if not IsValid(ply) then return nil end
    maxDist = maxDist or 220
    dotMin  = dotMin or 0.82     -- ~35° : cône large, facile a garder meme si la cible bouge
    local pos = ply:EyePos()
    local aim = ply:GetAimVector()
    local best, bestDot = nil, dotMin
    for _, t in ipairs(player.GetAll()) do
        if t ~= ply and IsValid(t) and t:Alive() then
            local to = t:WorldSpaceCenter() - pos
            if to:Length() <= maxDist then
                local dot = aim:Dot(to:GetNormalized())
                if dot > bestDot then best, bestDot = t, dot end
            end
        end
    end
    return best
end

----------------------------------------------------------------------
-- 2) DÉFINITION UNIQUE DES MÉDAILLES
-- [Médailles] Le catalogue WW2_SB.MEDALS est GÉNÉRÉ dans sh_medals_catalog.lua (chargé AVANT ce
-- fichier par le loader). Les images sont dans materials/ww2_soldbuch/medals/. Voir build_medals.py.

-- Index { id -> {side=, def=} } pour des recherches O(1).
WW2_SB.MEDAL_INDEX = {}
for side, list in pairs(WW2_SB.MEDALS) do
    for _, m in ipairs(list) do
        WW2_SB.MEDAL_INDEX[m.id] = {side = side, def = m}
    end
end

function WW2_SB.FindMedal(id)
    local e = WW2_SB.MEDAL_INDEX[id]
    if e then return e.def, e.side end
    return nil, nil
end

-- Migration : anciens noms anglais/allemands -> nouveaux id internes.
WW2_SB.LEGACY_NAME_TO_ID = {
    ["Medal of Honor"]="moh", ["Médaille d'Honneur"]="moh",
    ["Distinguished Service Cross"]="dsc", ["Croix du Service Distingué"]="dsc",
    ["Silver Star"]="silver_star",
    ["Bronze Star"]="bronze_star", ["Bronze Star Medal"]="bronze_star",
    ["Purple Heart"]="purple_heart",
    ["Good Conduct Medal"]="good_conduct", ["Army Good Conduct Medal"]="good_conduct",
    ["Médaille de Bonne Conduite"]="good_conduct",
    ["American Campaign Medal"]="american_campaign", ["Médaille de la Campagne Américaine"]="american_campaign",
    ["European-African-Middle Eastern Campaign Medal"]="eam_campaign",
    ["EAME Campaign Medal"]="eam_campaign", ["Médaille de Campagne Europe-Afrique-Moyen-Orient"]="eam_campaign",
    ["World War II Victory Medal"]="ww2_victory", ["Médaille de la Victoire 1939-45"]="ww2_victory",
    ["Army of Occupation Medal"]="occupation", ["Médaille d'Occupation"]="occupation",
    ["Combat Infantryman Badge"]="cib", ["Insigne du Combattant d'Infanterie"]="cib",
    ["Parachutist Badge"]="para", ["Brevet Parachutiste"]="para",
    ["Eisernes Kreuz II. Klasse"]="ek2", ["Croix de Fer 2e classe"]="ek2",
    ["Eisernes Kreuz I. Klasse"]="ek1", ["Croix de Fer 1re classe"]="ek1",
    ["Verwundetenabzeichen"]="wound_black", ["Verwundetenabzeichen in Schwarz"]="wound_black",
    ["Insigne des Blessés noir"]="wound_black",
    ["Verwundetenabzeichen in Silber"]="wound_silver", ["Insigne des Blessés argent"]="wound_silver",
    ["Fallschirmschützenabzeichen"]="fallschirm", ["Insigne de Parachutiste"]="fallschirm",
    ["Nahkampfspange"]="nahkampf_bronze", ["Nahkampfspange in Bronze"]="nahkampf_bronze",
    ["Agrafe de Combat Rapproché bronze"]="nahkampf_bronze",
    ["Infanterie-Sturmabzeichen"]="inf_silver", ["Insigne de Combat d'Infanterie argent"]="inf_silver",
    ["Panzerkampfabzeichen"]="panzer_silver", ["Ritterkreuz des Eisernen Kreuzes"]="ritterkreuz",
    ["Ostmedaille"]="ostmedaille", ["Médaille du Front de l'Est 1941-42"]="ostmedaille",
    ["Kriegsverdienstkreuz"]="kvm2", ["Croix du Mérite de Guerre 2e classe"]="kvm2",
}

----------------------------------------------------------------------
-- 3) HELPERS DE TEXTE PARTAGÉS
----------------------------------------------------------------------
function WW2_SB.Trim(s) return string.Trim(tostring(s or "")) end

function WW2_SB.Clean(v, empty)
    v = tostring(v or "")
    v = string.Replace(v, "table:", "")
    v = WW2_SB.Trim(v)
    if v == "" then return empty or "" end
    return v
end

-- string.upper() de GMod ne gère pas les accents (é -> é). On mappe à la main
-- les minuscules accentuées françaises/allemandes avant la mise en majuscule.
local ACCENT_UP = {
    ["à"]="À",["â"]="Â",["ä"]="Ä",["á"]="Á",["ã"]="Ã",
    ["é"]="É",["è"]="È",["ê"]="Ê",["ë"]="Ë",
    ["î"]="Î",["ï"]="Ï",["í"]="Í",
    ["ô"]="Ô",["ö"]="Ö",["ó"]="Ó",["õ"]="Õ",
    ["ù"]="Ù",["û"]="Û",["ü"]="Ü",["ú"]="Ú",
    ["ç"]="Ç",["ñ"]="Ñ",["ß"]="SS",["œ"]="Œ",["æ"]="Æ",
}
function WW2_SB.Upper(s)
    s = tostring(s or "")
    -- Remplace d'abord les caractères accentués (UTF-8, 2 octets) par leur version majuscule.
    s = string.gsub(s, "[%z\1-\127\194-\244][\128-\191]*", function(ch)
        return ACCENT_UP[ch] or ch
    end)
    return string.upper(s)
end

