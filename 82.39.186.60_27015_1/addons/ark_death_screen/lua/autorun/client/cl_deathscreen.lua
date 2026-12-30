-- oink.industries
-- lua source: addons/ark_death_screen/lua/autorun/client/cl_deathscreen.lua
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
--  ÉCRAN DE MORT + RÉCAPITULATIF DE LA BATAILLE
--
--  La scène d'origine : « Vous avez été vaincu par X », la victime qui pleure
--  à gauche, le tueur qui se réjouit à droite, le sablier en bas. Le
--  récapitulatif s'y inscrit sans fenêtre ni carte : texte, icônes et filets
--  posés sur le fond, lisibles grâce à des dégradés sombres.
--    · sous la victime : ce qu'elle a encaissé pendant la bataille ;
--    · sous le tueur   : le coup fatal, sa chance de critique, son équipement ;
--    · au centre       : qui a frappé, avec quoi, et la frise de la bataille.
--
--  Deux messages du serveur, dans cet ordre et dans le même tick :
--    ArkDeathScreen  — l'échéance de réapparition et le nom du tueur
--    ArkDeathRecap   — la bataille (sv_recap_mort.lua) ; aussi envoyé seul
--                      quand on tombe en terrain d'entraînement
--
--  Toute la mise en page est calculée UNE fois, à la réception (et si la
--  résolution change) : une liste d'ordres de dessin que la frame se contente
--  de rejouer. Aucune table, couleur, chaîne ou mesure de texte dans le
--  chemin de rendu (OPTIMISATION.md §2).
-- ============================================================================

local RNDX = include("rndx.lua")

-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin.
local CHEMINS_PARESSEUX = {
    mat_fond = { "fond.png", "smooth noclamp" },
    mat_logo = { "logo.png", "smooth noclamp" },
    mat_sablier = { "sablier.png", "smooth noclamp" },
}
local MATS_PARESSEUX = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_PARESSEUX[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })
-- dégradés du jeu de base : -u opaque en haut, -d en bas, -l à gauche, -r à droite
local mat_grad_u = Material("vgui/gradient-u")
local mat_grad_d = Material("vgui/gradient-d")
local mat_grad_l = Material("vgui/gradient-l")
local mat_grad_r = Material("vgui/gradient-r")

local function S(v) return math.floor(v * ScrH() / 1080 + 0.5) end

-- ── Polices ─────────────────────────────────────────────────────────────────
local F_TITRE   = "ArkDeathScreen.Title"
local F_PAR     = "ArkDeathScreen.Timer"
local F_TIMER_S = "ArkDeathScreen.TimerSmall"
local F_GRAND   = "ArkDeathScreen.Big"
local F_CORPSB  = "ArkDeathScreen.BodyB"
local F_CORPS   = "ArkDeathScreen.Body"
local F_PETIT   = "ArkDeathScreen.Small"
local F_LABEL   = "ArkDeathScreen.Label"

