-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_pupilles.lua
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

--
--  LES PUPILLES, VUES PAR L'HÔPITAL
--
--  Ce fichier est la SEULE liste des pupilles greffables du serveur. Il ne
--  décide de rien : il traduit. D'un côté les identifiants du jeu (des
--  sub-jutsus, plus une colonne à part pour le Mangekyô), de l'autre ce dont
--  le bloc opératoire a besoin — un nom lisible sur un bocal, et la texture
--  d'œil qui va avec.
--
--  POURQUOI UNE LISTE À PART, ET PAS UNE LECTURE DE `SUB_JUTSU_TREE`.
--  L'arbre des sub-jutsus porte bien `category = "Dojutsu"`, et on pourrait le
--  filtrer. On ne le fait pas pour deux raisons : les six Mangekyô y sont
--  encore listés alors qu'ils ne se possèdent PLUS comme sub-jutsu (ils sont
--  devenus la colonne `ark_ms` du personnage), et l'arbre ne dit rien des
--  textures d'œil, qui vivent dans une troisième table encore
--  (`ARK_OcularOverrides`, côté client). Trois sources qui ne se recoupent pas :
--  le seul endroit honnête pour les réconcilier est ici, à la main, et visible.
--
--  DEUX TEXTURES PAR PUPILLE, ET C'EST VOULU.
--    · `actif`      — ce que `ARK_OcularOverrides` pose quand le porteur ACTIVE
--                     sa pupille. On ne s'en sert pas pour greffer : cette
--                     table-là est cliente et se déclenche sur un NWBool.
--    · `cosmetique` — l'œil AU REPOS, celui qu'on écrit dans
--                     `ark_eye_submat_left/right`. Il DOIT appartenir à
--                     `ARK_CHAR_WHITELIST.EYE_SUBMATS`, sinon la fiche est
--                     refusée à la sauvegarde et le joueur récupère un œil par
--                     défaut au prochain chargement.
--
--  Greffer fait les deux : on donne le sub-jutsu (donc l'activation marche et
--  se voit), et on pose l'œil cosmétique (donc ça se voit AUSSI au repos). Un
--  greffé dont l'œil ne change qu'en combat n'aurait rien d'un greffé.

ARK_PUPILLES = ARK_PUPILLES or {}

--- L'œil mort, celui d'une orbite vidée. Déjà utilisé par la mutilation
--- `oeil_creve` : on reprend le même, pour qu'un œil prélevé et un œil crevé se
--- ressemblent — ce qui est le cas, vu de l'extérieur.
ARK_PUPILLES.OEIL_VIDE = "models/ark_characters/ark_eyecolor/ark_autre/ark_oeil_creve"

--- L'œil ordinaire qu'on rend quand on n'a rien de mieux : la fiche du
--- personnage a été perdue, ou la pupille greffée n'a pas de cosmétique.
ARK_PUPILLES.OEIL_DEFAUT = "models/ark_characters/ark_eyecolor/ark_marron1"

