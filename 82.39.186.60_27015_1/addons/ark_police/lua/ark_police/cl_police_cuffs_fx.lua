-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_cuffs_fx.lua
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

-- Menottes VISIBLES aux poignets d'un joueur menotté, pour tous les clients.
--
-- Perf (cf. OPTIMISATION.md) :
--   • Active Set 5Hz sur la NWBool plutôt qu'une lecture par frame (§6).
--   • Cull distance cosmétique en PREMIÈRE ligne du hook de rendu (§5).
--   • Index d'os caché par (joueur, model) avec sentinelle `false` (§2).
--   • GetBoneMatrix mémoïsé par frame : un seul appel même pour deux poignets.
--   • ClientsideModel créé une fois, détruit à la libération / au loin.

if not CLIENT then return end

local CUFF_MDL = "models/slayn/arkaia/arkaia_men/arkaia_men3.mdl"
-- Tant que le modele n'est pas dans un item workshop souscrit, on n'affiche
-- RIEN plutot qu'un ERROR : le gameplay (laisse, blocages, HUD) reste entier.
local CUFF_OK = file.Exists(CUFF_MDL, "GAME")

-- L'origine du modèle est le milieu de la chaîne et son axe long est le Z
-- local : on l'ancre donc AU MILIEU DES DEUX POIGNETS, orienté d'un poignet à
-- l'autre. Ancrer sur une seule main donnerait des menottes de travers.
local BONE_R = "ValveBiped.Bip01_R_Hand"
local BONE_L = "ValveBiped.Bip01_L_Hand"

-- ── Active Set : qui est menotté (scan 5Hz, jamais de NW par frame) ─────────
local cuffed = {}

-- ark_fxscan peut charger après nous : on met en file d'attente si besoin.
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(kind)
    return function(...)
        table.insert(ARK_FxScan._pending, { kind = kind, args = { ... } })
    end
end
ARK_FxScan.RegisterBool = ARK_FxScan.RegisterBool or _fxstub("bool")

-- ── ClientsideModel par joueur ──────────────────────────────────────────────
local props = {}

local function DestroyProp(ply)
    local p = props[ply]
    if p then
        if IsValid(p) then p:Remove() end
        props[ply] = nil
    end
end

local function EnsureProp(ply)
    if not CUFF_OK then return nil end
    local p = props[ply]
    if IsValid(p) then return p end
    p = ClientsideModel(CUFF_MDL, RENDERGROUP_OPAQUE)
    if not IsValid(p) then return nil end   -- ClientsideModel peut renvoyer NULL
    p:SetNoDraw(true)
    props[ply] = p
    return p
end

-- Aucun argument nil : la file d'attente de fxscan est rejouee via unpack(),
-- qui s'arreterait au premier trou et perdrait le callback suivant.
ARK_FxScan.RegisterBool("Ark_Cuffed", cuffed,
    function() end,
    function(ply)
        DestroyProp(ply)   -- libéré (ou joueur parti) : on ne paie plus rien
    end)

hook.Add("EntityRemoved", "ArkPolice_Cuffs_Purge", function(ent)
    if props[ent] then DestroyProp(ent) end
    cuffed[ent] = nil
end)

-- ── Os : index cachés par (joueur, model), sentinelle false si absent ───────
local function BoneIndices(ply)
    local cache = ply._ArkCuffBone
    if not cache or cache._model ~= ply:GetModel() then
        cache = { _model = ply:GetModel() }
        ply._ArkCuffBone = cache
    end
    if cache.r == nil then cache.r = ply:LookupBone(BONE_R) or false end
    if cache.l == nil then cache.l = ply:LookupBone(BONE_L) or false end
    return cache.r or nil, cache.l or nil
end