local L   -- mise en page courante (déclarée ici : les polices l'invalident)

-- Titre, « par X » et sablier : la police de l'écran d'origine. Le texte du
-- récapitulatif : celles de la charte (Poppins, Chakra Petch pour le chiffre),
-- déjà chargées par le serveur et lisibles en petit.
local function CreerPolices()
    local function P(nom, famille, taille, poids)
        surface.CreateFont(nom, { font = famille, size = S(taille), weight = poids, antialias = true, extended = true })
    end
    P(F_TITRE, "League Spartan", 40, 900)
    P(F_PAR, "League Spartan", 32, 500)
    P(F_TIMER_S, "League Spartan", 26, 500)
    P(F_GRAND, "Chakra Petch", 66, 600)
    P(F_CORPSB, "Poppins", 25, 700)
    P(F_CORPS, "Poppins", 22, 500)
    P(F_PETIT, "Poppins", 21, 500)
    P(F_LABEL, "Poppins", 18, 700)
end
CreerPolices()
hook.Add("OnScreenSizeChanged", "ArkDeathScreen.Polices", function()
    CreerPolices()
    L = nil
end)

-- ── Couleurs ────────────────────────────────────────────────────────────────
local COL = {
    WHITE = Color(255, 255, 255), BLACK = Color(0, 0, 0),
    BLUE = Color(0, 107, 255),          -- l'accent de l'écran d'origine
    BLUE_TXT = Color(64, 146, 255),     -- le même, lisible en petit sur fond sombre
    GOLD = Color(236, 176, 80), RED = Color(232, 88, 88), GREEN = Color(76, 189, 118),
    DIM = Color(170, 180, 196),
}

-- Nature d'une source et famille de dégâts : mêmes codes que sv_recap_mort.lua.
local SRC = { JUTSU = 1, ARME = 2, MELEE = 3, DOT = 4, SOI = 5, PNJ = 6, CHUTE = 7, AUTRE = 8 }
local FAM_COL = {
    Color(92, 160, 255),   -- jutsu
    Color(240, 164, 80),   -- physique
    Color(184, 126, 244),  -- sur la durée
    Color(172, 178, 192),  -- autre
}
local FAM_NOM = { "Jutsu", "Physique", "Sur la durée", "Autre" }

local TA_L, TA_C, TA_R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT

-- ── État ────────────────────────────────────────────────────────────────────
local respawnTime, killerName = 0, ""
local active, alpha = false, 0
local deathPos = Vector(0, 0, 0)
local rec            -- dernier récapitulatif reçu (gardé pour ark_recap)
local vue = 0        -- récapitulatif affiché en vie (entraînement, ark_recap) : échéance
local vueDepuis, vueRelache = 0, false   -- fermeture au clic : un NOUVEL appui
-- Résultat et prochaine échéance du tour des joueurs (voir ScanKusamaru).
local kusamaruNearby, kusamaruNextScan = false, 0

-- ── Les deux personnages (modèles 3D animés, comme à l'origine) ────────────
local SEQ_VICTIME = "arkaia_lobby_etc_emotion_cry_type01_loop"
local SEQ_TUEUR   = "lobby_etc_emotion_happy_type01_loop"
local victime = { ent = nil, voulu = nil }
local tueur   = { ent = nil, voulu = nil }

-- TUEUR MASQUE = SILHOUETTE NOIRE (16/12/2026). Le portrait est monte depuis la fiche, tete nue : la victime voyait en
-- grand le visage de celui qui s'etait masque pour la tuer, alors que son nom restait cache. L'etat est fige a la mort :
-- ôter son masque pendant que la victime regarde encore ne le demasque pas.
local MAT_OMBRE = Material("models/debug/debugwhite")
local function FigerMasque(ent)
    tueur.masque = IsValid(ent) and ent:IsPlayer() and ARK_EstMasque ~= nil and ARK_EstMasque(ent) == true
end

local function ApplyHeadVisuals(body, headEnt, data, owner)
    if not IsValid(headEnt) or not data then return end

    -- Une seule porte pour habiller une tete : coiffure, bandeau, cheveux, yeux
    -- (pupilles speciales du porteur puis iris regle), cicatrices et teinte de
    -- peau. L'ecran de mort se contente de decrire la fiche.
    ARK_HabillerTete(headEnt, body, {
        subMats = data.subMats,
        -- La couleur de peau a porte deux noms de champ : on lit les deux,
        -- sinon les anciennes fiches ressortent blanches.
        skin    = data.skin or data.ark_skin_color,
        flexes  = data.flex,
        -- Sans valeur, c'est le bodygroup 0, la tete nue.
        hairBG  = tonumber(data.hairBG) or 0,
        owner   = owner,
    })

    -- Les bodygroups libres de la fiche ne sont pas du ressort de la fonction
    -- commune, qui ne connait que la coiffure : ils restent ici.
    if data.bodygroups then
        for k, v in pairs(data.bodygroups) do
            if isnumber(k) then headEnt:SetBodygroup(k, v)
            elseif isstring(k) then
                local id = headEnt:FindBodygroupByName(k)
                if id and id >= 0 then headEnt:SetBodygroup(id, v) end
            end
        end
    end
end

local function CreateDeathModel(ply, seqName)
    if not IsValid(ply) then return end
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]

    local body = ClientsideModel("models/Humans/Group01/male_07.mdl", RENDERGROUP_OPAQUE)
    if not IsValid(body) then return end
    body:SetNoDraw(true)

    local head
    if data and data.body and data.head then
        body:SetModel(data.body)
        head = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
        if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(head) then
            head:SetNoDraw(true)
            head:SetParent(body)
            head:AddEffects(EF_BONEMERGE)
            -- `ply` est un vrai joueur : ses pupilles speciales priment sur
            -- l'iris de la fiche, et c'est lui qui porte les peaux de transformation.
            ApplyHeadVisuals(body, head, data, ply)
        end
    else
        body:SetModel(ply:GetModel())
        ARK_ApplyBodySkinColor(body, ply:GetPlayerColor())
    end

    -- Les deux jeux de noms de séquences existent (avec ou sans arkaia_).
    local seq = seqName and body:LookupSequence(seqName) or -1
    if seq == -1 and seqName then
        local autre = seqName:find("^arkaia_") and seqName:sub(8) or ("arkaia_" .. seqName)
        seq = body:LookupSequence(autre)
    end
    if seq == -1 then seq = body:LookupSequence("idle_all_01") end
    if seq == -1 then seq = body:LookupSequence("walk_all") end
    if seq >= 0 then
        body:ResetSequence(seq)
        body:SetCycle(0)
    end

    return body, head
end

local function Nettoyer(p)
    if IsValid(p.body) then p.body:Remove() end
    if IsValid(p.head) then p.head:Remove() end
    p.body, p.head, p.ent = nil, nil, nil
end

local function CleanUpModels()
    Nettoyer(victime)
    Nettoyer(tueur)
end

-- Un seul essai par entité voulue : un modèle qui ne se crée pas ne doit pas
-- être recréé à chaque frame.
local function Assurer(p, seq)
    if p.ent == p.voulu then return end
    Nettoyer(p)
    p.ent = p.voulu
    if IsValid(p.voulu) and p.voulu:IsPlayer() then
        p.body, p.head = CreateDeathModel(p.voulu, seq)
    end
end

-- La caméra d'un portrait ne dépend que de son angle (deux valeurs fixes) :
-- position et orientation calculées une fois par angle.
local CAM_DIST, CAM_PITCH = 95, 5
local CAM_TARGET = Vector(0, 0, 36)
local camCache = {}
local function GetPortraitCam(angOffset)
    local c = camCache[angOffset]
    if c then return c.pos, c.ang end
    local forward = Angle(0, 180 + angOffset, 0):Forward()
    local camPos = CAM_TARGET - forward * CAM_DIST
    camPos.z = camPos.z + CAM_PITCH
    c = { pos = camPos, ang = (CAM_TARGET - camPos):Angle() }
    camCache[angOffset] = c
    return c.pos, c.ang
end

-- Les flex de la fiche sont reposes sur la tete a 4 Hz, pas a chaque frame :
-- le poids d'un flex reste sur le modele entre deux rendus. La resolution des
-- noms passe par le cache ARK_GetHeadFlexID, qui ne memorise jamais un rate.
local function ApplyHeadFlexes(head, now)
    local flexes = head.ARK_Flexes
    if not flexes then return end
    if now < (head._ArkDeathFlexCheck or 0) then return end
    head._ArkDeathFlexCheck = now + 0.25
    local lookup = ARK_GetHeadFlexID
    for flexName, weight in pairs(flexes) do
        local id = lookup and lookup(head, flexName) or head:GetFlexIDByName(flexName)
        if id and id >= 0 then head:SetFlexWeight(id, weight) end
    end
end

local function DrawModelAt(body, head, x, y, w, h, angOffset, ombre)
    if not IsValid(body) then return end

    local camPos, camAng = GetPortraitCam(angOffset or 0)

    cam.Start3D(camPos, camAng, 45, x, y, w, h, 5, 4096)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)

        render.SetAmbientLight(0.3, 0.3, 0.3)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
        render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

        if ombre then
            -- lumiere a zero en plus : noir meme si une matiere posee sur la tete passe avant celle-ci
            render.ResetModelLighting(0, 0, 0)
            render.MaterialOverride(MAT_OMBRE)
            render.SetColorModulation(0, 0, 0)
        end
        body:DrawModel()
        if IsValid(head) then
            ApplyHeadFlexes(head, RealTime())
            head:DrawModel()
            if ARK_DessinerCheveux and not ombre then ARK_DessinerCheveux(head) end
        end
        if ombre then
            render.MaterialOverride(nil)
            render.SetColorModulation(1, 1, 1)
        end

        render.SuppressEngineLighting(false)
    cam.End3D()

    body:FrameAdvance(FrameTime())
end

-- ── Textes ──────────────────────────────────────────────────────────────────
local function Larg(s, font)
    surface.SetFont(font)
    return (surface.GetTextSize(s))
end

-- Tronque proprement (UTF-8) pour tenir dans maxW ; rend le texte et sa largeur.
local function Couper(txt, font, maxW)
    txt = tostring(txt or "")
    surface.SetFont(font)
    local tw = surface.GetTextSize(txt)
    if tw <= maxW then return txt, tw end
    local n = utf8.len(txt)
    if not n then
        txt = (txt:gsub("[\128-\255]", ""))
        n = #txt
    end
    while n > 1 do
        local fin = utf8.offset(txt, n) or (n + 1)
        local s = string.sub(txt, 1, fin - 1) .. "…"
        tw = surface.GetTextSize(s)
        if tw <= maxW then return s, tw end
        n = n - 1
    end
    return "…", (surface.GetTextSize("…"))
end

