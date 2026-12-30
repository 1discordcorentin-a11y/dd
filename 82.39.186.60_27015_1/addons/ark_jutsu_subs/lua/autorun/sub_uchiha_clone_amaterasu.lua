-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_uchiha_clone_amaterasu.lua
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

if SERVER then AddCSLuaFile() end

local JUTSU_ID = "sub_uchiha_clone_amaterasu"
local BURN_ID = "sub_uchiha_clone_amaterasu_burn"

local CLONE_MAT = "models/debug/debugwhite"
local CLONE_COLOR = Color(28, 28, 34, 255)
local cvClonesMat = CreateConVar("ark_clones_matiere_legere", "1", FCVAR_REPLICATED, "1 = tete des clones : SetMaterial seulement quand la matiere differe (0 = reposee a chaque image)")

if SERVER then include("ark_sv_blocs/autorun/sub_uchiha_clone_amaterasu.lua")(JUTSU_ID, CLONE_MAT, CLONE_COLOR) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_uchiha_clone_amaterasu.lua, plus envoyee aux joueurs

if CLIENT then

local PCF_CLONE = "arkaia_1_susanoo_aura_purple"

local auraAttached = {}

local function StopCloneParticleFX(ent)
    if not IsValid(ent) then return end
    if ent.StopParticlesNamed then ent:StopParticlesNamed(PCF_CLONE) end
    if ParticleEffectStop then
        ParticleEffectStop(PCF_CLONE, ent:WorldSpaceCenter())
        ParticleEffectStop(PCF_CLONE, ent:GetPos())
    end
end

local function AttachUchihaCloneAura(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    StopCloneParticleFX(ply)
    local att = ply:LookupAttachment("forward")
    if not att or att <= 0 then att = ply:LookupAttachment("chest") end
    if not att or att <= 0 then att = ply:LookupAttachment("eyes") end
    if att and att > 0 then
        ParticleEffectAttach(PCF_CLONE, PATTACH_POINT_FOLLOW, ply, att)
    else
        ParticleEffectAttach(PCF_CLONE, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
    end
end

hook.Add("InitPostEntity", "Ark_UchihaAmaClone_PrecachePCF", function()
    if PrecacheParticleSystem then PrecacheParticleSystem(PCF_CLONE) end
end)

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local cloneActive = {}
ARK_FxScan.RegisterBool("Ark_IsAmaterasuClone", cloneActive,
    function(ply)
        if not ply:Alive() then return end
        local eid = ply:EntIndex()
        if not auraAttached[eid] then
            AttachUchihaCloneAura(ply)
            auraAttached[eid] = true
        end
    end,
    function(ply)
        local eid = ply:EntIndex()
        if auraAttached[eid] then
            StopCloneParticleFX(ply)
            auraAttached[eid] = nil
        end
    end
)

timer.Create("Ark_UchihaAmaClone_Repair", 0.2, 0, function()
    for ply in pairs(cloneActive) do
        if not IsValid(ply) then continue end
        local eid = ply:EntIndex()
        if ply:Alive() then
            if not auraAttached[eid] then
                AttachUchihaCloneAura(ply)
                auraAttached[eid] = true
            end
        else
            if auraAttached[eid] then
                StopCloneParticleFX(ply)
                auraAttached[eid] = nil
            end
        end
    end
end)

hook.Add("EntityRemoved", "Ark_UchihaAmaClone_AuraCleanup", function(ent)
    if ent:IsPlayer() then
        cloneActive[ent] = nil
        auraAttached[ent:EntIndex()] = nil
    end
end)

net.Receive("Ark_UchihaAmaClone_BurnFX", function()
    local ent = net.ReadEntity()
    local dur = net.ReadFloat() or 4
    if not IsValid(ent) or not ent:IsPlayer() then return end

    local tid = "Ark_UchihaAmaClone_Burn_" .. ent:EntIndex()
    timer.Remove(tid)

    StopCloneParticleFX(ent)
    local att = ent:LookupAttachment("forward")
    if not att or att <= 0 then att = ent:LookupAttachment("chest") end
    if not att or att <= 0 then att = ent:LookupAttachment("eyes") end
    if att and att > 0 then
        ParticleEffectAttach(PCF_CLONE, PATTACH_POINT_FOLLOW, ent, att)
    else
        ParticleEffectAttach(PCF_CLONE, PATTACH_ABSORIGIN_FOLLOW, ent, 0)
    end

    timer.Create(tid, math.max(0.01, dur), 1, function()
        if not IsValid(ent) then return end
        StopCloneParticleFX(ent)

        if ent:GetNWBool("Ark_IsAmaterasuClone", false) and ent:Alive() then
            AttachUchihaCloneAura(ent)
        end
    end)
end)

-- Materiau persistant : une fois par joueur et par image suffit (un joueur
-- est dessine ~8 fois par image en foule).
local _cloneAmaImage = setmetatable({}, {__mode = "k"})
hook.Add("PostPlayerDraw", "Ark_UchihaAmaClone_HeadMat", function(ply)
    if ARK_OutlinePass then return end -- passe RT contour : effet invisible sous MaterialOverride
    local image = FrameNumber()
    if _cloneAmaImage[ply] == image then return end
    _cloneAmaImage[ply] = image
    if ply:GetNWBool("Ark_IsAmaterasuClone", false) then
        local tete = ply.ARKHead
        if IsValid(tete) then
            -- 09/12 (FPS) : SetMaterial seulement quand la tete porte encore une autre matiere (meme regle que
            -- le clone d'eau Hozuki : reposee a chaque image, elle coute cher au moteur).
            if not cvClonesMat:GetBool() or tete:GetMaterial() ~= "" then tete:SetMaterial("") end
            tete:SetColor(CLONE_COLOR)
            tete.Ark_HasAmaCloneMat = true
        end
    else
        if IsValid(ply.ARKHead) and ply.ARKHead.Ark_HasAmaCloneMat then
            ply.ARKHead:SetMaterial("")
            ply.ARKHead:SetColor(Color(255, 255, 255, 255))
            ply.ARKHead.Ark_HasAmaCloneMat = nil
        end
    end
end)

end