-- Positions des deux poignets, mémoïsées par frame (un seul GetBoneMatrix par
-- os et par frame même si plusieurs effets les demandent).
local function WristPositions(ply, idxR, idxL)
    local c = ply._ArkCuffBoneM
    local frame = FrameNumber()
    if c and c.frame == frame then return c.r, c.l end

    local mR = ply:GetBoneMatrix(idxR)
    local mL = idxL and ply:GetBoneMatrix(idxL)
    if not mR then return nil end

    c = c or {}
    c.frame = frame
    c.r = mR:GetTranslation()
    c.l = mL and mL:GetTranslation() or nil
    -- L'angle du poignet droit ne sert QUE dans la branche "un seul poignet"
    -- (quasi jamais) : on garde la matrice, l'angle est calcule a la demande.
    c.mR = mR
    c.angR = nil
    ply._ArkCuffBoneM = c
    return c.r, c.l
end

-- Angle du poignet droit, calcule au premier besoin de la frame seulement.
local function WristAngleR(ply)
    local c = ply._ArkCuffBoneM
    if not c or not c.mR then return nil end
    c.angR = c.angR or c.mR:GetAngles()
    return c.angR
end

-- ── Rendu ───────────────────────────────────────────────────────────────────
local _mid = Vector()
local _vuMenottes = setmetatable({}, { __mode = "k" })

hook.Add("PostPlayerDraw", "ArkPolice_Cuffs_Draw", function(ply, flags)
    -- Early-out le moins cher d'abord : rien à faire si personne n'est menotté.
    if not next(cuffed) then return end
    if not cuffed[ply] then return end
    -- Un passage par vue : les suivants redessinaient les mêmes pixels.
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuMenottes, ply, flags) then return end
    -- 16/12/2026 : être menotté est un état, pas une décoration. Visible dans tous les modes, aussi loin que le corps
    -- (ARK_PorteCulled, ark_accessories). Purement rendu : on ne touche pas au cycle de vie ici.
    if ARK_PorteCulled and ARK_PorteCulled(ply) then return end

    local idxR, idxL = BoneIndices(ply)
    if not idxR then return end

    local posR, posL = WristPositions(ply, idxR, idxL)
    if not posR then return end

    local prop = EnsureProp(ply)
    if not prop then return end

    local ang
    if posL then
        -- Milieu des deux poignets, axe long (Z du modèle) aligné d'un poignet
        -- à l'autre : les menottes relient réellement les deux mains.
        _mid.x = (posR.x + posL.x) * 0.5
        _mid.y = (posR.y + posL.y) * 0.5
        _mid.z = (posR.z + posL.z) * 0.5
        -- Angle() donne un vecteur sur X ; +90 de pitch amène le Z local dessus.
        ang = (posL - posR):Angle()
        ang:RotateAroundAxis(ang:Right(), 90)
        prop:SetPos(_mid)
    else
        -- Un seul poignet trouvé (modèle exotique) : on se contente du droit.
        ang = WristAngleR(ply)
        if not ang then return end
        prop:SetPos(posR)
    end

    prop:SetAngles(ang)
    prop:SetupBones()
    prop:DrawModel()
end)

-- Pas de hook sur le changement de modele : BoneIndices revalide deja son
-- cache sur `_model ~= ply:GetModel()`. Un OnEntityCreated global coutait un
-- appel par entite creee pour un cas deja couvert.

-- ── Retour visuel au menotté lui-même ───────────────────────────────────────
local COL_TXT = Color(236, 240, 246, 235)
local COL_SUB = Color(230, 168, 60, 225)

hook.Add("HUDPaint", "ArkPolice_Cuffs_HUD", function()
    -- L'Active Set repond deja a la question : pas de NW par frame chez tout
    -- le monde (§6). Early-out le moins cher d'abord : personne de menotte.
    if not next(cuffed) then return end
    local lp = LocalPlayer()
    if not cuffed[lp] then return end

    local sw, sh = ScrW(), ScrH()
    draw.SimpleText("MENOTTÉ", "ArkPolice_HUD", sw / 2, sh * 0.86, COL_SUB,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Vous suivez l'agent qui vous tient — ni techniques ni attaques.",
        "ArkPolice_Small", sw / 2, sh * 0.86 + sh * 0.032, COL_TXT,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