--- Les pupilles qui se prélèvent et se greffent.
---
--- La clé est l'identifiant du SUB-JUTSU : c'est lui qu'on retire au donneur et
--- qu'on donne au receveur. Le Mangekyô n'est pas là — il vit dans
--- `ARK_PUPILLES.MS` plus bas, parce qu'il ne s'attribue pas de la même façon.
ARK_PUPILLES.Liste = {
    sub_sharingan = {
        nom        = "Sharingan",
        icone      = "ark_items/medical/pupilles/sharingan",
        -- Trois niveaux : la texture active suit `SharinganActiveLevel`.
        actif      = "models/ark_characters/ark_uchiha/ark_sharingan_1",
        cosmetique = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_tomoe3",
        flag       = "SharinganActive",
    },
    sub_byakugan = {
        nom        = "Byakugan",
        icone      = "ark_items/medical/pupilles/byakugan",
        actif      = "models/ark_characters/ark_hyuga/ark_hyuga",
        cosmetique = "models/ark_characters/ark_eyecolor/ark_autre/ark_byakugan-1",
        flag       = "Hyuga_ByakuganActive",
    },
    sub_tenseigan = {
        nom        = "Tenseigan",
        icone      = "ark_items/medical/pupilles/tenseigan",
        -- Il a sa propre texture depuis qu'elle existe. Elle doit rester listée
        -- AVANT le Byakugan dans `ARK_OcularOverrides` : le handler lève
        -- `Hyuga_ByakuganActive` en même temps que son propre drapeau, et la
        -- boucle d'override s'arrête au premier drapeau trouvé.
        actif      = "models/ark_characters/ark_tenseigan/ark_tenseigan",
        -- AU REPOS, l'œil reste celui du Byakugan : le Tenseigan en est
        -- l'évolution et ne se distingue qu'une fois ouvert. Celui-là est dans
        -- `ARK_CHAR_WHITELIST.EYE_SUBMATS`, ce que la texture d'activation n'a
        -- pas besoin d'être — elle ne passe jamais par la fiche.
        cosmetique = "models/ark_characters/ark_eyecolor/ark_autre/ark_byakugan-1",
        flag       = "Ark_TenseiganActive",
    },
    sub_ketsuryugan = {
        nom        = "Ketsuryûgan",
        icone      = "ark_items/medical/pupilles/ketsuryugan",
        actif      = "models/ark_characters/ark_chinoike/ark_chinoike",
        cosmetique = "models/ark_characters/ark_eyecolor/ark_autre/ark_chinoike",
        flag       = "KetsuryuganActive",
    },
    sub_kirisogan = {
        nom        = "Kirisôgan",
        icone      = "ark_items/medical/pupilles/kirisogan",
        actif      = "models/ark_characters/ark_karatachi/ark_kirisogan",
        cosmetique = "models/ark_characters/ark_karatachi/ark_kirisogan",
        flag       = "KirisoganActive",
    },
    sub_soryugan = {
        nom        = "Pupilles Mûgen",
        icone      = "ark_items/medical/pupilles/mugen",
        actif      = "models/ark_characters/ark_mugen/ark_mugen",
        cosmetique = "models/ark_characters/ark_eyecolor/ark_autre/ark_marque maudite",
        flag       = "MugenPupilsActive",
    },
    sub_pupille_kibutsuji = {
        nom        = "Pupille Kibutsuji",
        icone      = "ark_items/medical/pupilles/kibutsuji",
        actif      = "ark_tomoe/ark_tomoe",
        cosmetique = "models/ark_characters/ark_eyecolor/ark_uchiha/ark_tomoe1",
        flag       = "KibutsujiPupilleActive",
    },
    sub_pupille_izuno = {
        nom        = "Pupilles Izuno",
        icone      = "ark_items/medical/pupilles/izuno",
        actif      = "models/ark_characters/ark_clan/izuno/pupilles",
        cosmetique = "models/ark_characters/ark_clan/izuno/pupilles",
        flag       = "IzunoPupillesActive",
    },
    sub_taiyogan = {
        nom        = "Taiyōgan",
        icone      = "ark_sub_hd/sub_taiyogan",
        actif      = "models/ark_characters/ark_soleil/ark_soleil_1",
        cosmetique = "models/ark_characters/ark_soleil/ark_soleil_1",
        flag       = "Ark_TaiyoganActive",
    },
}

--- Yeux du Renouveau (clan Suiko) : greffables seulement une fois le clan ouvert
--- (ARK_SUIKO.MODE 2, !sh_ark_suiko.lua, charge avant ce fichier). En mode dev,
--- les joueurs n'ont pas encore la texture de l'iris.
if ARK_SUIKO and (ARK_SUIKO.MODE or 0) >= 2 then
    ARK_PUPILLES.Liste.sub_suiko_yeux = {
        nom        = "Yeux du Renouveau",
        icone      = "ark_sub_hd/sub_suiko_yeux",
        actif      = "models/ark_characters/ark_suiko/ark_suiko_1",
        cosmetique = "models/ark_characters/ark_suiko/ark_suiko_1",
        flag       = "Ark_SuikoYeuxActive",
    }
