-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_mangekyo_sharingan_indra.lua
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

local PCF_CASTER = "arkaia_1_susanoo_aura_purple"
local MDL_INDRA_OVERLAY = "models/slayn/arkaia/arkaia_mode/arkaia_mode.mdl"

local indraOverlay = {}
local casterAuraAttached = {}

local function StopAuraParticleOn(ent)
    if not IsValid(ent) then return end
    if ent.StopParticlesNamed then
        ent:StopParticlesNamed(PCF_CASTER)
    end
    if ParticleEffectStop then
        ParticleEffectStop(PCF_CASTER, ent:WorldSpaceCenter())
        ParticleEffectStop(PCF_CASTER, ent:GetPos())
    end
end

local function RemoveIndraOverlay(eid)
    local m = indraOverlay[eid]
    if IsValid(m) then
        m:Remove()
    end
    indraOverlay[eid] = nil
end

local function EnsureIndraOverlay(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if not ply:GetNWBool("Ark_IndraMSJ_Active", false) then return end

    local eid = ply:EntIndex()
    if IsValid(indraOverlay[eid]) then return end

    local m = ClientsideModel(MDL_INDRA_OVERLAY, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end

    m:SetParent(ply)
    -- FASTCULL avec le bonemerge : sans lui le moteur recalcule les os de ce
    -- modele meme quand le porteur est HORS ECRAN. Meme reglage que la tete
    -- des joueurs (cl_characters_ui.lua:73) et les accessoires
    -- (cl_accessories.lua:397).
    m:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
    m:SetModelScale(ply:GetModelScale() or 1, 0)
    indraOverlay[eid] = m
end

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local indraActive = {}

local function indraOnAdd(ply)
    if not ply:Alive() then return end
    local eid = ply:EntIndex()
    EnsureIndraOverlay(ply)
    if not casterAuraAttached[eid] then
        StopAuraParticleOn(ply)
        ParticleEffectAttach(PCF_CASTER, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
        casterAuraAttached[eid] = true
    end
end

local function indraOnRemove(ply)
    local eid = ply:EntIndex()
    RemoveIndraOverlay(eid)
    if casterAuraAttached[eid] then
        StopAuraParticleOn(ply)
        casterAuraAttached[eid] = nil
    end
end

ARK_FxScan.RegisterBool("Ark_IndraMSJ_Active", indraActive, indraOnAdd, indraOnRemove)

timer.Create("Ark_IndraMSJ_Repair", 0.2, 0, function()
    for ply in pairs(indraActive) do
        if not IsValid(ply) or not ply:Alive() then continue end
        local eid = ply:EntIndex()
        if not IsValid(indraOverlay[eid]) then
            EnsureIndraOverlay(ply)
        end
        if not casterAuraAttached[eid] then
            StopAuraParticleOn(ply)
            ParticleEffectAttach(PCF_CASTER, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
            casterAuraAttached[eid] = true
        end
    end
end)

hook.Add("EntityRemoved", "Ark_IndraMSJ_OverlayCleanup", function(ent)
    if ent:IsPlayer() then
        local eid = ent:EntIndex()
        RemoveIndraOverlay(eid)
        if casterAuraAttached[eid] then
            StopAuraParticleOn(ent)
            casterAuraAttached[eid] = nil
        end
    end
end)


