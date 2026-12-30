-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_hud.lua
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

if not CLIENT then return end
ARK_COMBAT = ARK_COMBAT or {}

if LocalPlayer and IsValid(LocalPlayer()) and LocalPlayer():Alive() then
    _G.ARK_HUD_COMBAT_VISIBLE = true
else
    _G.ARK_HUD_COMBAT_VISIBLE = _G.ARK_HUD_COMBAT_VISIBLE or false
end

ARK_COMBAT.SelectedSlot = ARK_COMBAT.SelectedSlot or 0
ARK_COMBAT.JutsuMode = ARK_COMBAT.JutsuMode or false
ARK_COMBAT.ActiveBar = ARK_COMBAT.ActiveBar or 1

-- Debounce client RequestSlots : sans ca, chaque hook update
-- (Ark_JutsusUpdated, OnSubJutsuUpdated, OnTaiJutsuUpdated, OnKenJutsuUpdated)
-- fire un net SendToServer, et au char load les 4 fire en cascade.
-- N joueurs en train de load => 30+/s declenche NET_GUARD.
-- Le throttle serveur (1s/ply) drop deja les doublons mais le client
-- envoyait quand meme = bandwidth + comptage NET_GUARD.
local _lastReqSlots = 0
-- Cle panel du cout en pourcentage d'une technique a un niveau, memorisee : pas de
-- concatenation de chaine a chaque image (OPTIMISATION.md).
local _clePct = {}
local function ClePct(jutsuKey, level)
    local c = _clePct[jutsuKey]
    if not c or c.lvl ~= level then
        c = { lvl = level, cle = jutsuKey .. "_chakra_cost_pct_lv" .. level }
        _clePct[jutsuKey] = c
    end
    return c.cle
end

local function RequestSlotsThrottled()
    local t = SysTime()
    if t - _lastReqSlots < 1 then return end
    _lastReqSlots = t
    net.Start("ArkCombat_RequestSlots")
    net.SendToServer()
end

local function ReadSlotsFromNet()
    local count = net.ReadUInt(4)
    local slots = {}
    for _ = 1, count do
        local slotID = net.ReadUInt(4)
        local jutsuKey = net.ReadString()
        slots[slotID] = jutsuKey
    end
    return slots
end