end

--- LE MANGEKYÔ EST À PART, ET IL FAUT LE SAVOIR.
---
--- Depuis la refonte « pupille unique » il n'est plus un sub-jutsu qu'on
--- possède : c'est la colonne `ark_characters.ark_ms`, répliquée en NWString
--- `Ark_MS`. Le retirer, c'est vider cette colonne ; le greffer, c'est l'écrire.
--- Les six entrées `sub_mangekyo_sharingan_*` qui traînent encore dans l'arbre
--- des sub-jutsus sont `hidden + admin_only` et ne servent plus qu'aux handlers.
---
--- Un Mangekyô prélevé rend un bocal qui dit lequel : « Œil de X — MS Itachi ».
ARK_PUPILLES.MS = {
    itachi = "MS Itachi",
    shisui = "MS Shisui",
    sasuke = "MS Sasuke",
    madara = "MS Madara",
    obito  = "MS Obito",
    sarada = "MS Sarada",
}

--- Le nom lisible d'une pupille, quelle que soit sa nature.
---
--- `cle` est soit un identifiant de sub-jutsu, soit `ms:<variante>` pour un
--- Mangekyô. Rend nil si la clé ne désigne aucune pupille connue — ce qui doit
--- refuser la greffe plutôt que poser un œil au hasard.
function ARK_PUPILLES.Nom(cle)
    if not isstring(cle) or cle == "" then return nil end

    local ms = string.match(cle, "^ms:(%w+)$")
    if ms then return ARK_PUPILLES.MS[ms] end

    local p = ARK_PUPILLES.Liste[cle]
    return p and p.nom or nil
end

--- La texture d'œil AU REPOS d'une pupille. Repli sur l'œil par défaut : mieux
--- vaut un œil banal qu'un submatériau refusé par la liste blanche, qui laisse
--- une orbite noire.
function ARK_PUPILLES.Cosmetique(cle)
    if not isstring(cle) then return ARK_PUPILLES.OEIL_DEFAUT end

    if string.match(cle, "^ms:") then
        -- Le Mangekyô n'a pas de cosmétique dédié dans la liste blanche : au
        -- repos, un porteur de MS a l'œil du Sharingan.
        return ARK_PUPILLES.Liste.sub_sharingan.cosmetique
    end

    local p = ARK_PUPILLES.Liste[cle]
    return (p and p.cosmetique) or ARK_PUPILLES.OEIL_DEFAUT
end

--- Illustration PROVISOIRE d'un bocal sans la sienne : oeil normal (aucune
--- pupille enregistree) ou pupille pas encore dessinee. Slayn, 09/10/2026 :
--- le Tenseigan en attendant l'illustration de l'oeil normal ; sans elle, ces
--- bocaux gardaient l'icone generique et l'on ne voyait pas la difference.
ARK_PUPILLES.ICONE_PAR_DEFAUT = "ark_items/medical/pupilles/tenseigan"

--- Illustration du bocal, partagee par le sac, les coffres et le rendu au sol.
--- Les Mangekyo connus utilisent le Sharingan faute d'illustration dediee.
function ARK_PUPILLES.Icone(cle)
    local defaut = ARK_PUPILLES.ICONE_PAR_DEFAUT
    if not isstring(cle) then return defaut end
    -- Les bocaux recents conservent plusieurs pupilles et leurs niveaux.
    if ARK_PUPILLES.Lire and ARK_PUPILLES.Principale then
        cle = ARK_PUPILLES.Principale(ARK_PUPILLES.Lire(cle))
        if not cle then return defaut end
    end
    local ms = string.match(cle, "^ms:(%w+)$")
    if ms and ARK_PUPILLES.MS[ms] then
        return ARK_PUPILLES.Liste.sub_sharingan.icone
    end
    local p = ARK_PUPILLES.Liste[cle]
    return p and p.icone or defaut
