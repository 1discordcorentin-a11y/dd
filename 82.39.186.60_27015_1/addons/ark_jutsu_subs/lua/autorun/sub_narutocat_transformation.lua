-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_narutocat_transformation.lua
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
    util.AddNetworkString("Ark_Cat_Toggle")
end

local JUTSU_ID = "sub_narutocat_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local CAT_MODEL = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl"

local CAT_SEQS = {
    IDLE = "idle",
    SIT = "sit",
    WALK = "menu_walk",
    RUN = "noclip",
    JUMP = "jump"
}

if SERVER then include("ark_sv_blocs/autorun/sub_narutocat_transformation.lua")(JUTSU_ID, CAT_MODEL) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_narutocat_transformation.lua, plus envoyee aux joueurs

if SERVER then return end

net.Receive("Ark_Cat_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil

    if IsValid(ply) then
        ply.Ark_IsCat_Client = enable
        ply.Ark_Cat_ModelName = model

        if not enable and ply.Ark_CSModel_Cat then
            ply.Ark_CSModel_Cat:Remove()
            ply.Ark_CSModel_Cat = nil
        end
    end
end)

local function GetCatModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_Cat_ModelName or CAT_MODEL

    if not IsValid(ply.Ark_CSModel_Cat) then
        ply.Ark_CSModel_Cat = ClientsideModel(mdlName)
        ply.Ark_CSModel_Cat:SetNoDraw(true)
        ply.Ark_CSModel_Cat:SetModelScale(1.0)
    end

    return ply.Ark_CSModel_Cat
end

hook.Add("PrePlayerDraw", "Ark_Cat_Draw_" .. JUTSU_ID, function(ply)
    if not ply:GetNWBool("Ark_IsCat") then
        if ply.Ark_CSModel_Cat then
            ply.Ark_CSModel_Cat:Remove()
            ply.Ark_CSModel_Cat = nil
        end
        return
    end

    local csModel = GetCatModel(ply)
    if not IsValid(csModel) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local desiredSeqName = CAT_SEQS.IDLE
    local playbackRate = 1.0

    if not ply:IsOnGround() then

        desiredSeqName = CAT_SEQS.JUMP
    elseif ply:Crouching() then

        desiredSeqName = CAT_SEQS.SIT
    elseif speed > 5 then

        if ply:KeyDown(IN_SPEED) and speed > 100 then

            desiredSeqName = CAT_SEQS.RUN
            playbackRate = 1.0
        else

            desiredSeqName = CAT_SEQS.WALK
            playbackRate = math.Clamp(speed / 100, 0.5, 2.0)
        end
    else

        desiredSeqName = CAT_SEQS.IDLE
    end

    local seqId = csModel:LookupSequence(desiredSeqName)
    -- Une sequence introuvable rend -1. Sans ce garde, ResetSequence(-1)
    -- repartait a chaque image : le modele restait fige sur sa premiere
    -- pose, et le moteur rouspetait en boucle dans la console.
    if seqId >= 0 and csModel:GetSequence() ~= seqId then
        csModel:ResetSequence(seqId)
        csModel:SetCycle(0)
    end

    csModel:SetPos(ply:GetPos())

    csModel:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    csModel:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(FrameTime()) end
    csModel:DrawModel()

    return true
end)

