-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_isobu_aura_tail.lua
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

-- ───────────────────────────────────────────────────────────────

-- Hébergé par arkaia-community.com
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────
-- Bonemerge de queues sur le joueur quand une aura de chakra est
-- active (Sanbi, Shukaku, …). Une seule entrée par joueur.
--
-- Optimisation :
-- - 1 seul timer 5Hz qui itère player.GetAll() (Active Set pattern)
-- - EF_BONEMERGE + FASTCULL : sync natif C++ des bones partagés, zéro cost
--   Lua/frame, et pas de recalcul d'os quand le porteur est hors écran
-- - La queue suit toutes les anims du joueur automatiquement
-- - Cleanup auto sur entity removed / aura off
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local POLL_INTERVAL = 0.2  -- 5Hz

-- Ordre = priorité (la première aura active gagne si plusieurs flags sont true).
local AURAS = {
    { flag = "Ark_IsobuAuraActive",   model = "models/slayn/arkaia/arkaia_gyukitailsredone/arkaia_gyukitailsredone.mdl" },
    { flag = "Ark_ShukakuAuraActive", model = "models/slayn/arkaia/arkaia_tail_shukaku/arkaia_tail_shukaku.mdl" },
}

for _, a in ipairs(AURAS) do util.PrecacheModel(a.model) end

-- [entIndex] = { mdl = ClientsideModel, key = "Ark_IsobuAuraActive" }
local activeTails = {}

local function RemoveTail(eidx)
    local e = activeTails[eidx]
    if e and IsValid(e.mdl) then e.mdl:Remove() end
    activeTails[eidx] = nil
end

local function CreateTail(ply, model, flag)
    local eidx = ply:EntIndex()
    local m = ClientsideModel(model, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end

    m:SetParent(ply)
    -- FASTCULL avec le bonemerge : sans lui le moteur recalcule les os de ce
    -- modele meme quand le porteur est HORS ECRAN. Meme reglage que la tete
    -- des joueurs (cl_characters_ui.lua:73) et les accessoires
    -- (cl_accessories.lua:397).
    m:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
    m:SetMoveType(MOVETYPE_NONE)
    m:SetSolid(SOLID_NONE)
    m:DrawShadow(false)

    activeTails[eidx] = { mdl = m, key = flag }
end

local function CurrentAura(ply)
    if not ply:Alive() then return nil end
    for _, a in ipairs(AURAS) do
        if ply:GetNWBool(a.flag, false) then return a end
    end
    return nil
end

timer.Create("Ark_AuraTail_Poll", POLL_INTERVAL, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        local eidx = ply:EntIndex()
        local aura = CurrentAura(ply)
        local cur  = activeTails[eidx]

        if aura and (not cur or cur.key ~= aura.flag or not IsValid(cur.mdl)) then
            RemoveTail(eidx)
            CreateTail(ply, aura.model, aura.flag)
        elseif not aura and cur then
            RemoveTail(eidx)
        elseif cur then
            -- 08/12/2026 (Slayn : « le modèle de la queue d'un mode chakra partiel… reste sur la map ») : un
            -- ClientsideModel perd son parent quand le porteur sort du champ réseau ou se téléporte (même piège que
            -- la tête, cl_characters_ui.lua) ; il restait alors posé et dessiné sur la map (65 queues orphelines
            -- relevées chez 83 joueurs). On le re-parente, et on le cache tant que le porteur est hors champ.
            local m = cur.mdl
            if m:GetParent() ~= ply then
                m:SetParent(ply)
                m:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
            end
            m:SetNoDraw(ply:IsDormant())
        end
    end

    -- GC : nettoie les références dont le player a disconnect/respawn
    for eidx, e in pairs(activeTails) do
        local ent = Entity(eidx)
        if not IsValid(ent) or not ent:IsPlayer() or not IsValid(e.mdl) then
            RemoveTail(eidx)
        end
    end
end)

hook.Add("EntityRemoved", "Ark_AuraTail_EntityRemoved", function(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    RemoveTail(ent:EntIndex())
end)