end

--- Est-ce une clé de pupille valable ?
function ARK_PUPILLES.Existe(cle)
    return ARK_PUPILLES.Nom(cle) ~= nil
end

-- ── LE CONTENU D'UN ŒIL ─────────────────────────────────────────────────────
--
--  Un œil porte ZÉRO, UNE OU PLUSIEURS pupilles. Un Uchiha à Mangekyô a dans le
--  même globe son Sharingan et son Mangekyô ; un Hyûga éveillé, son Byakugan et
--  son Tenseigan. Zéro, c'est un œil ordinaire : il se prélève et se greffe
--  aussi, et c'est lui qui rend la vue à une orbite qu'on a vidée.
--
--  FORME ÉCRITE (bocal, base) : les clés triées, jointes par « + », chacune
--  suivie de son niveau quand il dépasse 1 — « ms:itachi+sub_sharingan@3 ».
--  Une chaîne vide est un œil ordinaire. Les bocaux d'avant cette version ne
--  portaient qu'une clé nue : elle se relit telle quelle, au niveau 1.
--
--  FORME VIVE : une table { [cle] = niveau }.

ARK_PUPILLES.NIVEAU_MAX  = 10
--- La colonne `pupille` des bocaux. Un œil qui porterait toutes les pupilles du
--- serveur à la fois tient encore dedans.
ARK_PUPILLES.CONTENU_MAX = 224

--- L'ordre dans lequel un œil se nomme et choisit sa texture au repos : la
--- pupille la plus évoluée d'abord (le Tenseigan avant le Byakugan dont il
--- sort). Le Mangekyô passe avant tout, voir `Principale`.
ARK_PUPILLES.Ordre = {
    "sub_sharingan", "sub_tenseigan", "sub_byakugan", "sub_ketsuryugan",
    "sub_kirisogan", "sub_soryugan", "sub_pupille_kibutsuji", "sub_pupille_izuno", "sub_taiyogan",
}
if ARK_PUPILLES.Liste.sub_suiko_yeux then table.insert(ARK_PUPILLES.Ordre, "sub_suiko_yeux") end

local function EstMS(cle) return string.sub(cle, 1, 3) == "ms:" end

--- Lit un contenu écrit. Rend la table, ou nil si un morceau est illisible ou
--- désigne une pupille inconnue : un bocal douteux ne se greffe pas, plutôt
--- que de donner la moitié de ce qu'il annonce.
function ARK_PUPILLES.Lire(s)
    if s == nil or s == "" then return {} end
    if not isstring(s) or #s > ARK_PUPILLES.CONTENU_MAX then return nil end
    local t = {}
    for morceau in string.gmatch(s, "[^+]+") do
        local cle, niv = string.match(morceau, "^([%w_:]+)@(%d+)$")
        if not cle then cle, niv = morceau, "1" end
        niv = tonumber(niv)
        if not ARK_PUPILLES.Existe(cle) or not niv or niv < 1 then return nil end
        t[cle] = math.min(math.floor(niv), ARK_PUPILLES.NIVEAU_MAX)
    end
    return t
end