local function RefreshLearnedJutsus()
    if not LocalPlayer or not IsValid(LocalPlayer()) then return end
    local ply = LocalPlayer()

    local jNature = ply.Ark_Jutsus     or {}
    local jClan   = ply.Ark_ClanJutsus or {}
    local jSub    = ply.Ark_SubJutsus  or {}

    ARK_COMBAT.LearnedJutsus = {}
    for k, v in pairs(jNature) do ARK_COMBAT.LearnedJutsus[k] = v end
    for k, v in pairs(jClan)   do ARK_COMBAT.LearnedJutsus[k] = v end
    for k, v in pairs(jSub)    do ARK_COMBAT.LearnedJutsus[k] = v end

    local jTai = ply.Ark_TaiJutsus or {}
    for k, v in pairs(jTai) do ARK_COMBAT.LearnedJutsus[k] = v end

    local jKen = ply.Ark_KenJutsus or {}
    for k, v in pairs(jKen) do ARK_COMBAT.LearnedJutsus[k] = v end

    local jKG = ply.Ark_KG_Jutsus or {}
    for k, v in pairs(jKG) do ARK_COMBAT.LearnedJutsus[k] = v end

    local jClass = ply.Ark_ClassJutsus or {}
    for k, v in pairs(jClass) do ARK_COMBAT.LearnedJutsus[k] = v end

    RequestSlotsThrottled()

    if ARK_CLANS and ARK_COMBAT.JutsuDataCache then
        for clanName, clanData in pairs(ARK_CLANS) do
            if clanData.jutsu_tree then
                for key, data in pairs(clanData.jutsu_tree) do
                    ARK_COMBAT.JutsuDataCache[key] = data
                end
            end
        end
    end

    if SUB_JUTSU_TREE and ARK_COMBAT.JutsuDataCache then
        for key, data in pairs(SUB_JUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if TAIJUTSU_TREE and ARK_COMBAT.JutsuDataCache then
        for key, data in pairs(TAIJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if KENJUTSU_TREE and ARK_COMBAT.JutsuDataCache then
        for key, data in pairs(KENJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if KENJUTSU_EXPERT_TREE and ARK_COMBAT.JutsuDataCache then
        for key, data in pairs(KENJUTSU_EXPERT_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if BUKIJUTSU_TREE and ARK_COMBAT.JutsuDataCache then
        for key, data in pairs(BUKIJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if ARK_KEKKEI_GENKAI_TREES and ARK_COMBAT.JutsuDataCache then
        for kgName, tree in pairs(ARK_KEKKEI_GENKAI_TREES) do
            for key, data in pairs(tree) do
                ARK_COMBAT.JutsuDataCache[key] = data
            end
        end
    end

    if CLASS_SKILL_TREES and ARK_COMBAT.JutsuDataCache then
        for _, tree in pairs(CLASS_SKILL_TREES) do
            if tree.jutsus then
                for key, data in pairs(tree.jutsus) do
                    ARK_COMBAT.JutsuDataCache[key] = data
                end
            end
        end
    end
end

hook.Add("Ark_JutsusUpdated", "ArkCombat_RefreshLearned", RefreshLearnedJutsus)
hook.Add("OnSubJutsuUpdated",  "ArkCombat_RefreshLearned", RefreshLearnedJutsus)
hook.Add("OnTaiJutsuUpdated",  "ArkCombat_RefreshLearned", RefreshLearnedJutsus)

net.Receive("ARK_ClientForceCombatHUD", function()

    _G.ARK_HUD_COMBAT_VISIBLE = net.ReadBool()
end)

local materialCache = {}

local function GetJutsuMaterial(iconPath)
    -- cache inconditionnel (y compris materiau en erreur) : evite de
    -- relancer Material() sur fichier manquant a chaque frame
    local m = materialCache[iconPath]
    if m == nil then
        -- MEMES ICONES, MEME REDUCTION QUE DANS L'ARBRE : 59,5 px en 1080p
        -- depuis un fichier de 147. Sans mipmap le trait scintille, et ce HUD
        -- est a l'ecran en permanence.
        --
        -- ET IL CHARGE EN PREMIER. Si les drapeaux font partie de l'identite du
        -- materiau, ce sont deux materiaux distincts et chacun a besoin du sien.
        -- Sinon, le premier chargement gagne — celui-ci, pose des le spawn — et
        -- il imposerait son absence de mipmap a l'arbre, dont le correctif
        -- deviendrait mort. Dans les deux cas il faut le mot ici.
        m = Material(ARK_JutsuIconPath(iconPath))
        materialCache[iconPath] = m
    end
    return m
end

local matJutsuLayer0 = Material("ark_designv2/hud/jutsu_layer0.png", "smooth")
local matJutsuLayer1 = Material("ark_designv2/hud/jutsu_layer1.png", "smooth")
local matLayerBack0  = Material("ark_designv2/hud/layer_back0.png", "smooth")

local CONFIG_SLOT_SIZE = 70
local CONFIG_SLOT_SPACING = 15
local CONFIG_SLOT_MARGIN_BOTTOM = 40

local CONFIG_ICON_SIZE_PERCENT = 0.85
local CONFIG_ICON_OFFSET_Y = 5

local CONFIG_LAYER1_SIZE = 137
local CONFIG_LAYER1_OFFSET_Y = 3

local CONFIG_SPEED_TEXT_OFFSET_Y = 35

local CONFIG_SLOT_NUMBER_OFFSET_X = 10
local CONFIG_SLOT_NUMBER_OFFSET_Y = 5

local CONFIG_CHAKRA_COST_OFFSET_Y = -2

local scale = 1

local function RFS(v) return v * scale end
local function RSX(v) return v * scale end
local function RSY(v) return v * scale end

local function UpdateHudScaling()
    scale = ScrH() / 1080
    surface.CreateFont("ArkCombat_HUD_SlotNumber", { font = "Poppins SemiBold", size = RFS(20), weight = 800, antialias = true })
    surface.CreateFont("ArkCombat_HUD_Speed", {
        font = "Poppins SemiBold",
        size = RFS(20),
        weight = 800,
        antialias = true
    })
    surface.CreateFont("ArkCombat_HUD_ChakraCost", {
        font = "Poppins SemiBold",
        size = RFS(16),
        weight = 700,
        antialias = true
    })
    surface.CreateFont("ArkCombat_HUD_BarIndicator", {
        font = "Poppins SemiBold",
        size = RFS(16),
        weight = 700,
        antialias = true
    })
    surface.CreateFont("ArkCombat_HUD_Cooldown", {
        font = "Poppins SemiBold",
        size = RFS(19),
        weight = 800,
        antialias = true
    })

    -- Annonce du jutsu choisi : le nom net, son ombre douce, son double flou
    -- (entree et sortie), puis le surtitre et son flou. `extended` : les
    -- accents et les macrons (« KŪTON ») sortent de Latin-1.
    surface.CreateFont("ArkCombat_Annonce", {
        font = "Poppins SemiBold", size = RFS(28), weight = 600, antialias = true, extended = true
    })
    surface.CreateFont("ArkCombat_AnnonceOmbre", {
        font = "Poppins SemiBold", size = RFS(28), weight = 600, antialias = true, extended = true,
        blursize = math.max(1, math.floor(RFS(5)))
    })
    surface.CreateFont("ArkCombat_AnnonceFlou", {
        font = "Poppins SemiBold", size = RFS(28), weight = 600, antialias = true, extended = true,
        blursize = math.max(1, math.floor(RFS(9)))
    })
    surface.CreateFont("ArkCombat_AnnonceSur", {
        font = "Poppins", size = RFS(14), weight = 500, antialias = true, extended = true
    })
    surface.CreateFont("ArkCombat_AnnonceSurFlou", {
        font = "Poppins", size = RFS(14), weight = 500, antialias = true, extended = true,
        blursize = math.max(1, math.floor(RFS(4)))
    })

    -- Consignes du jutsu choisi : la touche dans sa pastille, puis ce qu'elle fait.
    surface.CreateFont("ArkCombat_ConsigneTouche", {
        font = "Poppins SemiBold", size = RFS(13), weight = 600, antialias = true, extended = true
    })
    surface.CreateFont("ArkCombat_ConsigneTexte", {
        font = "Poppins", size = RFS(14), weight = 500, antialias = true, extended = true
    })
end

UpdateHudScaling()
hook.Add("OnScreenSizeChanged", "ArkCombatHUD_Scale", UpdateHudScaling)

-- Cache des textes de bind : string concat + upper par slot par frame évités.
local slotActionIds = {}
local slotNumberText = {}
for i = 1, 12 do
    slotActionIds[i] = "combat_slot_" .. i
    slotNumberText[i] = tostring(i)
end
-- Les slots medicaux ont leurs propres touches (7 et 8 par defaut).
local MED = ARK_SLOTS_MEDICAUX
-- Seconde barre (slots 7-12), coupee par defaut : ark_barre2 (sh_combat_barre2.lua).
local BARRE2 = ARK_BARRE2
--- Barre affichee : la 1 tant que la seconde est coupee.
local function BarreActive()
    return BARRE2.Active() and (ARK_COMBAT.ActiveBar or 1) or 1
end
slotActionIds[13], slotNumberText[13] = "combat_slot_medical_1", "7"
slotActionIds[14], slotNumberText[14] = "combat_slot_medical_2", "8"

local slotBindCache = {}

local function GetSlotBindText(slot)
    if not Ark_PlayerKeybinds then return slotNumberText[slot] or tostring(slot) end

    local keyName = Ark_PlayerKeybinds[slotActionIds[slot] or ("combat_slot_" .. slot)]

    local cached = slotBindCache[slot]
    if cached and cached.key == keyName then
        return cached.text
    end

    local text
    if not keyName or keyName == "" then
        text = slotNumberText[slot] or tostring(slot)
    else
        text = string.upper(keyName)
    end
    slotBindCache[slot] = { key = keyName, text = text }
    return text
end
local function RebuildJutsuDataCache()
    if not ARK_COMBAT.JutsuDataCache then ARK_COMBAT.JutsuDataCache = {} end

    if JUTSU_SKILL_TREES then
        for _, tree in pairs(JUTSU_SKILL_TREES) do
            for key, data in pairs(tree) do
                ARK_COMBAT.JutsuDataCache[key] = data
            end
        end
    end

    if ARK_CLANS then
        for _, clanData in pairs(ARK_CLANS) do
            if clanData.jutsu_tree then
                for key, data in pairs(clanData.jutsu_tree) do
                    ARK_COMBAT.JutsuDataCache[key] = data
                end
            end
        end
    end

    if SUB_JUTSU_TREE then
        for key, data in pairs(SUB_JUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if TAIJUTSU_TREE then
        for key, data in pairs(TAIJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if KENJUTSU_TREE then
        for key, data in pairs(KENJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if KENJUTSU_EXPERT_TREE then
        for key, data in pairs(KENJUTSU_EXPERT_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if BUKIJUTSU_TREE then
        for key, data in pairs(BUKIJUTSU_TREE) do
            ARK_COMBAT.JutsuDataCache[key] = data
        end
    end

    if ARK_KEKKEI_GENKAI_TREES then
        for _, tree in pairs(ARK_KEKKEI_GENKAI_TREES) do
            for key, data in pairs(tree) do
                ARK_COMBAT.JutsuDataCache[key] = data
            end
        end
    end

    if CLASS_SKILL_TREES then
        for _, tree in pairs(CLASS_SKILL_TREES) do
            if tree.jutsus then
                for key, data in pairs(tree.jutsus) do
                    ARK_COMBAT.JutsuDataCache[key] = data
                end
            end
        end
    end
end

hook.Add("OnKenJutsuUpdated", "ArkCombat_RefreshLearnedKen", function()
    RebuildJutsuDataCache()
    RefreshLearnedJutsus()
end)

hook.Add("InitPostEntity", "ArkCombat_InitCache_HUD", function()
    if not ARK_COMBAT then ARK_COMBAT = {} end
    RebuildJutsuDataCache()
    RefreshLearnedJutsus()
end)

if LocalPlayer and IsValid(LocalPlayer()) then
    timer.Simple(0.5, function()
        if not IsValid(LocalPlayer()) then return end
        RebuildJutsuDataCache()
        RefreshLearnedJutsus()
        -- RefreshLearnedJutsus appelle deja RequestSlotsThrottled().
        -- L'appel direct ici est devenu redondant apres l'introduction
        -- du debounce + le fait que Refresh fire le request.
    end)
end

local hudCurrentY = nil
local hudCurrentAlpha = 0
local figmaCosts = {}
local figmaCd = {}

-- Constantes hoistées : éviter les allocations Color/string par frame
local COL_SPEED_TEXT   = Color(255, 255, 255, 220)
local COL_BAR_TEXT     = Color(255, 200, 80, 200)
local COL_SILENCED     = Color(100, 100, 100, 255)
local COL_COST_SEL     = Color(0, 0, 0)
local COL_COST_NORM    = Color(255, 255, 255)
local COL_NUM_SEL      = Color(255, 215, 0, 255)
local COL_NUM_NORM     = Color(255, 255, 255, 200)
local COL_BADGE_HEAL   = Color(80, 230, 120)
local COL_BADGE_DMG    = Color(230, 80, 80)
local COL_BADGE_AUTO   = Color(220, 200, 80)
local COL_BADGE_BG     = Color(0, 0, 0, 220)

local lastSpeed, lastSpeedText = nil, ""
local lastBar, lastBarText = nil, ""

local TENSEIGAN_COOLDOWN_KEYS = {
    pupille = "Ark_TenseiganToggle",
    prison = "Ark_TenseiganPrisonCD",
    bouclier = "Ark_TenseiganShieldCD",
}

-- Recharge d'un slot : le temps se lit au dixieme sous la minute (« 29.4s »),
-- en minutes au-dela ; un voile sombre se retire dans le sens des aiguilles
-- d'une montre ; un eclair bref signale la technique de nouveau prete.
-- Rien n'est alloue par frame : chaines en cache, polygones reutilises.
local CD_FLASH      = 0.35   -- duree de l'eclair "prete" (s)
local CD_COST_DIM   = 0.45   -- opacite du cout pendant la recharge
local COL_ICON_CD   = Color(190, 190, 190, 255)
local COL_CD_VOILE  = Color(0, 0, 0, 165)
local COL_CD_BORD   = Color(255, 255, 255, 90)
local COL_CD_OMBRE  = Color(0, 0, 0, 220)

-- 0.1s a 59.9s : 599 chaines faites une fois au chargement.
local cdTxtDixiemes, cdTxtMinutes, cdTxtHeures = {}, {}, {}
for d = 1, 599 do cdTxtDixiemes[d] = string.format("%d.%ds", math.floor(d / 10), d % 10) end

local mceil, mfloor, msin, mcos = math.ceil, math.floor, math.sin, math.cos

local function CooldownText(rem)
    local d = mceil(rem * 10)
    if d <= 599 then return cdTxtDixiemes[d < 1 and 1 or d] end
    local s = mceil(rem)
    if s < 3600 then
        local t = cdTxtMinutes[s]
        if not t then
            t = string.format("%d:%02d", mfloor(s / 60), s % 60)
            cdTxtMinutes[s] = t
        end
        return t
    end
    local m = mceil(rem / 60)
    local t = cdTxtHeures[m]
    if not t then
        t = string.format("%dh%02d", mfloor(m / 60), m % 60)
        cdTxtHeures[m] = t
    end
    return t
end
-- Meme lecture du temps dans le deck du menu.
ARK_COMBAT.CooldownText = CooldownText

-- ── LE REFUS SUR UN SLOT ───────────────────────────────────────────────────
--
-- Lancer un slot en recharge, ou sans assez de chakra, faisait « rien ». Le
-- serveur le signale (ARK_Refus, recu dans cl_ressenti.lua) ; le slot tremble
-- de cote et rougit 0,45 s, et son compte a rebours vire au rouge.
local REFUS_DUREE = 0.45
local refusSlotA = {}
local COL_CD_TEXTE = Color(255, 255, 255, 255)

function ARK_COMBAT.RefuserSlot(slot)
    slot = math.floor(tonumber(slot) or 0)
    if slot < 1 or slot > MED.MAX then return end
    refusSlotA[slot] = RealTime()
end

-- Decalage horizontal et intensite (1 au refus, 0 a la fin).
local function RefusSlot(realSlot, rt)
    local t0 = refusSlotA[realSlot]
    if not t0 then return 0, 0 end
    local k = (rt - t0) / REFUS_DUREE
    if k >= 1 or k < 0 then
        refusSlotA[realSlot] = nil
        return 0, 0
    end
    local i = 1 - k
    return math.sin(k * 40) * RSX(4) * i, i
end

-- ── LE NOM DU JUTSU CHOISI ─────────────────────────────────────────────────
--
-- Choisir un slot fait paraitre le nom de la technique au-dessus de la barre.
-- Il sort du flou en montant, tient un instant, puis repart dans le flou en
-- s'ecartant. Un surtitre dore porte la nature (« KATON » de « Katon : ... »)
-- et le rang, encadre de deux filets. Le temps de l'annonce, le nom prend la
-- place des lignes vitesse / barre, qui s'effacent d'autant.
--
-- Le texte est pose lettre par lettre pour l'interlettrage. Les largeurs se
-- mesurent a l'annonce (et si l'ecran change d'echelle), jamais par image.
local AN_ENTREE, AN_TENUE, AN_SORTIE = 0.28, 0.95, 0.50
local COL_AN_NOM     = Color(255, 255, 255, 255)
local COL_AN_FLOU    = Color(255, 255, 255, 255)
local COL_AN_OMBRE   = Color(0, 0, 0, 255)
local COL_AN_SUR     = Color(232, 168, 72, 255)   -- l'or de la charte ARK_UI
local COL_AN_SURFLOU = Color(232, 168, 72, 255)
local COL_AN_TRAIT   = Color(232, 168, 72, 255)

local annonce = {
    t0 = -1, sortieA = nil, echelle = nil,
    titre = "", sur = "",
    lettres = {}, larg = {}, n = 0, total = 0,
    sLettres = {}, sLarg = {}, sn = 0, stotal = 0,
}

-- La cle REELLEMENT affichee par slot a la derniere image (copie Sharingan,
-- vol Meiton) : c'est son nom qu'on annonce, pas celui du slot equipe.
local cleAffichee = {}

local LETTRE_UTF8 = "[%z\1-\127\194-\244][\128-\191]*"

-- string.upper ne connait que l'ASCII : « Suprême » donnerait « SUPRêME ».
-- Latin-1 et Latin etendu A couvrent nos noms (é, è, ç, œ, ū...).
local function MajLettre(c)
    if #c == 1 then return c:upper() end
    if #c ~= 2 then return c end
    local b1, b2 = c:byte(1, 2)
    local cp = (b1 % 32) * 64 + (b2 % 64)
    local up = cp
    if cp >= 0xE0 and cp <= 0xFE and cp ~= 0xF7 then
        up = cp - 32
    elseif cp == 0xFF then
        up = 0x178
    elseif cp >= 0x100 and cp <= 0x17E and cp ~= 0x131 and cp ~= 0x138 and cp ~= 0x149 then
        -- Paires majuscule/minuscule ; deux plages ont la parite inversee.
        local inverse = (cp >= 0x139 and cp <= 0x148) or cp >= 0x179
        if (cp % 2 == 1) ~= inverse then up = cp - 1 end
    end
    if up == cp then return c end
    return string.char(192 + math.floor(up / 64), 128 + up % 64)
end

local function Majuscules(s)
    return (s:gsub(LETTRE_UTF8, MajLettre))
end

-- « Katon : Boule de Feu » -> « Katon », « Boule de Feu ». Aussi le tiret
-- long (« Mugen – Reclusion »). Un nom sans prefixe reste entier.
local function DecouperNom(nom)
    local a, b = nom:match("^(.-)%s*:%s*(.+)$")
    if not a then a, b = nom:match("^(.-)%s+\226\128\147%s+(.+)$") end
    if a and a ~= "" and #a <= 24 then return a, b end
    return nil, nom
end

local function Mesurer(lettres, larg, texte, police)
    for i = #lettres, 1, -1 do lettres[i], larg[i] = nil, nil end
    surface.SetFont(police)
    -- La largeur d'une espace seule peut revenir nulle : on la deduit.
    local espace = surface.GetTextSize("a a") - surface.GetTextSize("aa")
    local n, total = 0, 0
    for c in texte:gmatch(LETTRE_UTF8) do
        local w = (c == " ") and espace or surface.GetTextSize(c)
        n = n + 1
        lettres[n], larg[n] = c, w
        total = total + w
    end
    return n, total
end

local function Annoncer(jutsuKey)
    local data = jutsuKey and ARK_COMBAT.JutsuDataCache and ARK_COMBAT.JutsuDataCache[jutsuKey]
    local nom = istable(data) and data.name
    if not isstring(nom) or nom == "" then
        annonce.t0 = -1
        return
    end
    local sur, titre = DecouperNom(nom)
    local rang = data.rank
    if isstring(rang) and rang ~= "" then
        sur = sur and (sur .. "  ·  Rang " .. rang) or ("Rang " .. rang)
    end
    annonce.titre = Majuscules(titre)
    annonce.sur = sur and Majuscules(sur) or ""
    annonce.echelle = nil   -- mesure au prochain dessin
    annonce.t0 = RealTime()
    annonce.sortieA = nil
end

-- Deselection : on part tout de suite dans le flou. Deja en partance : rien,
-- sinon la sortie repartirait de zero et le nom reviendrait.
local function AnnonceSortie()
    if annonce.t0 < 0 or annonce.sortieA then return end
    local now = RealTime()
    if now - annonce.t0 >= AN_ENTREE + AN_TENUE then return end
    annonce.sortieA = now
end

local function Poser(lettres, larg, n, total, police, col, cx, cy, ecart)
    local x = cx - (total + ecart * (n - 1)) * 0.5
    for i = 1, n do
        local w = larg[i]
        draw.SimpleText(lettres[i], police, x + w * 0.5, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        x = x + w + ecart
    end
end

-- Dessine l'annonce et rend la place qu'elle prend (0 a 1).
local function DessinerAnnonce(baseY)
    if annonce.t0 < 0 then return 0 end
    local now = RealTime()
    local t = now - annonce.t0

    local s
    if annonce.sortieA then
        s = (now - annonce.sortieA) / AN_SORTIE
    else
        s = (t - AN_ENTREE - AN_TENUE) / AN_SORTIE
    end
    if s >= 1 then
        annonce.t0 = -1
        return 0
    end
    if s < 0 then s = 0 end

    local e = t / AN_ENTREE
    if e > 1 then e = 1 end
    local u = 1 - e
    e = 1 - u * u * u

    if annonce.echelle ~= scale then
        annonce.n, annonce.total = Mesurer(annonce.lettres, annonce.larg, annonce.titre, "ArkCombat_Annonce")
        annonce.sn, annonce.stotal = Mesurer(annonce.sLettres, annonce.sLarg, annonce.sur, "ArkCombat_AnnonceSur")
        annonce.echelle = scale
    end

    -- Le net monte avec l'entree et part vite a la sortie ; le flou est plein
    -- au tout debut, puis revient au milieu de la sortie avant de s'eteindre.
    local net = e * (1 - s) * (1 - s)
    local flou = (1 - e) * 0.75 + 4 * s * (1 - s) * 0.85
    if flou > 1 then flou = 1 end

    local dy = (1 - e) * RSY(10) - s * RSY(8)
    local ecartNom = RSX(2.2) + (1 - e) * RSX(5) + s * RSX(9)
    local ecartSur = RSX(3.5) + (1 - e) * RSX(4) + s * RSX(6)
    local cx = ScrW() * 0.5
    local yNom = baseY - RSY(56) + dy
    local ySur = baseY - RSY(82) + dy

    -- L'ombre douce detache le nom d'un ciel clair ; seulement sous le net.
    if net > 0.01 then
        COL_AN_OMBRE.a = 190 * net
        Poser(annonce.lettres, annonce.larg, annonce.n, annonce.total, "ArkCombat_AnnonceOmbre", COL_AN_OMBRE, cx, yNom + RSY(1), ecartNom)
    end
    if flou > 0.01 then
        COL_AN_FLOU.a = 255 * flou
        Poser(annonce.lettres, annonce.larg, annonce.n, annonce.total, "ArkCombat_AnnonceFlou", COL_AN_FLOU, cx, yNom, ecartNom)
        if annonce.sn > 0 then
            COL_AN_SURFLOU.a = 230 * flou
            Poser(annonce.sLettres, annonce.sLarg, annonce.sn, annonce.stotal, "ArkCombat_AnnonceSurFlou", COL_AN_SURFLOU, cx, ySur, ecartSur)
        end
    end
    if net > 0.01 then
        COL_AN_NOM.a = 255 * net
        Poser(annonce.lettres, annonce.larg, annonce.n, annonce.total, "ArkCombat_Annonce", COL_AN_NOM, cx, yNom, ecartNom)
        if annonce.sn > 0 then
            COL_AN_SUR.a = 235 * net
            Poser(annonce.sLettres, annonce.sLarg, annonce.sn, annonce.stotal, "ArkCombat_AnnonceSur", COL_AN_SUR, cx, ySur, ecartSur)
            -- Deux filets dores encadrent le surtitre.
            local demi = (annonce.stotal + ecartSur * (annonce.sn - 1)) * 0.5
            local lw, gap = RSX(26), RSX(12)
            local ep = math.max(1, mfloor(RSY(1)))
            COL_AN_TRAIT.a = 200 * net
            surface.SetDrawColor(COL_AN_TRAIT)
            surface.DrawRect(cx - demi - gap - lw, ySur - ep * 0.5, lw, ep)
            surface.DrawRect(cx + demi + gap, ySur - ep * 0.5, lw, ep)
        end
    end

    return net > flou and net or flou
end

-- ── LES CONSIGNES DU JUTSU CHOISI ──────────────────────────────────────────
--
-- Beaucoup de techniques ont une seconde commande : relancer, faire exploser,
-- se teleporter, copier, changer de mode. Tant que le slot est choisi, elles
-- s'affichent au-dessus de la barre, une pastille par commande : la touche
-- REELLEMENT liee chez le joueur, dans un cadre dore, puis ce qu'elle fait.
--
-- Elles prennent la place de l'annonce du nom quand celle-ci repart dans le
-- flou, une pastille apres l'autre. Les lignes vitesse / barre restent
-- effacees tant qu'elles sont la. Donnees : cl_combat_instructions.lua
-- (ARK_COMBAT.Consignes). Les largeurs se mesurent a l'arrivee, jamais par image.
local RNDX = include("rndx.lua")

local CO_APRES_NOM = AN_ENTREE + AN_TENUE + 0.22   -- quand le nom est deja flou
local CO_ENTREE, CO_DECALAGE, CO_SORTIE = 0.26, 0.07, 0.18
local CO_MAX = 4

local consignes = {
    t0 = -1, sortieA = nil, n = 0, echelle = nil,
    touches = {}, textes = {}, lTouche = {}, lTexte = {}, lPastille = {}, total = 0,
}

local COL_CO_FOND    = Color(10, 10, 14, 200)
local COL_CO_BORD    = Color(255, 255, 255, 24)
local COL_CO_CLE     = Color(232, 168, 72, 40)
local COL_CO_CLEBORD = Color(232, 168, 72, 210)
local COL_CO_TOUCHE  = Color(240, 186, 98, 255)
local COL_CO_TEXTE   = Color(236, 236, 242, 235)

local function PreparerConsignes(jutsuKey, avecNom)
    consignes.n = 0
    consignes.t0 = -1
    local liste = ARK_COMBAT.Consignes and ARK_COMBAT.Consignes(jutsuKey)
    if not istable(liste) or not liste[1] then return end
    local n = 0
    for i = 1, math.min(#liste, CO_MAX) do
        local c = liste[i]
        if isstring(c.touche) and isstring(c.texte) and c.touche ~= "" and c.texte ~= "" then
            n = n + 1
            consignes.touches[n], consignes.textes[n] = c.touche, c.texte
        end
    end
    consignes.n = n
    if n == 0 then return end
    consignes.echelle = nil
    consignes.sortieA = nil
    -- Avec une annonce du nom, les pastilles prennent sa place quand il part ;
    -- sans, elles arrivent tout de suite.
    consignes.t0 = RealTime() + (avecNom and CO_APRES_NOM or 0)
end

local function ConsignesSortie()
    if consignes.t0 < 0 or consignes.sortieA then return end
    local now = RealTime()
    if now < consignes.t0 then
        consignes.t0 = -1   -- pas encore apparues : rien a faire partir
        return
    end
    consignes.sortieA = now
end

local function MesurerConsignes()
    local padX = RSX(7)
    surface.SetFont("ArkCombat_ConsigneTouche")
    local total = 0
    for i = 1, consignes.n do
        local wt = surface.GetTextSize(consignes.touches[i])
        consignes.lTouche[i] = math.max(RSY(22), wt + padX * 2)
    end
    surface.SetFont("ArkCombat_ConsigneTexte")
    for i = 1, consignes.n do
        local wx = surface.GetTextSize(consignes.textes[i])
        consignes.lTexte[i] = wx
        -- marge gauche + touche + ecart + texte + marge droite
        local w = RSX(4) + consignes.lTouche[i] + RSX(9) + wx + RSX(12)
        consignes.lPastille[i] = w
        total = total + w
    end
    consignes.total = total + RSX(10) * (consignes.n - 1)
    consignes.echelle = scale
end

-- Dessine les pastilles et rend la place qu'elles prennent (0 a 1).
local function DessinerConsignes(baseY)
    if consignes.t0 < 0 or consignes.n == 0 then return 0 end
    local now = RealTime()
    if now < consignes.t0 then return 0 end

    -- Le slot a ete lache par un autre chemin (sortie du mode combat...) : on part.
    if not consignes.sortieA and (ARK_COMBAT.SelectedSlot or 0) == 0 then
        consignes.sortieA = now
    end

    local s = 0
    if consignes.sortieA then
        s = (now - consignes.sortieA) / CO_SORTIE
        if s >= 1 then
            consignes.t0 = -1
            return 0
        end
    end

    if consignes.echelle ~= scale then MesurerConsignes() end

    local h = RSY(30)
    local hCle = RSY(22)
    local cy = baseY - RSY(58)
    local x = ScrW() * 0.5 - consignes.total * 0.5
    local visible = 0

    for i = 1, consignes.n do
        local w = consignes.lPastille[i]
        local e = (now - consignes.t0 - (i - 1) * CO_DECALAGE) / CO_ENTREE
        if e > 0 then
            if e > 1 then e = 1 end
            local u = 1 - e
            e = 1 - u * u * u
            local a = e * (1 - s)
            if a > visible then visible = a end
            local y = cy - h * 0.5 + (1 - e) * RSY(6)

            COL_CO_FOND.a = 200 * a
            RNDX.Draw(RSY(8), x, y, w, h, COL_CO_FOND)
            COL_CO_BORD.a = 24 * a
            RNDX.DrawOutlined(RSY(8), x, y, w, h, COL_CO_BORD, 1)

            local wc = consignes.lTouche[i]
            local xc, yc = x + RSX(4), y + (h - hCle) * 0.5
            COL_CO_CLE.a = 40 * a
            RNDX.Draw(RSY(6), xc, yc, wc, hCle, COL_CO_CLE)
            COL_CO_CLEBORD.a = 210 * a
            RNDX.DrawOutlined(RSY(6), xc, yc, wc, hCle, COL_CO_CLEBORD, 1)
            COL_CO_TOUCHE.a = 255 * a
            draw.SimpleText(consignes.touches[i], "ArkCombat_ConsigneTouche", xc + wc * 0.5, y + h * 0.5,
                COL_CO_TOUCHE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            COL_CO_TEXTE.a = 235 * a
            draw.SimpleText(consignes.textes[i], "ArkCombat_ConsigneTexte", xc + wc + RSX(9), y + h * 0.5,
                COL_CO_TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        x = x + w + RSX(10)
    end

    return visible
end

-- Le choix d'un slot : son nom s'annonce, puis ses consignes s'installent.
local function ChoisirSlot(jutsuKey)
    Annoncer(jutsuKey)
    PreparerConsignes(jutsuKey, annonce.t0 >= 0)
end

local function LacherSlot()
    AnnonceSortie()
    ConsignesSortie()
end

-- Part de recharge restante (1 = vient de commencer). Le debut vient de la
-- reception reseau ; pour une fin lue ailleurs (variable reseau), il est pris
-- la premiere fois qu'on la voit.
local cdVuFin, cdVuDebut = {}, {}
local function CooldownFrac(key, cdEnd, now)
    local starts = ARK_COMBAT.CooldownStart
    local start = starts and starts[key]
    if not (start and start <= now and start < cdEnd and ARK_COMBAT.Cooldowns[key] == cdEnd) then
        local prev = cdVuFin[key]
        if prev ~= cdEnd then
            if not (prev and prev > now and cdEnd <= prev and cdVuDebut[key]) then
                cdVuDebut[key] = now
            end
            cdVuFin[key] = cdEnd
        end
        start = cdVuDebut[key]
    end
    local total = cdEnd - start
    if total <= 0 then return 1 end
    local f = (cdEnd - now) / total
    return f > 1 and 1 or f
end

-- Le voile est decoupe par quart de tour : surface.DrawPoly ne trace que des
-- polygones convexes.
local CD_SEG, QUART, TOUR = 16, math.pi / 2, math.pi * 2
local cdPoints, cdPolys = {}, {}
for q = 1, 4 do
    local pts = {}
    for k = 1, CD_SEG + 2 do pts[k] = { x = 0, y = 0 } end
    cdPoints[q], cdPolys[q] = pts, {}
end

local function DrawCooldownSweep(cx, cy, r, frac)
    if frac <= 0 then return end
    draw.NoTexture()
    surface.SetDrawColor(COL_CD_VOILE)
    local a0 = (1 - frac) * TOUR
    for q = 1, 4 do
        local qb = q * QUART
        if qb > a0 then
            local qa = qb - QUART
            local da = qa > a0 and qa or a0
            local n = mceil((qb - da) / QUART * CD_SEG)
            if n < 1 then n = 1 elseif n > CD_SEG then n = CD_SEG end
            local pts, poly = cdPoints[q], cdPolys[q]
            local c = pts[1]
            c.x, c.y = cx, cy
            poly[1] = c
            for k = 0, n do
                local a = da + (qb - da) * k / n
                local p = pts[k + 2]
                p.x, p.y = cx + msin(a) * r, cy - mcos(a) * r
                poly[k + 2] = p
            end
            for k = n + 3, CD_SEG + 2 do poly[k] = nil end
            surface.DrawPoly(poly)
        end
    end
    if frac < 1 then
        surface.SetDrawColor(COL_CD_BORD)
        surface.DrawLine(cx, cy, cx + msin(a0) * r, cy - mcos(a0) * r)
    end
end

-- Partages avec le menu F4 (cl_combat_interface.lua) : le meme voile, la meme
-- part restante et la meme resolution de la recharge que la barre.
ARK_COMBAT.CooldownFrac = CooldownFrac
ARK_COMBAT.DrawCooldownSweep = DrawCooldownSweep

--- Fin de recharge (et sa cle) de la technique `key` vue dans le slot qui
--- porte `porte` : la copie affichee dans le slot du Sharingan lit la recharge
--- du slot, le Tenseigan la variable reseau de sa technique en cours.
function ARK_COMBAT.FinRecharge(key, porte)
    local cdKey, cdEnd = key, ARK_COMBAT.Cooldowns[key]
    if porte and key ~= porte and (porte == "sub_sharingan" or porte == "uchiha_sharingan") then
        cdKey, cdEnd = porte, ARK_COMBAT.Cooldowns[porte]
    end
    if key == "sub_tenseigan" then
        local ply = LocalPlayer()
        if IsValid(ply) then
            local tech = ply:GetNWString("Ark_TenseiganTech", "pupille")
            cdKey = TENSEIGAN_COOLDOWN_KEYS[tech] or TENSEIGAN_COOLDOWN_KEYS.pupille
            cdEnd = ply:GetNWFloat(cdKey, 0)
        end
    end
    return cdEnd, cdKey
end

-- Slots dessines cette image : les 6 de la barre active, puis les 2 slots
-- medicaux pour qui en a. Tables reutilisees, aucune allocation par image.
local slotsVus, slotsX = {}, {}
local COL_SLOT_MEDICAL = Color(185, 238, 222)

hook.Add("HUDPaint", "ArkCombat_DrawHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if _G.ARK_CINEMA_ACTIVE then return end
    if not _G.ARK_HUD_COMBAT_VISIBLE then return end

    if not ARK_COMBAT or not ARK_COMBAT.JutsuDataCache then return end
    ARK_COMBAT.Cooldowns = ARK_COMBAT.Cooldowns or {}

    local equipped = ARK_COMBAT.EquippedJutsus or {}
    local activeBar = BarreActive()
    local slotOffset = (activeBar == 1) and 0 or 6
    local totalSlots = 6

    local figma = ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled()
    local fx, fy, fs, step
    if figma then fx, fy, fs, step = ArkHUD.CombatLayout() end
    local slotWidth = figma and fs or RSY(CONFIG_SLOT_SIZE)
    local slotHeight = slotWidth
    local spacing = figma and (step-fs) or RSY(CONFIG_SLOT_SPACING)
    local totalWidth = (slotWidth * totalSlots) + (spacing * (totalSlots - 1))

    local startX = figma and fx or (ScrW() - totalWidth) / 2

    -- Les slots medicaux suivent la barre, a une demi-case d'ecart : la barre
    -- reste centree, comme avant, pour tout le monde.
    local nVus = MED.Visible() and totalSlots + 2 or totalSlots
    for i = 1, nVus do
        if i <= totalSlots then
            slotsVus[i] = i + slotOffset
            slotsX[i] = startX + (i - 1) * (slotWidth + spacing)
        else
            slotsVus[i] = MED.PREMIER + (i - totalSlots - 1)
            slotsX[i] = startX + totalWidth + slotWidth * 0.5 + (i - totalSlots - 1) * (slotWidth + spacing)
        end
    end

    local inCombat = _G.ARK_COMBAT_MODE_ACTIVE
    local activeY = figma and fy or ScrH() - slotHeight - RSY(CONFIG_SLOT_MARGIN_BOTTOM)
    local inactiveY = ScrH() - RSY(20)
    local targetY = inCombat and activeY or inactiveY
    local targetAlpha = inCombat and 1 or 0.15

    if not hudCurrentY then hudCurrentY = inactiveY end

    local dt = FrameTime()
    hudCurrentY = Lerp(1 - math.exp(-25 * dt), hudCurrentY, targetY)
    hudCurrentAlpha = Lerp(1 - math.exp(-25 * dt), hudCurrentAlpha, targetAlpha)

    if hudCurrentAlpha < 0.01 then return end

    local startY = hudCurrentY

    surface.SetAlphaMultiplier(hudCurrentAlpha)

    if inCombat then
        local vel = ply:GetVelocity():Length()
        local speed = math.Round(vel)

        if speed ~= lastSpeed then
            lastSpeed = speed
            lastSpeedText = "Vitesse : " .. speed
        end

        -- Le nom du jutsu choisi, puis ses consignes, prennent la place des
        -- deux lignes : elles s'effacent d'autant que l'un ou l'autre est visible.
        local vuNom = DessinerAnnonce(startY)
        local vuConsignes = DessinerConsignes(startY)
        local reste = 1 - (vuNom > vuConsignes and vuNom or vuConsignes)

        if reste > 0.01 then
            COL_SPEED_TEXT.a = 220 * reste
            draw.SimpleText(
                lastSpeedText,
                "ArkCombat_HUD_Speed",
                ScrW() / 2,
                startY - RSY(CONFIG_SPEED_TEXT_OFFSET_Y),
                COL_SPEED_TEXT,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_BOTTOM
            )
        end

        hook.Run("ArkCombat_AfterSpeedText", ply, ScrW() / 2, startY - RSY(CONFIG_SPEED_TEXT_OFFSET_Y), speed)

        if activeBar ~= lastBar then
            lastBar = activeBar
            lastBarText = "Barre " .. tostring(activeBar) .. " / 2"
        end

        -- Une seule barre (ark_barre2 0) : rien a numeroter.
        if reste > 0.01 and BARRE2.Active() then
            COL_BAR_TEXT.a = 200 * reste
            draw.SimpleText(
                lastBarText,
                "ArkCombat_HUD_BarIndicator",
                ScrW() / 2,
                startY - RSY(CONFIG_SPEED_TEXT_OFFSET_Y + 20),
                COL_BAR_TEXT,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_BOTTOM
            )
        end
    end

    local rt = RealTime()

    for i = 1, nVus do
        local realSlot = slotsVus[i]
        local x = slotsX[i] + RefusSlot(realSlot, rt)
        local y = startY
        if ARK_COMBAT.SelectedSlot == realSlot then
             y = y - RSY(15)
        end

        surface.SetDrawColor(realSlot > 12 and COL_SLOT_MEDICAL or color_white)
        surface.SetMaterial(figma and (ARK_COMBAT.SelectedSlot == realSlot and ArkHUD.Materials.skillOuter or ArkHUD.Materials.skillEmpty) or matJutsuLayer0)
        surface.DrawTexturedRect(x, y, slotWidth, slotHeight)
    end

    -- Lectures NW hoistées hors de la boucle : elles étaient relues 6x par frame
    local nwCopiedJutsu = ply:GetNWString("Sharingan_CopiedJutsuID", "")
    local nwStolenID    = ply:GetNWString("Meiton_StolenID", "")
    local nwStolenSlot  = ply:GetNWInt("Meiton_StolenSlot", 0)
    local nwMeitonLock  = ply:GetNWBool("Meiton_Locked", false)
    local nwSilenced    = ply:GetNWBool("Ark_Jutsu_Silenced", false)
    local now   = CurTime()
    local ombre = math.max(1, mfloor(RSY(1.5)))

    -- 18/12 (FPS) : un seul effacement du masque pour toute la barre, au lieu d'un par icone. Les ronds ne se
    -- touchent pas (pas de 94 pour un rond de 27 en 1080p, tremblement du refus 4 au plus) : chaque dessin masque
    -- d'un slot reste dans son rond, l'image ne change pas. Memes calculs que pour l'icone, au bit pres.
    if figma then
        local iconSize = slotWidth * 0.78
        local demi = (slotWidth - iconSize) / 2
        ArkHUD.StencilCirclesBegin()
        for i = 1, nVus do
            local realSlot = slotsVus[i]
            local x = slotsX[i] + RefusSlot(realSlot, rt)
            local y = startY
            if ARK_COMBAT.SelectedSlot == realSlot then
                y = y - RSY(15)
            end
            ArkHUD.StencilCirclesAdd(x + demi + iconSize / 2, y + demi + iconSize / 2, iconSize/2)
        end
        ArkHUD.StencilCirclesEnd()
    end

    for i = 1, nVus do
        local realSlot = slotsVus[i]
        local dxRefus, rouge = RefusSlot(realSlot, rt)
        local x = slotsX[i] + dxRefus
        local y = startY
        if ARK_COMBAT.SelectedSlot == realSlot then
             y = y - RSY(15)
        end

        local jutsuKey = equipped[realSlot]

        if (jutsuKey == "sub_sharingan" or jutsuKey == "uchiha_sharingan") and nwCopiedJutsu ~= "" then
            jutsuKey = nwCopiedJutsu
        end

        if nwMeitonLock
            and nwStolenID ~= ""
            and jutsuKey == "meiton_capture"
            and (nwStolenSlot <= 0 or realSlot == nwStolenSlot) then
            jutsuKey = nwStolenID
        end
        cleAffichee[realSlot] = jutsuKey

        local chakraCost
        figmaCosts[i] = nil
        figmaCd[i] = false
        if jutsuKey then
            local jutsuData = ARK_COMBAT.JutsuDataCache[jutsuKey]
            local level = ARK_COMBAT.LearnedJutsus and ARK_COMBAT.LearnedJutsus[jutsuKey]

            if jutsuData and level and jutsuData.levels and jutsuData.levels[level] then
                chakraCost = jutsuData.levels[level].chakra_cost
                -- Regle en pourcentage du chakra max au panel : le cout reel du joueur.
                local pct = ARK_EQ and ARK_EQ.Values and tonumber(ARK_EQ.Values[ClePct(jutsuKey, level)])
                if pct and pct > 0 then
                    chakraCost = math.floor(ply:GetNWInt("Ark_MaxChakra", 0) * math.min(pct, 100) / 100 + 0.5)
                end
            end
        end

        if jutsuKey then
            local jutsuData = ARK_COMBAT.JutsuDataCache[jutsuKey]

            local cdEnd, cdKey = ARK_COMBAT.Cooldowns[jutsuKey], jutsuKey
            -- Copie affichee dans le slot du Sharingan : la recharge de la version
            -- personnelle du copieur ne la concerne pas, on montre celle du slot.
            local porte = equipped[realSlot]
            if jutsuKey ~= porte and (porte == "sub_sharingan" or porte == "uchiha_sharingan") then
                cdKey = porte
                cdEnd = ARK_COMBAT.Cooldowns[porte]
            end
            if jutsuKey == "sub_tenseigan" then
                local tech = ply:GetNWString("Ark_TenseiganTech", "pupille")
                cdKey = TENSEIGAN_COOLDOWN_KEYS[tech] or TENSEIGAN_COOLDOWN_KEYS.pupille
                cdEnd = ply:GetNWFloat(cdKey, 0)
            end
            local cdRem = cdEnd and (cdEnd - now) or -CD_FLASH
            local surCd = cdRem > 0
            local eclair = (not surCd and cdRem > -CD_FLASH) and (1 + cdRem / CD_FLASH) or 0
            figmaCd[i] = surCd

            -- Sans icone, le temps se lit au centre du slot.
            local tx, ty = x + slotWidth / 2, y + slotHeight / 2
            if jutsuData and jutsuData.icon then
                -- Pupille unique : le slot sharingan affiche le logo du MS
                -- accordé (sinon le tomoé) et TOURNE quand la pupille est active.
                local iconPath = jutsuData.icon
                local spin = false
                if jutsuKey == "sub_sharingan" and ARK_SharinganSlotIcon then
                    local p, act = ARK_SharinganSlotIcon(LocalPlayer())
                    if p then iconPath = p end
                    spin = act
                end

                local silColor = nwSilenced and COL_SILENCED or (surCd and COL_ICON_CD or color_white)
                surface.SetDrawColor(silColor)
                surface.SetMaterial(GetJutsuMaterial(iconPath))
                local iconSize = slotWidth * (figma and 0.78 or CONFIG_ICON_SIZE_PERCENT)
                local iconX = x + (slotWidth - iconSize) / 2
                local iconY = figma and (y + (slotWidth-iconSize)/2) or y + RSY(CONFIG_ICON_OFFSET_Y)
                tx, ty = iconX + iconSize / 2, iconY + iconSize / 2
                if figma then render.SetStencilEnable(true) end
                if spin then
                    surface.DrawTexturedRectRotated(tx, ty, iconSize, iconSize, RealTime() * 60)
                else
                    surface.DrawTexturedRect(iconX, iconY, iconSize, iconSize)
                end
                -- Voile et eclair restent dans l'icone : cercle du masque en
                -- figma, rectangle de decoupe sinon.
                if surCd or eclair > 0 or rouge > 0 then
                    if not figma then
                        render.SetScissorRect(iconX, iconY, iconX + iconSize, iconY + iconSize, true)
                    end
                    if surCd then
                        DrawCooldownSweep(tx, ty, figma and (iconSize / 2 + 1) or (iconSize * 0.75),
                            CooldownFrac(cdKey, cdEnd, now))
                    elseif eclair > 0 then
                        draw.NoTexture()
                        surface.SetDrawColor(255, 255, 255, 150 * eclair)
                        surface.DrawRect(iconX, iconY, iconSize, iconSize)
                    end
                    if rouge > 0 then
                        draw.NoTexture()
                        surface.SetDrawColor(230, 40, 40, 150 * rouge)
                        surface.DrawRect(iconX, iconY, iconSize, iconSize)
                    end
                    if not figma then render.SetScissorRect(0, 0, 0, 0, false) end
                end
                if figma then ArkHUD.StencilEnd() end
            end

            if surCd then
                local txt = CooldownText(cdRem)
                draw.SimpleText(txt, "ArkCombat_HUD_Cooldown", tx + ombre, ty + ombre,
                    COL_CD_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                COL_CD_TEXTE.g = 255 - 190 * rouge
                COL_CD_TEXTE.b = 255 - 190 * rouge
                draw.SimpleText(txt, "ArkCombat_HUD_Cooldown", tx, ty,
                    COL_CD_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if chakraCost and figma then
                figmaCosts[i] = chakraCost
            elseif chakraCost then
                local textColor = (ARK_COMBAT.SelectedSlot == realSlot) and COL_COST_SEL or COL_COST_NORM
                if surCd then surface.SetAlphaMultiplier(hudCurrentAlpha * CD_COST_DIM) end
                draw.SimpleText(
                    tostring(chakraCost),
                    "ArkCombat_HUD_ChakraCost",
                    x + slotWidth / 2,
                    y + slotHeight - RSY(CONFIG_CHAKRA_COST_OFFSET_Y),
                    textColor,
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_TOP
                )
                if surCd then surface.SetAlphaMultiplier(hudCurrentAlpha) end
            end

            local badge, badgeCol
            if jutsuKey == "sub_petale_rose" then
                local mode = ply:GetNWString("Ark_HanaMode", "auto")
                if mode == "heal" then
                    badge, badgeCol = "♥", COL_BADGE_HEAL
                elseif mode == "damage" then
                    badge, badgeCol = "☠", COL_BADGE_DMG
                else
                    badge, badgeCol = "A", COL_BADGE_AUTO
                end
            elseif ARK_JUTSU_MODE and ARK_JUTSU_MODE.EstATiroir(jutsuKey) then
                -- Meme badge, meme place : le joueur lit le tiroir d'une
                -- technique a l'autre sans apprendre un second vocabulaire.
                local b, m = ARK_JUTSU_MODE.Badge(ply, jutsuKey)
                badge = b
                badgeCol = (m == "heal") and COL_BADGE_HEAL or COL_BADGE_DMG
            end

            if badge then
                local bSize = RSY(22)
                local bX = x + (slotWidth - bSize) / 2
                local bY = y - bSize - RSY(4)
                draw.RoundedBox(bSize / 2, bX, bY, bSize, bSize, COL_BADGE_BG)
                draw.SimpleText(badge, "ArkCombat_HUD_SlotNumber",
                    bX + bSize / 2, bY + bSize / 2,
                    badgeCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

    end

    for i = 1, nVus do
        local realSlot = slotsVus[i]
        local x = slotsX[i] + RefusSlot(realSlot, rt)
        local y = startY
        if ARK_COMBAT.SelectedSlot == realSlot then
             y = y - RSY(15)
        end

        local overlaySize = figma and slotWidth or RSY(CONFIG_LAYER1_SIZE)
        local overlayX = x - (overlaySize - slotWidth) / 2
        local overlayY = y - (overlaySize - slotHeight) / 2 + (figma and 0 or RSY(CONFIG_LAYER1_OFFSET_Y))

        surface.SetDrawColor(color_white)
        if not figma or ARK_COMBAT.SelectedSlot == realSlot then
            surface.SetMaterial(figma and ArkHUD.Materials.skillOverlay or matJutsuLayer1)
            surface.DrawTexturedRect(overlayX, overlayY, overlaySize, overlaySize)
        end
        -- Le badge est peint après le cercle de sélection, jamais sous lui.
        if figma and figmaCosts[i] then
            if figmaCd[i] then surface.SetAlphaMultiplier(hudCurrentAlpha * CD_COST_DIM) end
            ArkHUD.DrawCombatCost(x, y, slotWidth, figmaCosts[i])
            if figmaCd[i] then surface.SetAlphaMultiplier(hudCurrentAlpha) end
        end
    end

    for i = 1, nVus do
        local realSlot = slotsVus[i]
        local x = slotsX[i] + RefusSlot(realSlot, rt)
        local y = startY
        if ARK_COMBAT.SelectedSlot == realSlot then
            y = y - RSY(15)
        end

        local numColor = (ARK_COMBAT.SelectedSlot == realSlot)
            and COL_NUM_SEL
            or COL_NUM_NORM

        draw.SimpleText(GetSlotBindText(i <= totalSlots and i or realSlot), "ArkCombat_HUD_SlotNumber",
            x + RSX(CONFIG_SLOT_NUMBER_OFFSET_X),
            y + RSY(CONFIG_SLOT_NUMBER_OFFSET_Y),
            numColor,
            TEXT_ALIGN_LEFT,
            TEXT_ALIGN_TOP
        )
    end

    surface.SetAlphaMultiplier(1)
end)

-- PRIS DANS LES POINGS DU HAKKE ? L'etat de la salle (cl_hyuga_hakke.lua)
-- arrive au moment exact de la fin ; le drapeau reseau, seulement en repli.
local function HakkeBloque(lp)
    if ARK_HakkeTientLocal then return ARK_HakkeTientLocal() end
    return lp:GetNWBool("Hyuga_Hakke64Active", false) or lp:GetNWBool("Hyuga_Hakke128Active", false)
end

local lastSelectTime = 0
hook.Add("ArkCombat_SelectJutsuSlot", "ArkCombat_HandleJutsuSelection", function(slotNumber)
    if LocalPlayer():GetNWBool("IsStunned", false) then return end
    if HakkeBloque(LocalPlayer()) then return end
    if not _G.ARK_COMBAT_MODE_ACTIVE then return end
    if not ARK_COMBAT or not ARK_COMBAT.EquippedJutsus then return end

    local activeBar = BarreActive()
    -- 1 a 6 : slot de la barre active ; 13 et 14 : les slots medicaux, tels quels.
    local realSlot = MED.EstSlot(slotNumber) and slotNumber
        or slotNumber + ((activeBar == 1) and 0 or 6)

    local hasJutsu = ARK_COMBAT.EquippedJutsus[realSlot] ~= nil

    local fastComboBypass = input.IsMouseDown(MOUSE_RIGHT)
        and hasJutsu
        and ARK_COMBAT.SelectedSlot ~= realSlot

    if CurTime() - lastSelectTime < 0.1 and not fastComboBypass then return end

    lastSelectTime = CurTime()

    if ARK_COMBAT.SelectedSlot == realSlot then

        ARK_COMBAT.SelectedSlot = 0
        ARK_COMBAT.JutsuMode = false
        net.Start("ArkCombat_ExitJutsuMode")
        net.SendToServer()
        surface.PlaySound("slayn/arkaia/arkaia_x/select.wav")
        LacherSlot()
    else

        if hasJutsu then
            ARK_COMBAT.SelectedSlot = realSlot
            ARK_COMBAT.JutsuMode = true
            net.Start("ArkCombat_EnterJutsuMode")
            net.WriteUInt(realSlot, 4)
            -- La technique qu'on VOIT dans ce slot : la barre modifiee au menu
            -- part en differe, le serveur aligne ce slot sans l'attendre.
            net.WriteString(ARK_COMBAT.EquippedJutsus[realSlot] or "")
            net.SendToServer()
            surface.PlaySound("slayn/arkaia/arkaia_x/select.wav")
            ChoisirSlot(cleAffichee[realSlot] or ARK_COMBAT.EquippedJutsus[realSlot])
        end
    end
end)

net.Receive("ArkCombat_SyncBar", function()
    local serverBar = net.ReadUInt(2)
    if serverBar >= 1 and serverBar <= 2 then
        if ARK_COMBAT.ActiveBar ~= serverBar then
            ARK_COMBAT.ActiveBar = serverBar
            hook.Run("ArkCombat_BarChanged", serverBar)
        end
    end
end)

-- SECONDE BARRE COUPEE EN LIGNE (ark_barre2 0, relu toutes les 2 s) : on
-- revient sur la barre 1, et une technique choisie dans la barre 2 est lachee.
-- Le serveur a deja mis ses slots de cote et renvoye la barre.
hook.Add("ArkCombat_Barre2", "ArkCombat_HUD_Barre2", function(actif)
    if actif then return end
    if BARRE2.EstSlot(ARK_COMBAT.SelectedSlot) then
        ARK_COMBAT.SelectedSlot = 0
        ARK_COMBAT.JutsuMode = false
        net.Start("ArkCombat_ExitJutsuMode")
        net.SendToServer()
        LacherSlot()
    end
    if (ARK_COMBAT.ActiveBar or 1) ~= 1 then
        ARK_COMBAT.ActiveBar = 1
        hook.Run("ArkCombat_BarChanged", 1)
    end
end)

local lastBarSwitchTime = 0
function ARK_COMBAT.SwitchBar()
    -- Une seule barre : la touche « Changer de deck » ne fait rien.
    if not BARRE2.Active() then
        ARK_COMBAT.ActiveBar = 1
        return
    end
    if CurTime() - lastBarSwitchTime < 0.3 then return end
    lastBarSwitchTime = CurTime()

    if ARK_COMBAT.SelectedSlot ~= 0 then
        ARK_COMBAT.SelectedSlot = 0
        ARK_COMBAT.JutsuMode = false
        net.Start("ArkCombat_ExitJutsuMode")
        net.SendToServer()
        LacherSlot()
    end

    local newBar = (ARK_COMBAT.ActiveBar == 1) and 2 or 1
    ARK_COMBAT.ActiveBar = newBar

    -- La barre voulue, pas « change » : un envoi perdu ne peut plus inverser la
    -- barre du client et celle du serveur.
    net.Start("ArkCombat_SwitchBar")
        net.WriteUInt(newBar, 2)
    net.SendToServer()

    hook.Run("ArkCombat_BarChanged", newBar)

    surface.PlaySound("slayn/arkaia/arkaia_x/select.wav")
end

local lastJutsuClick = 0
local rightWasDown = false
local prevSlotWhileRightDown = nil

-- ENCHAINER SANS PERDRE D'APPUI (21/11/2026) : memes reglages que le serveur (sv_combat_menu.lua), repliques.
-- Garde anti-spam 0,15 s (0,2 avant) ; un appui refuse par elle part des qu'elle est passee, s'il a moins de
-- ark_jutsu_appui_garde secondes et que le joueur n'a pas change de technique entre-temps.
local cvAntiSpam = CreateConVar("ark_jutsu_antispam", "0.15", FCVAR_REPLICATED,
    "Delai minimum entre deux lancements de technique (s)", 0.05, 1)
local cvAppuiGarde = CreateConVar("ark_jutsu_appui_garde", "0.3", FCVAR_REPLICATED,
    "Duree pendant laquelle un appui fait trop tot est garde puis rejoue (s, 0 = jamais)", 0, 1)
local appuiEnAttente = nil

local function EnvoyerLancement(slot)
    net.Start("ArkCombat_TriggerActiveJutsu")
    net.WriteUInt(slot, 4)
    net.WriteString(ARK_COMBAT.EquippedJutsus and ARK_COMBAT.EquippedJutsus[slot] or "")
    net.SendToServer()
    lastJutsuClick = CurTime()
end

hook.Add("Think", "ArkCombat_LaunchSelectedJutsu", function()
    if appuiEnAttente then
        local a = appuiEnAttente
        if CurTime() - a.t > cvAppuiGarde:GetFloat() or not ARK_COMBAT.JutsuMode
            or (ARK_COMBAT.SelectedSlot or 0) ~= a.slot
            or LocalPlayer():GetNW2Bool("ArkInv_On", false)
            or vgui.CursorVisible() or gui.IsGameUIVisible() or (chat and chat.IsOpen and chat.IsOpen()) then
            appuiEnAttente = nil
        elseif CurTime() - lastJutsuClick >= cvAntiSpam:GetFloat() then
            appuiEnAttente = nil
            EnvoyerLancement(a.slot)
        end
    end

    local rightDown = input.IsMouseDown(MOUSE_RIGHT)
    local wasDown = rightWasDown
    rightWasDown = rightDown
    -- En forme d'invocation (Gamabunta, Katsuyu geante...), le clic droit est le coup special de la
    -- forme : il ne relance pas la technique du slot selectionne.
    if rightDown and LocalPlayer():GetNW2Bool("ArkInv_On", false) then
        prevSlotWhileRightDown = ARK_COMBAT.SelectedSlot or 0
        return
    end

    local slot = ARK_COMBAT.SelectedSlot or 0

    if not rightDown then
        prevSlotWhileRightDown = slot
        return
    end

    local risingEdge = not wasDown
    local slotJustChanged = wasDown and prevSlotWhileRightDown ~= nil and slot ~= prevSlotWhileRightDown

    local shouldFire = risingEdge or (slotJustChanged and slot > 0)

    if not shouldFire then
        prevSlotWhileRightDown = slot
        return
    end

    if not ARK_COMBAT.JutsuMode then
        prevSlotWhileRightDown = slot
        return
    end
    if slot == 0 then
        prevSlotWhileRightDown = slot
        return
    end

    if LocalPlayer():GetNWBool("IsNarutoRunning", false) then
        prevSlotWhileRightDown = slot
        return
    end

    local lp = LocalPlayer()
    if lp:GetNWBool("IsStunned", false) then
        local jKey = (slot > 0 and ARK_COMBAT.EquippedJutsus) and ARK_COMBAT.EquippedJutsus[slot] or nil
        if jKey ~= "eclaireur_fumigene" then
            prevSlotWhileRightDown = slot
            return
        end
    end

    if HakkeBloque(LocalPlayer()) then
        prevSlotWhileRightDown = slot
        return
    end

    if vgui.CursorVisible() or gui.IsGameUIVisible() or (chat and chat.IsOpen and chat.IsOpen()) then
        prevSlotWhileRightDown = slot
        return
    end
    if CurTime() - lastJutsuClick < cvAntiSpam:GetFloat() then
        if cvAppuiGarde:GetFloat() > 0 then appuiEnAttente = { slot = slot, t = CurTime() } end
        prevSlotWhileRightDown = slot
        return
    end

    appuiEnAttente = nil
    EnvoyerLancement(slot)
    prevSlotWhileRightDown = slot
end)

local lastHanaToggle = 0
hook.Add("Think", "ArkCombat_HanaToggleMode", function()
    if not ARK_COMBAT.JutsuMode then return end
    if ARK_COMBAT.SelectedSlot == 0 then return end
    if not input.IsKeyDown(KEY_E) then return end
    if vgui.CursorVisible() or gui.IsGameUIVisible() or (chat and chat.IsOpen and chat.IsOpen()) then return end
    if CurTime() - lastHanaToggle < 0.4 then return end

    local jKey = (ARK_COMBAT.EquippedJutsus or {})[ARK_COMBAT.SelectedSlot]

    -- LES TECHNIQUES A TIROIR GENERIQUES (soin OU degats, reglage garde sur la
    -- fiche) : le Komyoton en premier. Le geste est le meme que les Petales,
    -- mais le reglage vit dans ark_core/jutsu_mode et survit a la session.
    if ARK_JUTSU_MODE and ARK_JUTSU_MODE.EstATiroir(jKey) then
        lastHanaToggle = CurTime()
        ARK_JUTSU_MODE.Basculer(jKey)
        -- Le son vient du serveur : lui seul sait si la bascule a pris.
        return
    end

    -- Meme geste, deux techniques a tiroirs : le slot selectionne, E fait
    -- defiler. Le Tenseigan s'y branche parce qu'il porte plusieurs techniques
    -- sur un seul slot, exactement comme les Petales.
    if jKey == "sub_petale_rose" then
        lastHanaToggle = CurTime()
        net.Start("ARK_HanaToggleMode")
        net.SendToServer()
        surface.PlaySound("ui/buttonclick.wav")
        return
    end

    if jKey == "sub_tenseigan" then
        lastHanaToggle = CurTime()
        net.Start("ARK_Tenseigan_Cycle")
        net.SendToServer()
        -- Le retour sonore vient du serveur (message FX) : lui seul sait si le
        -- changement a ete accepte.
        return
    end

    -- Spheres gravitationnelles : meme geste, sept pouvoirs sur un slot. Le
    -- serveur tient la position ; le libelle courant s'affiche au-dessus de la
    -- barre (cl_ohirume_hud.lua).
    if jKey == "sub_ohirume" then
        lastHanaToggle = CurTime()
        net.Start("ARK_Ohirume_Cycle")
        net.SendToServer()
        surface.PlaySound("ui/buttonclick.wav")
        return
    end
end)

net.Receive("ArkCombat_ExitJutsuMode", function()
    if ARK_COMBAT.JutsuMode or ARK_COMBAT.SelectedSlot ~= 0 then
        ARK_COMBAT.SelectedSlot = 0
        ARK_COMBAT.JutsuMode = false
        surface.PlaySound("slayn/arkaia/arkaia_jutsu/jutsu_enabled.wav")
    end
end)

print("[ArkCombat] cl_combat_hud.lua chargé.")

-- Technique en main des joueurs que NOTRE pupille voit, rangee par UserID : le
-- serveur ne l'envoie qu'aux porteurs (sv_combat_menu.lua, Montrer).
local techniquesVues = {}

net.Receive("Ark_Sharingan_EnemyState", function()
    if net.ReadBool() then techniquesVues = {} end
    for _ = 1, net.ReadUInt(8) do
        local id = net.ReadUInt(16)
        techniquesVues[id] = net.ReadString()
    end
end)

function ARK_TechniqueVue(cible)
    return techniquesVues[cible:UserID()] or ""
end

local sharinganTargetCache = {}
local sharinganCacheTime = 0

local sharinganMatCache = {}

-- CE QU'ON NE VOIT PAS NE MONTRE PAS SA TECHNIQUE. Les invisibilites
-- (ARK_IsPlayerInvisible), mais aussi le mode staff et les autres dimensions
-- (meme liste que ARK_HyugaHorsDeVue, qui n'existe que cote serveur), et tout
-- joueur masque par SetNoDraw. Le staff en mode staff montrait son icone
-- (report du 5 octobre 2026).
local function CacheALaVue(t)
    return (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(t))
        or t:GetNWBool("ARK_InStaffMode", false)
        or t:GetNWBool("Ark_KamuiActive", false)
        or t:GetNWBool("InMugenRealm", false)
        or t:GetNoDraw()
end

hook.Add("HUDPaint", "Sharingan_SeeEnemyJutsu", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local sharinganActive = ply:GetNWBool("SharinganActive", false)
    local sasukeMSActive = ply:GetNWBool("Ark_SasukeMSJ_Active", false)
    local indraMSActive = ply:GetNWBool("Ark_IndraMSJ_Active", false)
    if not sharinganActive and not sasukeMSActive and not indraMSActive then return end

    local now = CurTime()
    if now - sharinganCacheTime > 0.5 then
        sharinganCacheTime = now
        sharinganTargetCache = {}
        local eyePos = ply:EyePos()
        local visR = math.max(
            ply:GetNWFloat("Sharingan_VisionRange", 0),
            ply:GetNWFloat("Ark_SasukeMSJ_VisionRange", 0),
            ply:GetNWFloat("Ark_IndraMSJ_VisionRange", 0)
        )
        if visR <= 0 then visR = 1000 end
        local visSqr = visR * visR
        for _, target in ipairs(player.GetAll()) do
            if IsValid(target) and target ~= ply and target:Alive()
                -- Un joueur invisible, staff ou masque ne trahit pas sa technique.
                and not CacheALaVue(target)
                and eyePos:DistToSqr(target:EyePos()) <= visSqr
                and (target:GetNWBool("InCombatMode", false) or target:GetNWBool("CombatMenuOpen", false)) then

                local jutsuKey = ARK_TechniqueVue(target)
                if jutsuKey ~= "" then
                    sharinganTargetCache[#sharinganTargetCache + 1] = target
                end
            end
        end
    end

    if #sharinganTargetCache == 0 then return end

    local eyePos = ply:EyePos()
    local aimVec = ply:GetAimVector()

    for _, target in ipairs(sharinganTargetCache) do
        if not IsValid(target) then continue end
        -- La liste date d'une demi-seconde : on revérifie a chaque image.
        if CacheALaVue(target) then continue end

        local toTarget = (target:GetShootPos() - eyePos):GetNormalized()
        if aimVec:Dot(toTarget) < 0.5 then continue end

        local jutsuKey = ARK_TechniqueVue(target)
        if jutsuKey == "" or not ARK_COMBAT.JutsuDataCache or not ARK_COMBAT.JutsuDataCache[jutsuKey] then continue end

        local data = ARK_COMBAT.JutsuDataCache[jutsuKey]
        if not data.icon then continue end

        local attachmentPos = target:GetShootPos() + Vector(0, 0, 15)
        local screenPos = attachmentPos:ToScreen()
        if not screenPos.visible then continue end

        local mat = sharinganMatCache[data.icon]
        if not mat then
            local matPath = data.icon
            if not string.EndsWith(matPath, ".png") and not string.EndsWith(matPath, ".vtf") then
                matPath = matPath .. ".png"
            end
            mat = Material(matPath, "smooth")
            sharinganMatCache[data.icon] = mat
        end

        local iconSize = RSY(48)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(screenPos.x - iconSize / 2, screenPos.y - iconSize / 2, iconSize, iconSize)
    end
end)

