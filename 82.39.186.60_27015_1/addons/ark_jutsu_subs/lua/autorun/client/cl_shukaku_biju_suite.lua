-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_shukaku_biju_suite.lua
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

local MDL_SHUKAKU_PARTIAL_ACCESSORY = "models/slayn/arkaia/arkaia_ichibi_step1_accessory/arkaia_ichibi_step1_accessory.mdl"
util.PrecacheModel(MDL_SHUKAKU_PARTIAL_ACCESSORY)

local shukakuPartialAccessory = {}

local function RemoveShukakuPartialAccessory(eid)
    local m = shukakuPartialAccessory[eid]
    if IsValid(m) then
        m:Remove()
    end
    shukakuPartialAccessory[eid] = nil
end

local function EnsureShukakuPartialAccessory(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_ShukakuPartialTransform", false) then return end

    local eid = ply:EntIndex()
    if IsValid(shukakuPartialAccessory[eid]) then return end

    local m = ClientsideModel(MDL_SHUKAKU_PARTIAL_ACCESSORY, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end

    m:SetParent(ply)
    -- FASTCULL avec le bonemerge : sans lui le moteur recalcule les os de ce
    -- modele meme quand le porteur est HORS ECRAN. Meme reglage que la tete
    -- des joueurs (cl_characters_ui.lua:73) et les accessoires
    -- (cl_accessories.lua:397).
    m:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
    m:SetModelScale(ply:GetModelScale() or 1, 0)
    shukakuPartialAccessory[eid] = m
end

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local shukakuPartialActive = {}
ARK_FxScan.RegisterBool("Ark_ShukakuPartialTransform", shukakuPartialActive,
    function(ply)
        if ply:Alive() then EnsureShukakuPartialAccessory(ply) end
    end,
    function(ply) RemoveShukakuPartialAccessory(ply:EntIndex()) end
)

timer.Create("Ark_ShukakuPartial_Repair", 0.2, 0, function()
    for ply in pairs(shukakuPartialActive) do
        if not IsValid(ply) then continue end
        local eid = ply:EntIndex()
        if ply:Alive() then
            local m = shukakuPartialAccessory[eid]
            if not IsValid(m) then
                EnsureShukakuPartialAccessory(ply)
            else
                -- 08/12/2026 : même piège que la queue d'aura Isobu (cl_isobu_aura_tail.lua) : le modèle perd son
                -- parent hors du champ réseau ou après un TP et resterait posé sur la map. Re-parenté, caché hors champ.
                if m:GetParent() ~= ply then
                    m:SetParent(ply)
                    m:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
                end
                m:SetNoDraw(ply:IsDormant())
            end
        else
            RemoveShukakuPartialAccessory(eid)
        end
    end
end)

hook.Add("EntityRemoved", "Ark_ShukakuPartial_AccessoryCleanup", function(ent)
    if ent:IsPlayer() then
        shukakuPartialActive[ent] = nil
        RemoveShukakuPartialAccessory(ent:EntIndex())
    end
end)

local PCF_BRAS_SHIELD = "arkaia_6_sand_shield"

local function StopBrasShieldVisualsOn(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply.StopParticlesNamed then
        ply:StopParticlesNamed(PCF_BRAS_SHIELD)
    end
    if ply.StopParticlesWithNameAndAttachment then
        ply:StopParticlesWithNameAndAttachment(PCF_BRAS_SHIELD, 0)
    end
    if ParticleEffectStop then
        ParticleEffectStop(PCF_BRAS_SHIELD, ply:WorldSpaceCenter())
        ParticleEffectStop(PCF_BRAS_SHIELD, ply:GetPos())
    end
end

net.Receive("Ark_ShukakuBrasShield_StopFX", function()
    local ply = net.ReadEntity()
    StopBrasShieldVisualsOn(ply)
end)

