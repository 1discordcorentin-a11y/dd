-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_metamorphose_oiseau.lua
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

if SERVER then
    AddCSLuaFile()
end

local JUTSU_ID = "sub_metamorphose_oiseau"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local BIRD_MODEL = "models/slayn/arkaia/arkaia_aigleninja7/arkaia_aigleninja7.mdl"
local SEQ_FLY = "sumnj02_fly_loop"
local SEQ_DIVE = "sumnj02_attack_loop"
local MODEL_SCALE = 0.5
local SND_BIRD_TRANSFORM = "ark_sound/oazo.wav"
local SND_BIRD_UNTRANSFORM = "ark_sound/teleport.wav"
local SOUND_LEVEL_50M = 90

local BIRD_FLY_ACCEL_DEFAULT = 38
local BIRD_FLY_DRAG_DEFAULT  = 9

local function birdStatsLevel()
    return 1
end

if SERVER then include("ark_sv_blocs/autorun/sub_metamorphose_oiseau.lua")(SND_BIRD_TRANSFORM, SND_BIRD_UNTRANSFORM, SOUND_LEVEL_50M, JUTSU_ID, BIRD_MODEL, birdStatsLevel, BIRD_FLY_ACCEL_DEFAULT, BIRD_FLY_DRAG_DEFAULT) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_metamorphose_oiseau.lua, plus envoyee aux joueurs

if SERVER then return end

if util and util.PrecacheModel then util.PrecacheModel(BIRD_MODEL) end

local function getBirdModel(ply)
    if not IsValid(ply) then return nil end
    local lvlData = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JUTSU_ID] and SUB_JUTSU_TREE[JUTSU_ID].levels[1] or {}
    local scale = tonumber(lvlData.model_scale) or 0.5
    if not IsValid(ply.Ark_CSModel_Bird) then
        ply.Ark_CSModel_Bird = ClientsideModel(BIRD_MODEL)
        if not IsValid(ply.Ark_CSModel_Bird) then return nil end
        ply.Ark_CSModel_Bird:SetNoDraw(true)
        ply.Ark_CSModel_Bird:SetModelScale(scale)
        ply.Ark_CSModel_Bird_Scale = scale
    elseif ply.Ark_CSModel_Bird_Scale ~= scale then
        ply.Ark_CSModel_Bird:SetModelScale(scale)
        ply.Ark_CSModel_Bird_Scale = scale
    end
    return ply.Ark_CSModel_Bird
end

hook.Add("PrePlayerDraw", "Ark_BirdMorph_Draw_" .. JUTSU_ID, function(ply)
    if not ply:GetNWBool("Ark_BirdMorph") then
        if IsValid(ply.Ark_CSModel_Bird) then
            ply.Ark_CSModel_Bird:Remove()
            ply.Ark_CSModel_Bird = nil
        end
        return
    end

    local mdl = getBirdModel(ply)
    if not IsValid(mdl) then return end

    local diving = ply:GetNWBool("Ark_BirdMorph_Diving")
    local seqName = diving and SEQ_DIVE or SEQ_FLY
    local seqId = mdl:LookupSequence(seqName)
    if seqId < 0 then
        seqId = mdl:LookupSequence("idle")
    end
    -- Le repli "idle" peut lui aussi manquer : on verifie avant de poser.
    if seqId >= 0 and mdl:GetSequence() ~= seqId then
        mdl:ResetSequence(seqId)
        mdl:SetCycle(0)
    end

    local e = ply:EyeAngles()
    local ang = Angle(math.Clamp(e.p, -88, 88), e.y, 0)

    mdl:SetPos(ply:GetPos())
    mdl:SetAngles(ang)
    mdl:SetPlaybackRate(1)
    if ARK_AvancerAnim then ARK_AvancerAnim(mdl) else mdl:FrameAdvance(FrameTime()) end
    mdl:DrawModel()

    return true
end)