--- Écrit un contenu. Clés TRIÉES : un même œil s'écrit toujours pareil, et
--- c'est sur cette chaîne qu'on compare ce que le patient a accepté avec ce
--- qu'on s'apprête à faire.
function ARK_PUPILLES.Ecrire(t)
    local cles = {}
    for cle in pairs(t or {}) do cles[#cles + 1] = cle end
    table.sort(cles)
    for i, cle in ipairs(cles) do
        local niv = tonumber(t[cle]) or 1
        cles[i] = (niv > 1) and (cle .. "@" .. math.floor(niv)) or cle
    end
    return table.concat(cles, "+")
end

--- La pupille qui donne son visage à l'œil : le Mangekyô s'il y en a un, sinon
--- la première de `Ordre`. nil pour un œil ordinaire.
function ARK_PUPILLES.Principale(t)
    if not t then return nil end
    for cle in pairs(t) do
        if EstMS(cle) then return cle end
    end
    for _, cle in ipairs(ARK_PUPILLES.Ordre) do
        if t[cle] then return cle end
    end
    return nil
end

--- Ce qu'on lit sur l'étiquette : « MS Itachi + Sharingan (niv. 3) », ou
--- « oeil ordinaire ».
function ARK_PUPILLES.NomContenu(t)
    if not t or next(t) == nil then return "oeil ordinaire" end
    local morceaux = {}
    local function Ajouter(cle)
        local nom = ARK_PUPILLES.Nom(cle) or cle
        local niv = tonumber(t[cle]) or 1
        morceaux[#morceaux + 1] = (niv > 1) and (nom .. " (niv. " .. niv .. ")") or nom
    end
    local ms = ARK_PUPILLES.Principale(t)
    if ms and EstMS(ms) then Ajouter(ms) end
    for _, cle in ipairs(ARK_PUPILLES.Ordre) do
        if t[cle] then Ajouter(cle) end
    end
    return table.concat(morceaux, " + ")
end

--- La texture au repos d'un œil entier : celle de sa pupille principale, ou
--- l'œil ordinaire.
function ARK_PUPILLES.CosmetiqueContenu(t)
    local p = ARK_PUPILLES.Principale(t)
    return p and ARK_PUPILLES.Cosmetique(p) or ARK_PUPILLES.OEIL_DEFAUT
end

--- La difficulté du geste, de 1 à 3. Un œil ordinaire se manipule sans
--- précaution particulière ; une pupille est un organe de chakra ; un Mangekyô,
--- un Tenseigan ou un œil qui en porte plusieurs se travaillent au millimètre.
function ARK_PUPILLES.Difficulte(t)
    if not t or next(t) == nil then return 1 end
    local n = 0
    for cle in pairs(t) do
        n = n + 1
        if EstMS(cle) or cle == "sub_tenseigan" then return 3 end
    end
    return (n >= 2) and 3 or 2
end

-- ── LE TEMPO DE LA CHIRURGIE OCULAIRE ───────────────────────────────────────
--
--  Le minijeu (cl_medical_oeil_chirurgie.lua) se joue avec ces chiffres, et le
--  serveur en déduit le temps qu'un geste parfait prend au minimum : une
--  réussite rendue plus vite n'a pas été jouée. UNE seule table pour les deux,
--  sinon un réglage changé d'un côté ferait refuser des gestes honnêtes.
--  Les tableaux à trois cases se lisent par difficulté (1 à 3).
ARK_PUPILLES.Tempo = {
    transition    = 1.1,      -- pause entre deux temps opératoires (s)
    -- ÉNUCLÉATION
    piqures       = 4,        -- points d'anesthésie
    dose          = 1.5,      -- secondes pour vider une seringue
    dose_min      = 0.85,     -- on relâche à partir de cette fraction...
    dose_max      = 1.12,     -- ...et avant celle-ci (surdosage)
    incision_vmax = 3.0,      -- rad/s comptés au plus le long du limbe
    muscles       = 6,        -- 4 droits, 2 obliques
    muscle_min    = 0.35,     -- entre le crochet et la section (s)
    noeuds        = { 0, 6, 8 },          -- canaux de chakra (pupilles seulement)
    pulsation     = { 0.95, 0.80, 0.66 }, -- d'un nœud au suivant (s)
    fenetre       = { 0.16, 0.14, 0.11 }, -- tolérance au passage du flux (s)
    fibres        = 3,        -- fibres du nerf optique
    battement_min = 0.40,     -- la période cardiaque la plus courte (s)
    main_v        = 520,      -- vitesse de la main chargée, en px/s à 1080p
    trajet_min    = 0.6,      -- l'œil jusqu'au bocal, au plus vite (s)
    -- GREFFE
    saignements   = { 4, 5, 7 },
    cauter        = 0.8,      -- tenue du cautère sur un saignement (s)
    orient_tenir  = 1.2,      -- œil aligné et immobile (s)
    sutures       = 6,
    suture_min    = 0.3,      -- un point tiré plus vite casse le fil (s)
    eveil         = { 3.5, 4.5, 5.5 },    -- regard tenu sur la lumière (s)
}

--- Le temps minimal d'un geste parfait, transitions comprises, pour les
--- réglages que le serveur envoie au minijeu (`mode`, `diff`, `chakra`).
function ARK_PUPILLES.DureeMini(c)
    local T = ARK_PUPILLES.Tempo
    c = istable(c) and c or {}
    local diff = math.Clamp(math.floor(tonumber(c.diff) or 2), 1, 3)
    local noeuds = (c.chakra == true) and T.noeuds[diff] or 0
    local chakra = (noeuds > 0) and (noeuds * T.pulsation[diff] - T.fenetre[diff]) or 0
    local t
    if c.mode == "greffe" then
        t = T.saignements[diff] * T.cauter + T.trajet_min + T.orient_tenir
            + T.fibres * T.battement_min + chakra
            + T.sutures * T.suture_min + T.eveil[diff]
    else
        t = T.piqures * T.dose * T.dose_min + (2 * math.pi) / T.incision_vmax
            + T.muscles * T.muscle_min + chakra
            + T.fibres * T.battement_min + T.trajet_min
    end
    local temps = (noeuds > 0) and 6 or 5
    return t + (temps - 1) * T.transition
end

if not SERVER then return end

--- Les pupilles de ce personnage et leur niveau : { [cle] = niveau }. Même
--- lecture que `Possedees` ; le Mangekyô est un palier fixe, il vaut 1.
function ARK_PUPILLES.Niveaux(ply)
    local out = {}
    for _, cle in ipairs(ARK_PUPILLES.Possedees(ply)) do
        out[cle] = EstMS(cle) and 1
            or math.max(1, math.floor(tonumber(ARK_GetSubJutsuLevel(ply, cle)) or 1))
    end
    return out
end

--- CE QUE CE PERSONNAGE A DANS LES YEUX, à cet instant.
---
--- Rend une liste de clés, dans l'ordre où on les proposera au chirurgien. On
--- lit la POSSESSION (une ligne dans `ark_sub_jutsu`), pas l'équipement ni
--- l'activation : on prélève un œil, pas un sort en cours.
---
--- Le Mangekyô arrive en tête quand il est là : c'est la pièce rare, et un
--- chirurgien qui ouvre une orbite d'Uchiha cherche celle-là.
function ARK_PUPILLES.Possedees(ply)
    local out = {}
    if not IsValid(ply) then return out end
    -- personnage d'equilibrage : ses pupilles d'essai ne se prelevent, ne se copient ni ne se transmettent
    if ply.ArkEq_Perso then return out end

    local ms = ply:GetNWString("Ark_MS", "")
    if ms ~= "" and ARK_PUPILLES.MS[ms] then
        out[#out + 1] = "ms:" .. ms
    end

    -- `ARK_GetSubJutsuLevel` est la lecture officielle : elle regarde le cache
    -- du joueur, pas la base. Un personnage dont les sub-jutsus ne sont pas
    -- encore chargés rend donc zéro partout — et c'est bien ce qu'on veut, un
    -- prélèvement à l'aveugle sur une fiche non chargée serait pire.
    if ARK_GetSubJutsuLevel then
        for cle in pairs(ARK_PUPILLES.Liste) do
            if (ARK_GetSubJutsuLevel(ply, cle) or 0) > 0 then
                out[#out + 1] = cle
            end
        end
    end

    table.sort(out)
    return out
end