local function Nombre(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local r = s:reverse():gsub("(%d%d%d)", "%1 ")
    return ((r:reverse()):gsub("^ ", ""))
end

local function Secondes(d)
    return (string.format("%.1f s", tonumber(d) or 0):gsub("%.", ","))
end

-- « 8,4 s », ou « 2 min 14 s » pour une longue bataille
local function Duree(d)
    d = tonumber(d) or 0
    if d < 60 then return Secondes(d) end
    return string.format("%d min %02d s", math.floor(d / 60), math.floor(d % 60))
end

local function Pourcent(part, total)
    if not total or total <= 0 then return "0 %" end
    return math.floor(part * 100 / total + 0.5) .. " %"
end

-- ── Icônes : jutsu, objets ──────────────────────────────────────────────────
local function Texture(mat)
    if not mat or mat:IsError() then return nil end
    return mat:GetTexture("$basetexture")
end

local ARBRES_PLATS = { "SUB_JUTSU_TREE", "TAIJUTSU_TREE", "KENJUTSU_TREE", "KENJUTSU_EXPERT_TREE", "BUKIJUTSU_TREE" }
local ARBRES_GROUPES = { "JUTSU_SKILL_TREES", "ARK_KEKKEI_GENKAI_TREES" }

local function ChercherJutsu(id)
    local cache = ARK_COMBAT and ARK_COMBAT.JutsuDataCache
    if istable(cache) and istable(cache[id]) then return cache[id] end
    for _, nom in ipairs(ARBRES_PLATS) do
        local t = _G[nom]
        if istable(t) and istable(t[id]) then return t[id] end
    end
    for _, nom in ipairs(ARBRES_GROUPES) do
        local g = _G[nom]
        if istable(g) then
            for _, t in pairs(g) do
                if istable(t) and istable(t[id]) then return t[id] end
            end
        end
    end
    if istable(ARK_CLANS) then
        for _, clan in pairs(ARK_CLANS) do
            if istable(clan) and istable(clan.jutsu_tree) and istable(clan.jutsu_tree[id]) then
                return clan.jutsu_tree[id]
            end
        end
    end
    if istable(CLASS_SKILL_TREES) then
        for _, t in pairs(CLASS_SKILL_TREES) do
            if istable(t) and istable(t.jutsus) and istable(t.jutsus[id]) then return t.jutsus[id] end
        end
    end
    return nil
end

local function Joli(id)
    local s = tostring(id or ""):gsub("_", " ")
    return (s:gsub("^%l", string.upper))
end

local infoJutsu, infoObjet = {}, {}

local function InfoJutsu(id)
    local i = infoJutsu[id]
    if i then return i end
    local d = ChercherJutsu(id)
    local icone = d and d.icon
    local tex
    if isstring(icone) and icone ~= "" then
        tex = Texture(Material(ARK_JutsuIconPath and ARK_JutsuIconPath(icone) or icone, "smooth mips"))
    end
    i = { nom = (d and isstring(d.name) and d.name ~= "") and d.name or Joli(id), tex = tex }
    infoJutsu[id] = i
    return i
end

local function InfoObjet(id)
    local i = infoObjet[id]
    if i then return i end
    local cfg = ArkItemConfig and ArkItemConfig[id]
    local nom = cfg and isstring(cfg.name) and cfg.name ~= "" and cfg.name
    if not nom then
        local w = weapons.GetStored(id)
        nom = (w and isstring(w.PrintName) and w.PrintName ~= "") and w.PrintName or Joli(id)
    end
    local tex = cfg and ArkInventory_GetItemIconMaterial and Texture(ArkInventory_GetItemIconMaterial(id))
    i = { nom = nom, tex = tex or nil }
    infoObjet[id] = i
    return i
end

--- Ce qu'on affiche pour une source : libellé, texture (ou glyphe), couleur.
local function InfoSource(nat, id, fam)
    local col = FAM_COL[fam] or COL.DIM
    if nat == SRC.JUTSU then
        if id == "" then return { nom = "Technique", glyphe = "chakra", col = col } end
        local j = InfoJutsu(id)
        return { nom = j.nom, tex = j.tex, glyphe = "chakra", col = col }
    elseif nat == SRC.ARME then
        if id == "" then return { nom = "Arme", glyphe = "epee", col = col } end
        local o = InfoObjet(id)
        return { nom = o.nom, tex = o.tex, glyphe = "epee", col = col }
    elseif nat == SRC.MELEE then
        return { nom = "Corps à corps", glyphe = "poing", col = col }
    elseif nat == SRC.DOT then
        if id == "" then return { nom = "Effet sur la durée", glyphe = "goutte", col = col } end
        local j = InfoJutsu(id)
        return { nom = j.nom .. " · sur la durée", tex = j.tex, glyphe = "goutte", col = col }
    elseif nat == SRC.SOI then
        if id == "" then return { nom = "Contrecoup", glyphe = "anneau", col = col } end
        local j = InfoJutsu(id)
        return { nom = j.nom .. " · contrecoup", tex = j.tex, glyphe = "anneau", col = col }
    elseif nat == SRC.PNJ then
        return { nom = "Attaques", glyphe = "griffes", col = col }
    elseif nat == SRC.CHUTE then
        return { nom = "Chute", glyphe = "chute", col = col }
    end
    return { nom = "PV perdus", glyphe = "coeur", col = col }
end

-- ── Ordres de dessin ────────────────────────────────────────────────────────
local BOX, OUT, TXT, TEX, ROT, ROND, ANNEAU, MAT = 1, 2, 3, 4, 5, 6, 7, 8
local ops

local function Box(x, y, w, h, r, col, a, fl)
    if w <= 0 or h <= 0 then return end
    ops[#ops + 1] = { k = BOX, x = math.floor(x), y = math.floor(y), w = math.floor(w), h = math.floor(h),
        r = r, col = col, a = a or 1, fl = fl }
end
local function Out(x, y, w, h, r, col, a, t)
    ops[#ops + 1] = { k = OUT, x = math.floor(x), y = math.floor(y), w = math.floor(w), h = math.floor(h),
        r = r, col = col, a = a or 1, t = t or 1 }
end
-- Texte posé sur le fond : une ombre portée le détache sans cadre.
local function Txt(s, font, x, y, col, a, ax, ay, sansOmbre)
    ops[#ops + 1] = { k = TXT, s = s, font = font, x = math.floor(x), y = math.floor(y), col = col, a = a or 1,
        ax = ax or TA_L, ay = ay or TA_C, ombre = not sansOmbre, d = math.max(1, S(2)) }
end
local function Tex(x, y, w, h, r, tex)
    ops[#ops + 1] = { k = TEX, x = math.floor(x), y = math.floor(y), w = math.floor(w), h = math.floor(h), r = r, tex = tex }
end
local function Rot(cx, cy, w, h, ang, col, a)
    ops[#ops + 1] = { k = ROT, x = cx, y = cy, w = w, h = h, ang = ang, col = col, a = a or 1 }
end
local function Rond(cx, cy, d, col, a)
    ops[#ops + 1] = { k = ROND, x = cx, y = cy, d = d, col = col, a = a or 1 }
end
local function Anneau(cx, cy, d, col, a, t)
    ops[#ops + 1] = { k = ANNEAU, x = cx, y = cy, d = d, col = col, a = a or 1, t = t or 2 }
end
local function Mat(x, y, w, h, mat, col, a)
    ops[#ops + 1] = { k = MAT, x = math.floor(x), y = math.floor(y), w = math.floor(w), h = math.floor(h),
        mat = mat, col = col, a = a or 1 }
end

-- Filet horizontal qui s'efface aux deux bouts.
local function Filet(cx, y, w, a)
    Mat(cx - w / 2, y, w / 2, 1, mat_grad_r, COL.WHITE, a)
    Mat(cx, y, w / 2, 1, mat_grad_l, COL.WHITE, a)
end

-- Glyphes vectoriels pour ce qui n'a pas d'icône (coups, chute, PNJ...).
-- (x, y) = coin haut gauche d'une case de côté s.
local GLYPHES = {
    poing = function(x, y, s, col)
        local k = s * 0.115
        for i = 0, 3 do Box(x + s * 0.27 + i * k, y + s * 0.24, k - s * 0.02, s * 0.2, s * 0.04, col) end
        Box(x + s * 0.27, y + s * 0.4, s * 0.46, s * 0.34, s * 0.08, col)
        Rot(x + s * 0.28, y + s * 0.52, s * 0.22, s * 0.1, 35, col)
    end,
    epee = function(x, y, s, col)
        local cx, cy = x + s / 2, y + s / 2
        Rot(cx + s * 0.06, cy - s * 0.06, s * 0.09, s * 0.58, -45, col)
        Rot(cx - s * 0.13, cy + s * 0.13, s * 0.3, s * 0.07, -45, col)
        Rot(cx - s * 0.21, cy + s * 0.21, s * 0.07, s * 0.15, -45, col)
    end,
    goutte = function(x, y, s, col)
        local cx, cy = x + s / 2, y + s / 2
        Rond(cx, cy + s * 0.08, s * 0.42, col)
        Rot(cx, cy - s * 0.06, s * 0.3, s * 0.3, 45, col)
    end,
    chute = function(x, y, s, col)
        local cx = x + s / 2
        Box(cx - s * 0.05, y + s * 0.16, s * 0.1, s * 0.36, s * 0.03, col)
        Rot(cx - s * 0.09, y + s * 0.54, s * 0.26, s * 0.09, -45, col)
        Rot(cx + s * 0.09, y + s * 0.54, s * 0.26, s * 0.09, 45, col)
        Box(x + s * 0.2, y + s * 0.76, s * 0.6, s * 0.06, s * 0.03, col)
    end,
    griffes = function(x, y, s, col)
        local cx, cy = x + s / 2, y + s / 2
        for i = -1, 1 do Rot(cx + i * s * 0.16, cy, s * 0.07, s * 0.56, -20, col) end
    end,
    coeur = function(x, y, s, col)
        local cx, cy = x + s / 2, y + s / 2
        Rond(cx - s * 0.11, cy - s * 0.06, s * 0.26, col)
        Rond(cx + s * 0.11, cy - s * 0.06, s * 0.26, col)
        Rot(cx, cy + s * 0.05, s * 0.27, s * 0.27, 45, col)
    end,
    anneau = function(x, y, s, col)
        Anneau(x + s / 2, y + s / 2, s * 0.52, col, 1, math.max(2, s * 0.08))
        Rond(x + s / 2, y + s / 2, s * 0.16, col)
    end,
    chakra = function(x, y, s, col)
        Anneau(x + s / 2, y + s / 2, s * 0.56, col, 1, math.max(2, s * 0.07))
        Rot(x + s / 2, y + s / 2, s * 0.22, s * 0.22, 45, col)
    end,
}

local function Glyphe(nom, x, y, s, col)
    local g = GLYPHES[nom] or GLYPHES.coeur
    g(x, y, s, col)
end

local function Diamant(cx, cy, s, col) Rot(cx, cy, s * 0.72, s * 0.72, 45, col) end

local function Crane(cx, cy, s)
    Rond(cx, cy - s * 0.06, s * 0.62, COL.RED)
    Box(cx - s * 0.18, cy + s * 0.1, s * 0.36, s * 0.2, s * 0.05, COL.RED)
    Rond(cx - s * 0.12, cy - s * 0.06, s * 0.18, COL.BLACK)
    Rond(cx + s * 0.12, cy - s * 0.06, s * 0.18, COL.BLACK)
end

-- Icône posée sur le fond : arrondie, liseré discret ; rouge si coup fatal.
local function Icone(x, y, s, info, fatal)
    local r = math.max(3, math.floor(s * 0.22))
    if info.tex then
        Box(x, y, s, s, r, COL.BLACK, 0.5)
        Tex(x, y, s, s, r, info.tex)
    else
        Box(x, y, s, s, r, info.col, 0.18)
        Glyphe(info.glyphe, x, y, s, info.col)
    end
    if fatal then
        Out(x, y, s, s, r, COL.RED, 1, math.max(2, S(2)))
        Crane(x + s - S(2), y + S(2), math.max(S(15), math.floor(s * 0.42)))
    else
        Out(x, y, s, s, r, COL.WHITE, 0.14, 1)
    end
end

-- Ligne de texte en segments de polices et couleurs différentes, centrée.
local function Segments(segs, cx, y)
    local largeur = 0
    for _, sg in ipairs(segs) do sg.w = Larg(sg[1], sg[2]) largeur = largeur + sg.w end
    local x = cx - largeur / 2
    for _, sg in ipairs(segs) do
        Txt(sg[1], sg[2], x, y, sg[3], sg[4] or 1)
        x = x + sg.w
    end
    return largeur
end

-- ── Mise en page ────────────────────────────────────────────────────────────
local function MiseEnPage(r, w, h)
    ops = {}
    local out = { w = w, h = h, rec = r, ops = ops }
    local cx = w / 2

    -- Les personnages exactement où l'écran d'origine les posait (mêmes
    -- cadres, même caméra) ; le récapitulatif prend la place du logo, entre eux.
    local RX, RY = w / 1920, h / 1080
    local marge = (w / h < 1.6) and 0 or RX * 150   -- écran étroit : collés aux bords
    out.pv = { x = marge, y = RY * 150, w = RX * 600, h = RY * 900 }
    out.pk = { x = w - marge - RX * 600, y = RY * 150, w = RX * 600, h = RY * 900 }
    local CW = math.min(S(720), w - S(32))

    -- La source fatale : chez le participant tueur, la source du dernier coup.
    local fatalPart, fatalSrc, tueurPart
    if r then
        for _, p in ipairs(r.part) do if p.tueur then tueurPart = p break end end
        for _, p in ipairs(r.part) do
            if p.tueur or not fatalPart then
                for _, s in ipairs(p.srcs) do
                    if s.nat == r.fatalNat and s.id == r.fatalSrc then fatalPart, fatalSrc = p, s break end
                end
            end
            if fatalPart and fatalPart.tueur then break end
        end
    end
    local nomTueur = (tueurPart and tueurPart.nom) or killerName
    local fatalInfo = r and InfoSource(r.fatalNat, r.fatalSrc or "", fatalSrc and fatalSrc.fam or 1)

    -- ── En-tête (comme à l'origine) ────────────────────────────────────────
    Txt((r and r.mode == 1) and "Vous êtes tombé à l'entraînement" or "Vous avez été vaincu",
        F_TITRE, cx, S(100), COL.WHITE, 1, TA_C)
    local nom = Couper(nomTueur, F_PAR, S(620))
    if not r or r.kind <= 2 then
        Segments({ { "par ", F_PAR, COL.WHITE }, { nom, F_PAR, COL.BLUE } }, cx, S(136))
    elseif r.kind == 3 then
        Segments({ { "par une chute", F_PAR, COL.WHITE } }, cx, S(136))
    elseif r.fatalNat == SRC.SOI then
        Segments({ { "par votre propre technique", F_PAR, COL.WHITE } }, cx, S(136))
    else
        Segments({ { "vos PV sont tombés à zéro", F_PAR, COL.WHITE } }, cx, S(136))
    end

    if not r then
        local ls = RX * 400
        Mat(cx - ls / 2, h / 2 - ls / 2, ls, ls, MATS_PARESSEUX.mat_logo, COL.WHITE, 1)
        return out
    end

    -- ── Centre : la bataille ───────────────────────────────────────────────
    -- (bloc centré verticalement entre l'en-tête et le sablier une fois posé)
    local i0 = #ops + 1
    local ix, iw = cx - CW / 2 + S(16), CW - S(32)
    local yHaut = S(190)
    local y = yHaut
    Txt("LA BATAILLE  ·  " .. Duree(r.duree), F_LABEL, cx, y, COL.WHITE, 0.6, TA_C)
    y = y + S(16)
    Filet(cx, y, iw, 0.22)
    y = y + S(14)

    local yMax = S(780)
    local HT, HS, ESP = S(44), S(42), S(16)
    local function Reste(depuis, yy)
        local n, dg = r.autresN, r.autresDmg
        for k = depuis, #r.part do n = n + 1 dg = dg + r.part[k].total end
        if n > 0 then
            Txt("+" .. n .. (n > 1 and " autres participants  ·  " or " autre participant  ·  ") .. Nombre(dg),
                F_PETIT, cx, yy + S(13), COL.WHITE, 0.5, TA_C)
            return yy + S(30)
        end
        return yy
    end
    local tous = true
    for n, p in ipairs(r.part) do
        if y + HT + HS > yMax then y = Reste(n, y) tous = false break end
        local col = p.tueur and COL.BLUE_TXT or (p.joueur and COL.GOLD or COL.DIM)
        local my = y + HT / 2

        local sPct = Pourcent(p.total, r.total)
        Txt(sPct, F_PETIT, ix + iw, my, COL.WHITE, 0.5, TA_R)
        local droite = ix + iw - Larg(sPct, F_PETIT) - S(10)
        local sDmg = Nombre(p.total)
        Txt(sDmg, F_CORPSB, droite, my, COL.WHITE, 1, TA_R)
        droite = droite - Larg(sDmg, F_CORPSB) - S(16)
        if p.crits > 0 then
            local sC = p.crits .. " crit"
            Txt(sC, F_LABEL, droite, my, COL.GOLD, 1, TA_R)
            droite = droite - Larg(sC, F_LABEL) - S(11)
            Diamant(droite, my, S(12), COL.GOLD)
            droite = droite - S(18)
        end
        local sCoups = p.coups .. (p.coups > 1 and " coups" or " coup")
        Txt(sCoups, F_LABEL, droite, my, COL.WHITE, 0.45, TA_R)
        droite = droite - Larg(sCoups, F_LABEL) - S(14)

        local etiq = p.tueur and "TUEUR" or (p.joueur and "ASSISTANCE" or nil)
        local wE = etiq and (Larg(etiq, F_LABEL) + S(10)) or 0
        local sNom, wNom = Couper(p.nom, F_CORPSB, droite - ix - wE)
        Txt(sNom, F_CORPSB, ix, my, col, 1)
        if etiq then Txt(etiq, F_LABEL, ix + wNom + S(10), my + S(1), col, 0.8) end

        Box(ix, y + HT - S(4), iw, S(3), 1, COL.WHITE, 0.07)
        Box(ix, y + HT - S(4), math.max(S(3), iw * p.total / math.max(1, r.total)), S(3), 1, col, 0.85)
        y = y + HT + S(6)

        -- le tueur détaille cinq sources, les autres trois ; la place décide.
        -- Une perte sans auteur (chute, saignement) n'a qu'une source, qui
        -- répéterait son nom : on ne la détaille pas.
        local nS = #p.srcs
        if p.idx == 0 and not p.joueur and nS == 1 and p.resteN == 0 then nS = 0 end
        local place = math.floor((yMax - y) / HS)
        local montrer = math.min(nS, p.tueur and 5 or 3, place)
        if (montrer < nS or p.resteN > 0) and montrer == place and montrer > 1 then montrer = montrer - 1 end
        for j = 1, montrer do
            local s = p.srcs[j]
            local info = InfoSource(s.nat, s.id, s.fam)
            local fatal = (s == fatalSrc)
            local isz = S(34)
            local sy = y + HS / 2
            Icone(ix + S(6), y + (HS - isz) / 2, isz, info, fatal)
            local tx = ix + S(6) + isz + S(14)
            local sD = Nombre(s.dmg)
            Txt(sD, F_CORPSB, ix + iw, sy, FAM_COL[s.fam] or COL.WHITE, 1, TA_R)
            local r2 = ix + iw - Larg(sD, F_CORPSB) - S(14)
            local det = "×" .. s.coups
            if s.crits > 0 then det = det .. "  ·  " .. s.crits .. " crit" end
            Txt(det, F_LABEL, r2, sy, s.crits > 0 and COL.GOLD or COL.WHITE, s.crits > 0 and 1 or 0.45, TA_R)
            r2 = r2 - Larg(det, F_LABEL) - S(12)
            Txt((Couper(info.nom, F_CORPS, r2 - tx)), F_CORPS, tx, sy, fatal and COL.RED or COL.WHITE, fatal and 1 or 0.88)
            y = y + HS
        end
        if (montrer < nS or (p.resteN > 0 and nS > 0)) and y + S(26) <= yMax then
            local dg = p.resteDmg
            for j = montrer + 1, nS do dg = dg + p.srcs[j].dmg end
            local k = nS - montrer + p.resteN
            Txt("+" .. k .. (k > 1 and " autres sources  ·  " or " autre source  ·  ") .. Nombre(dg),
                F_LABEL, ix + S(54), y + S(12), COL.WHITE, 0.45)
            y = y + S(26)
        end
        y = y + ESP
    end
    if tous and r.autresN > 0 then y = Reste(#r.part + 1, y) end

    -- Frise : la bataille entière, de l'entrée en mode dégâts à la mort.
    local se = r.seaux
    local yF = y + S(18)
    Filet(cx, yF - S(10), iw, 0.18)
    do
        local lx = ix + iw
        Txt("mort", F_LABEL, lx, yF + S(8), COL.WHITE, 0.55, TA_R)
        lx = lx - Larg("mort", F_LABEL) - S(10)
        Crane(lx - S(8), yF + S(8), S(17))
        lx = lx - S(30)
        Txt("critique", F_LABEL, lx, yF + S(8), COL.WHITE, 0.55, TA_R)
        lx = lx - Larg("critique", F_LABEL) - S(12)
        Diamant(lx - S(5), yF + S(8), S(12), COL.GOLD)
        Txt("entrée en mode dégâts", F_LABEL, ix, yF + S(8), COL.WHITE, 0.4)
    end
    if #se > 0 then
        local plw = iw - S(32)
        local plh = S(58)
        local base = yF + S(40) + plh   -- le losange d'une barre pleine reste sous la legende
        Box(ix, base, iw, 1, 0, COL.WHITE, 0.15)
        local maxT = 1
        for _, t in ipairs(se) do if t.total > maxT then maxT = t.total end end
        local case = plw / #se
        local bwid = math.max(S(4), math.min(S(26), math.floor(case) - S(3)))
        for i, t in ipairs(se) do
            if t.total > 0 then
                local hx = ix + (i - 0.5) * case
                local hh = math.max(S(3), plh * t.total / maxT)
                local yb = base
                for f = 1, 4 do
                    local v = t[f]
                    if v > 0 then
                        local sh = math.max(1, hh * v / t.total)
                        Box(hx - bwid / 2, yb - sh, bwid, sh, S(2), FAM_COL[f], 0.95)
                        yb = yb - sh
                    end
                end
                if t.c > 0 then Diamant(hx, base - hh - S(9), S(11), COL.GOLD) end
            end
        end
        Crane(ix + plw + S(17), base - S(12), S(21))
        y = base
    else
        y = yF + S(12)
    end
    -- centrage vertical du bloc dans l'espace libre
    local libre = S(880) - yHaut
    local dy = math.min(S(90), math.max(0, math.floor((libre - (y - yHaut)) / 2)))
    if dy > 0 then for i = i0, #ops do ops[i].y = ops[i].y + dy end end

    -- ── Sous la victime : ce qu'elle a encaissé ────────────────────────────
    local vx = out.pv.x + out.pv.w / 2
    local vw = math.max(S(150), out.pv.w - S(24))
    local yV = S(818)
    Txt("DÉGÂTS SUBIS", F_LABEL, vx, yV, COL.WHITE, 0.6, TA_C)
    Txt(Nombre(r.total), F_GRAND, vx, yV + S(50), COL.WHITE, 1, TA_C)
    local segs = { { "en " .. Duree(r.duree), F_PETIT, COL.WHITE, 0.7 },
        { "  ·  " .. r.coups .. (r.coups > 1 and " coups" or " coup"), F_PETIT, COL.WHITE, 0.7 } }
    if r.crits > 0 then
        segs[#segs + 1] = { "  ·  ", F_PETIT, COL.WHITE, 0.7 }
        segs[#segs + 1] = { r.crits .. (r.crits > 1 and " critiques" or " critique"), F_PETIT, COL.GOLD, 1 }
    end
    Segments(segs, vx, yV + S(100))
    -- barre par famille
    local bw, bh = math.min(S(420), vw), S(7)
    local bx, by = vx - bw / 2, yV + S(124)
    Box(bx, by, bw, bh, bh / 2, COL.WHITE, 0.1)
    local actifs, somme = {}, 0
    for f = 1, 4 do
        if (r.fam[f] or 0) > 0 then actifs[#actifs + 1] = f somme = somme + r.fam[f] end
    end
    local cxb = bx
    for i, f in ipairs(actifs) do
        local sw = (i == #actifs) and (bx + bw - cxb) or math.floor(bw * r.fam[f] / somme + 0.5)
        local fl
        if #actifs > 1 then
            if i == 1 then fl = RNDX.NO_TR + RNDX.NO_BR
            elseif i == #actifs then fl = RNDX.NO_TL + RNDX.NO_BL
            else fl = RNDX.NO_TL + RNDX.NO_TR + RNDX.NO_BL + RNDX.NO_BR end
        end
        Box(cxb, by, sw, bh, bh / 2, FAM_COL[f], 1, fl)
        cxb = cxb + sw
    end
    -- légende, centrée sous la barre (une ligne, coupée si l'écran est étroit)
    local items, lw = {}, 0
    for _, f in ipairs(actifs) do
        local s = FAM_NOM[f] .. " " .. Pourcent(r.fam[f], somme)
        local iwd = S(16) + Larg(s, F_LABEL)
        if lw + iwd > vw then break end
        items[#items + 1] = { f = f, s = s, w = iwd }
        lw = lw + iwd + S(20)
    end
    lw = lw - S(20)
    local lx = vx - lw / 2
    for _, it in ipairs(items) do
        Rond(lx + S(5), yV + S(150), S(10), FAM_COL[it.f], 1)
        Txt(it.s, F_LABEL, lx + S(16), yV + S(150), COL.WHITE, 0.65)
        lx = lx + it.w + S(20)
    end
    if r.kind == 1 then
        Segments({ { "Vous lui avez infligé ", F_PETIT, COL.WHITE, 0.6 }, { Nombre(r.inflige), F_CORPSB, COL.WHITE, 1 } },
            vx, yV + S(184))
    end

    -- ── Sous le tueur : le coup fatal, son critique, son équipement ────────
    if r.kind <= 2 and fatalInfo then
        local kx = out.pk.x + out.pk.w / 2
        local kw = math.max(S(150), out.pk.w - S(24))
        local yK = S(818)
        Txt("COUP FATAL", F_LABEL, kx, yK, COL.RED, 0.95, TA_C)
        local isz = S(46)
        local sF, wF = Couper(fatalInfo.nom, F_CORPSB, kw - isz - S(14))
        local x0 = kx - (isz + S(14) + wF) / 2
        Icone(x0, yK + S(44) - isz / 2, isz, fatalInfo, false)
        Txt(sF, F_CORPSB, x0 + isz + S(14), yK + S(44), COL.WHITE, 1)
        if r.kind == 1 then
            local critObjets = 0
            for _, e in ipairs(r.equip) do critObjets = critObjets + e.crit end
            local segsCrit = { { r.critTueur .. " %", F_CORPSB, COL.GOLD, 1 }, { " de critique", F_PETIT, COL.WHITE, 0.7 } }
            if critObjets > 0 then
                -- la part des objets, si la ligne tient dans la colonne (ecran etroit : non)
                local dont = "  ·  dont +" .. critObjets .. " % d'objets"
                if Larg(segsCrit[1][1], F_CORPSB) + Larg(segsCrit[2][1] .. dont, F_PETIT) <= kw then
                    segsCrit[3] = { dont, F_PETIT, COL.WHITE, 0.55 }
                end
            end
            Segments(segsCrit, kx, yK + S(96))
            -- équipement : les objets à critique d'abord (c'est la question posée)
            local equip = {}
            for i, e in ipairs(r.equip) do equip[i] = e end
            table.sort(equip, function(a, b) return a.crit > b.crit end)
            local es, gap = S(46), S(9)
            local parLigne = math.max(1, math.floor((kw + gap) / (es + gap)))
            local n = math.min(#equip, parLigne)
            local montres = (#equip > n) and (n - 1) or n
            local total = n * es + (n - 1) * gap
            local ex, ey = kx - total / 2, yK + S(118)
            for i = 1, montres do
                local e = equip[i]
                local o = InfoObjet(e.id)
                local col = e.crit > 0 and COL.GOLD or COL.DIM
                Icone(ex, ey, es, { tex = o.tex, glyphe = "epee", col = col }, false)
                if e.crit > 0 then
                    Out(ex, ey, es, es, math.max(3, math.floor(es * 0.22)), COL.GOLD, 1, math.max(2, S(2)))
                    Txt("+" .. e.crit .. "%", F_LABEL, ex + es / 2, ey + es + S(12), COL.GOLD, 1, TA_C)
                end
                ex = ex + es + gap
            end
            if #equip > montres and n > 0 then
                Box(ex, ey, es, es, S(9), COL.BLACK, 0.45)
                Txt("+" .. (#equip - montres), F_PETIT, ex + es / 2, ey + es / 2, COL.WHITE, 0.8, TA_C)
            end
        end
    end

    return out
end

-- ── Réseau ──────────────────────────────────────────────────────────────────
net.Receive("ArkDeathScreen", function()
    local time = net.ReadFloat()
    if time == 0 then
        active = false
        vue = 0
        victime.voulu, tueur.voulu = nil, nil
        CleanUpModels()
        return
    end

    respawnTime = time
    killerName = net.ReadString() or "Inconnu"
    local attacker = net.ReadEntity()
    deathPos = net.ReadVector() or LocalPlayer():GetPos()

    -- Une NOUVELLE mort efface l'ancien récapitulatif (le sien arrive juste
    -- derrière). Un renvoi pendant la même mort (relève possible) le garde.
    if not active then
        rec, L = nil, nil
        alpha = 0
        victime.voulu = LocalPlayer()
        tueur.voulu = IsValid(attacker) and attacker or nil
        FigerMasque(attacker)
    end
    active = true
    vue = 0
    -- Nouvelle mort, nouvelle position : le scan cadence des Kusamaru repart
    -- tout de suite au lieu d'attendre la fin de sa fenetre.
    kusamaruNextScan = 0
end)

local function U(bits) return net.ReadUInt(bits) end

net.Receive("ArkDeathRecap", function()
    local r = { part = {}, seaux = {}, equip = {} }
    r.mode = U(2)        -- 0 = mort, 1 = tombé en terrain d'entraînement
    r.kind = U(3)
    r.killerIdx = U(16)
    r.fatalNat = U(4)
    r.fatalSrc = net.ReadString()
    r.duree = U(16) / 10
    r.total = U(24)
    r.fam = {}
    for f = 1, 4 do r.fam[f] = U(24) end
    r.coups = U(16)
    r.crits = U(16)
    r.critTueur = U(7)
    r.inflige = U(24)

    for i = 1, U(3) do
        local p = {}
        p.idx = U(16)
        p.nom = net.ReadString()
        p.tueur = net.ReadBool()
        p.joueur = net.ReadBool()
        p.total = U(24)
        p.coups = U(16)
        p.crits = U(16)
        p.srcs = {}
        for j = 1, U(4) do
            local s = {}
            s.nat = U(4)
            s.id = net.ReadString()
            s.fam = U(3)
            s.dmg = U(24)
            s.coups = U(16)
            s.crits = U(16)
            p.srcs[j] = s
        end
        p.resteN = U(8)
        p.resteDmg = U(24)
        r.part[i] = p
    end
    r.autresN = U(8)
    r.autresDmg = U(24)

    -- frise : une tranche = dégâts par famille (masque des familles présentes)
    for i = 1, U(7) do
        local t = { 0, 0, 0, 0, total = 0 }
        local masque = U(4)
        for f = 1, 4 do
            if math.floor(masque / 2 ^ (f - 1)) % 2 == 1 then
                t[f] = U(24)
                t.total = t.total + t[f]
            end
        end
        t.c = U(8)
        r.seaux[i] = t
    end

    for i = 1, U(5) do
        local e = {}
        e.id = net.ReadString()
        e.crit = U(8)
        r.equip[i] = e
    end

    rec, L = r, nil
    local ent = r.kind == 1 and r.killerIdx > 0 and Entity(r.killerIdx)
    if ent and IsValid(ent) then
        if not active or tueur.voulu ~= ent then FigerMasque(ent) end
        tueur.voulu = ent
    end
    r.tueurMasque = tueur.masque
    -- Tombé à l'entraînement : pas d'écran de mort (le joueur est remis à
    -- neuf sur place), le récapitulatif s'ouvre seul, 12 s ou jusqu'au clic.
    if r.mode == 1 and not active then
        vue, vueDepuis, vueRelache = RealTime() + 12, RealTime(), false
        victime.voulu = LocalPlayer()
        if not (ent and IsValid(ent)) then tueur.voulu = nil end
    end
end)

-- ark_recap : rouvre le dernier récapitulatif (25 s, un clic ou la commande ferme).
concommand.Add("ark_recap", function()
    if active then return end
    if not rec then print("[Arkaïa] Aucun récapitulatif de mort.") return end
    if vue > RealTime() then vue = 0 return end
    vue, vueDepuis, vueRelache = RealTime() + 25, RealTime(), false
    victime.voulu = LocalPlayer()
    local ent = rec.kind == 1 and rec.killerIdx > 0 and Entity(rec.killerIdx)
    tueur.voulu = (ent and IsValid(ent)) and ent or nil
    tueur.masque = rec.tueurMasque
end)

-- ── Dessin ──────────────────────────────────────────────────────────────────
-- Une couleur scratch : chaque ordre la remplit puis la consomme aussitôt.
local scratch = Color(0, 0, 0, 0)
local fade = 1
local function Teinte(col, a)
    scratch.r, scratch.g, scratch.b = col.r, col.g, col.b
    scratch.a = (col.a or 255) * a * fade
    return scratch
end

local function Executer(liste)
    for i = 1, #liste do
        local o = liste[i]
        local k = o.k
        if k == TXT then
            if o.ombre then
                draw.SimpleText(o.s, o.font, o.x + o.d, o.y + o.d, Teinte(COL.BLACK, o.a * 0.7), o.ax, o.ay)
            end
            draw.SimpleText(o.s, o.font, o.x, o.y, Teinte(o.col, o.a), o.ax, o.ay)
        elseif k == BOX then
            RNDX.Draw(o.r, o.x, o.y, o.w, o.h, Teinte(o.col, o.a), o.fl)
        elseif k == OUT then
            RNDX.DrawOutlined(o.r, o.x, o.y, o.w, o.h, Teinte(o.col, o.a), o.t)
        elseif k == TEX then
            RNDX.DrawTexture(o.r, o.x, o.y, o.w, o.h, Teinte(COL.WHITE, 1), o.tex)
        elseif k == ROT then
            draw.NoTexture()
            surface.SetDrawColor(Teinte(o.col, o.a))
            surface.DrawTexturedRectRotated(o.x, o.y, o.w, o.h, o.ang)
        elseif k == ROND then
            RNDX.DrawCircle(o.x, o.y, o.d, Teinte(o.col, o.a))
        elseif k == ANNEAU then
            RNDX.DrawCircleOutlined(o.x, o.y, o.d, Teinte(o.col, o.a), o.t)
        elseif k == MAT then
            surface.SetMaterial(o.mat)
            surface.SetDrawColor(Teinte(o.col, o.a))
            surface.DrawTexturedRect(o.x, o.y, o.w, o.h)
        end
    end
end

-- Le fond : l'image d'origine, assombrie en haut, et une bande plus sombre au
-- centre derrière la liste — de quoi lire le texte sans cadre.
local function Fond(w, h, avecRecap)
    surface.SetDrawColor(Teinte(COL.BLACK, 0.9))
    surface.DrawRect(0, 0, w, h)
    surface.SetMaterial(MATS_PARESSEUX.mat_fond)
    surface.SetDrawColor(Teinte(COL.WHITE, 1))
    surface.DrawTexturedRect(0, 0, w, h)
    surface.SetDrawColor(Teinte(COL.BLACK, 0.55))
    surface.SetMaterial(mat_grad_u)
    surface.DrawTexturedRect(0, 0, w, S(260))
    if avecRecap then
        local bw = S(520)
        surface.SetDrawColor(Teinte(COL.BLACK, 0.6))
        surface.SetMaterial(mat_grad_r)
        surface.DrawTexturedRect(w / 2 - bw, 0, bw, h)
        surface.SetMaterial(mat_grad_l)
        surface.DrawTexturedRect(w / 2, 0, bw, h)
    end
end

-- Le bas de l'écran plonge dans le noir, personnages compris : leurs jambes
-- s'y fondent, et ce qu'on pose dessous se lit comme sur un socle.
local function Socle(w, h)
    surface.SetDrawColor(Teinte(COL.BLACK, 0.96))
    surface.SetMaterial(mat_grad_d)
    surface.DrawTexturedRect(0, h - S(400), w, S(400))
    surface.SetDrawColor(Teinte(COL.BLACK, 0.5))
    surface.DrawTexturedRect(0, h - S(200), w, S(200))
end

-- Compte à rebours : chaîne et mesures refaites une fois par seconde entière.
local timeTextFor, timeText, wRes, wTime = nil, "", 0, 0

local KUSAMARU_MSG = "Un Kusamaru allié est proche et peut vous ramener à la vie !"
local KUSAMARU_RANGE_SQR = 4000000 -- 2000 u

-- Le tour des joueurs (4 GetNWString chacun) se fait a 2 Hz, pas par frame :
-- un Kusamaru a 2000 u ne change pas de statut entre deux frames.
local function ScanKusamaru(now)
    if now < kusamaruNextScan then return end
    kusamaruNextScan = now + 0.5
    kusamaruNearby = false

    local me = LocalPlayer()
    local myFaction = string.lower(me:GetNWString("CharacterFaction", me:GetNWString("Ark_Faction", "")))

    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p:Alive() then
            local pClan = string.lower(p:GetNWString("CharacterClan", p:GetNWString("Ark_Clan", "")))

            if pClan == "kusamaru" then
                local pFaction = string.lower(p:GetNWString("CharacterFaction", p:GetNWString("Ark_Faction", "")))
                local lvl = p:GetNWInt("Ark_ClanJutsu_kusamaru_cycle", 0)
                if lvl > 0 and (pFaction == myFaction or pFaction == "" or myFaction == "") then
                    if p:GetPos():DistToSqr(deathPos) < KUSAMARU_RANGE_SQR then
                        kusamaruNearby = true
                        break
                    end
                end
            end
        end
    end
end

-- Le sablier et son texte, comme à l'origine.
local function DessinerReapparition(w)
    local timeLeft = math.max(0, math.ceil(respawnTime - CurTime()))
    if timeTextFor ~= timeLeft then
        timeTextFor = timeLeft
        timeText = timeLeft .. (timeLeft > 1 and " secondes" or " seconde")
        surface.SetFont(F_PAR)
        wRes = surface.GetTextSize("Respawn dans")
        surface.SetFont(F_TIMER_S)
        wTime = surface.GetTextSize(timeText)
    end

    local sz = S(92)
    local spacing = -S(12)
    local blockW = sz + spacing + math.max(wRes, wTime)
    local bx = math.floor((w - blockW) / 2)
    local y = S(962)
    surface.SetMaterial(MATS_PARESSEUX.mat_sablier)
    surface.SetDrawColor(Teinte(COL.BLUE, 1))
    surface.DrawTexturedRect(bx, y - sz / 2, sz, sz)
    local tx = bx + sz + spacing
    local off = S(13)
    if timeLeft > 0 then
        draw.SimpleText("Respawn dans", F_PAR, tx, y - off, Teinte(COL.WHITE, 1), TA_L, TA_C)
        draw.SimpleText(timeText, F_TIMER_S, tx, y + off, Teinte(COL.WHITE, 1), TA_L, TA_C)
    else
        draw.SimpleText("Séquence terminée", F_PAR, tx, y - off, Teinte(COL.BLUE, 1), TA_L, TA_C)
        draw.SimpleText("Cliquez pour réapparaître", F_TIMER_S, tx, y + off, Teinte(COL.WHITE, 1), TA_L, TA_C)

        if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)
            or input.IsKeyDown(KEY_SPACE) or input.IsKeyDown(KEY_ENTER) then
            local me = LocalPlayer()
            if not me.Ark_LastRespawnReq or CurTime() - me.Ark_LastRespawnReq > 1 then
                net.Start("ArkDeathRespawn")
                net.SendToServer()
                me.Ark_LastRespawnReq = CurTime()
            end
        end
    end
end

hook.Add("DrawOverlay", "ArkDeathScreen.UI", function()
    local enVue = (not active) and vue > RealTime() and rec ~= nil
    local montrer = active or enVue
    if not montrer and alpha <= 0 then return end

    alpha = Lerp(FrameTime() * (montrer and 5 or 10), alpha, montrer and 255 or 0)
    if not montrer and alpha < 1 then
        -- fin du fondu : les personnages ne servent plus, on rend leurs modèles
        alpha = 0
        victime.voulu, tueur.voulu = nil, nil
        CleanUpModels()
        return
    end
    fade = alpha / 255

    local w, h = ScrW(), ScrH()
    -- Récapitulatif affiché après la réapparition : seulement s'il est demandé.
    local r = (active or enVue) and rec or nil
    if not L or L.w ~= w or L.h ~= h or L.rec ~= r then L = MiseEnPage(r, w, h) end

    Fond(w, h, r ~= nil)

    -- les personnages d'abord : le texte se pose devant leurs pieds
    if alpha > 220 then
        local pv, pk = L.pv, L.pk
        if pv then
            Assurer(victime, SEQ_VICTIME)
            if IsValid(victime.body) then DrawModelAt(victime.body, victime.head, pv.x, pv.y, pv.w, pv.h, 20) end
        end
        if pk then
            Assurer(tueur, SEQ_TUEUR)
            if IsValid(tueur.body) then DrawModelAt(tueur.body, tueur.head, pk.x, pk.y, pk.w, pk.h, -20, tueur.masque) end
        end
    end

    Socle(w, h)
    Executer(L.ops)

    if active then
        DessinerReapparition(w)
        ScanKusamaru(RealTime())
        if kusamaruNearby then
            draw.SimpleText(KUSAMARU_MSG, F_TIMER_S, w / 2 + 2, S(1036) + 2, Teinte(COL.BLACK, 1), TA_C, TA_C)
            draw.SimpleText(KUSAMARU_MSG, F_TIMER_S, w / 2, S(1036), Teinte(COL.WHITE, 1), TA_C, TA_C)
        end
    else
        draw.SimpleText("Clic pour fermer", F_TIMER_S, w / 2 + 2, S(970) + 2, Teinte(COL.BLACK, 0.7), TA_C, TA_C)
        draw.SimpleText("Clic pour fermer", F_TIMER_S, w / 2, S(970), Teinte(COL.WHITE, 0.75), TA_C, TA_C)
        -- un appui encore tenu à l'ouverture (on frappait en tombant) ne
        -- ferme rien : il faut relâcher puis appuyer de nouveau
        if enVue then
            local bas = input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) or input.IsKeyDown(KEY_SPACE)
            if not bas then
                vueRelache = true
            elseif vueRelache and RealTime() - vueDepuis > 1 then
                vue = 0
            end
        end
    end
end)

local function ShouldHide() return active or (alpha > 0 and vue <= RealTime()) end
hook.Add("HUDShouldDraw", "ArkDeathScreen.HideHUD", function(name) if ShouldHide() then return false end end)
hook.Add("HUDDrawTargetID", "ArkDeathScreen.HideTargetID", function() if ShouldHide() then return false end end)

