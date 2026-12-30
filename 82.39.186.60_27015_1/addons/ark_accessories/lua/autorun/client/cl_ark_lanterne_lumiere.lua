-- oink.industries
-- lua source: addons/ark_accessories/lua/autorun/client/cl_ark_lanterne_lumiere.lua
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

-- ============================================================================
--  LANTERNE QUI ÉCLAIRE (calendrier de l'Avent, décembre 2026)
--
--  Un joueur qui porte la lanterne chōchin (accessoire de ceinture,
--  `ark_lanterne_chochin`) projette autour de lui une lumière chaude qui
--  vacille comme une flamme : forte la nuit (cycle jour/nuit d'Arkaïa),
--  discrète le jour.
--
--  La lumière ne lit pas la position du modèle dessiné : il n'est replacé que
--  quand son porteur est dessiné. Elle part de l'os du bassin, décalée du côté
--  de la lanterne.
--
--  Coût : la liste des porteurs est refaite 2 fois par seconde (une lecture de
--  table par joueur) ; sans porteur, le hook sort tout de suite. Au plus
--  MAX_LUMIERES DynamicLight par image, les plus proches de la caméra.
-- ============================================================================

local MODELE = "models/slayn/arkaia/arkaia_avent_lanterne/arkaia_avent_lanterne.mdl"
local MAX_LUMIERES = 6
local DIST_MAX2 = 1200 * 1200
local INDEX_BASE = 61000          -- index de DynamicLight réservés : 61000 + EntIndex
local OS = "ValveBiped.Bip01_Pelvis"
local COTE = 11                   -- décalage vers la gauche du porteur (côté de la lanterne)
local HAUT_DEFAUT = 38            -- hauteur du bassin si l'os manque

local porteurs, nPorteurs = {}, 0
local proches, nProches = {}, 0
local prochain = 0

local function SteamIdDe(ply)
    local sid = ply._ArkAccessorySID or ply.ArkSID64
    if not sid then
        sid = ply:SteamID64()
        if sid ~= "0" then ply.ArkSID64 = sid end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
    end
    return sid
end

local function Porte(ply)
    local t = ArkAccessories and ArkAccessories.tModels and ArkAccessories.tModels[SteamIdDe(ply)]
    return t ~= nil and t[MODELE] ~= nil
end

-- 1 la nuit, 0,35 le jour ; 0,6 sur une carte sans cycle jour/nuit.
local function Intensite()
    local J = ARK_JOUR_NUIT
    if J and J.EstNuit and GetGlobalBool("ark_cycle_ok", false) then
        return J.EstNuit() and 1 or 0.35
    end
    return 0.6
end

local function OsBassin(ply)
    local mdl = ply:GetModel()
    if ply._ArkLanterneMdl ~= mdl then
        ply._ArkLanterneMdl = mdl
        ply._ArkLanterneOs = ply:LookupBone(OS) or false
    end
    return ply._ArkLanterneOs
end

local function ParDistance(a, b) return a._ArkLanterneD < b._ArkLanterneD end

hook.Add("Think", "ArkLanterne:Lumiere", function()
    local t = CurTime()
    if t >= prochain then
        prochain = t + 0.5
        for i = nPorteurs, 1, -1 do porteurs[i] = nil end
        nPorteurs = 0
        if ArkAccessories and ArkAccessories.tModels then
            for _, p in ipairs(player.GetAll()) do
                if Porte(p) then
                    nPorteurs = nPorteurs + 1
                    porteurs[nPorteurs] = p
                end
            end
        end
    end
    if nPorteurs == 0 then return end

    local oeil, moi = EyePos(), LocalPlayer()
    for i = nProches, 1, -1 do proches[i] = nil end
    nProches = 0
    for i = 1, nPorteurs do
        local p = porteurs[i]
        -- ARK_CosmeticCulled : pas de lumiere quand la lanterne elle-meme n'est pas dessinee (ULTRA, 16/12/2026)
        -- ARK_CorpsCache : ni quand une technique cache son porteur, sinon la lumiere le montrait aux autres (17/12/2026).
        -- Lui garde la sienne : il s'en sert pour voir.
        if IsValid(p) and p:Alive() and not p:IsDormant() and not p:GetNoDraw()
            and (p == moi or not (ARK_CorpsCache and ARK_CorpsCache(p)))
            and not (ARK_CosmeticCulled and ARK_CosmeticCulled(p)) then
            local d = p:GetPos():DistToSqr(oeil)
            if d < DIST_MAX2 then
                p._ArkLanterneD = d
                nProches = nProches + 1
                proches[nProches] = p
            end
        end
    end
    if nProches == 0 then return end
    if nProches > MAX_LUMIERES then
        table.sort(proches, ParDistance)
        nProches = MAX_LUMIERES
    end

    local k = Intensite()
    for i = 1, nProches do
        local p = proches[i]
        local pos
        local iOs = OsBassin(p)
        if iOs then
            local m = p:GetBoneMatrix(iOs)
            if m then pos = m:GetTranslation() end
        end
        if not pos then
            pos = p:GetPos()
            pos.z = pos.z + HAUT_DEFAUT
        end
        local yaw = math.rad(p:EyeAngles().y)
        -- gauche du porteur = +90° depuis son cap
        pos.x = pos.x - math.sin(yaw) * COTE
        pos.y = pos.y + math.cos(yaw) * COTE

        local id = p:EntIndex()
        local flamme = 0.88 + 0.08 * math.sin(t * 13 + id) + 0.04 * math.sin(t * 31 + id * 2)
        local dl = DynamicLight(INDEX_BASE + id)
        if dl then
            dl.pos = pos
            dl.r, dl.g, dl.b = 255, 160, 80
            dl.brightness = 2.2 * k * flamme
            dl.size = 140 + 160 * k
            dl.decay = 1000
            dl.dietime = t + 0.12
        end
    end
end)

