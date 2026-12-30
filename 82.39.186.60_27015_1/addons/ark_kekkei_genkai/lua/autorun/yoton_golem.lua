-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/yoton_golem.lua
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

local JUTSU_ID = "yoton_golem"
local KG_NAME  = "Yoton"
local GOLEM_MODEL = "models/arkaia/slayn/1100/golem_yoton.mdl"

if SERVER then
    util.AddNetworkString("Ark_Yoton_Golem_Toggle")
    util.AddNetworkString("Ark_Yoton_Golem_Attack")
end

local GOLEM_SEQS = {
    IDLE    = "idle",
    ATTACK1 = "hit01",
    ATTACK2 = "hit02",
}

if SERVER then include("ark_sv_blocs/autorun/yoton_golem.lua")(JUTSU_ID, GOLEM_MODEL, GOLEM_SEQS, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/yoton_golem.lua, plus envoyee aux joueurs

if CLIENT then

hook.Remove("PrePlayerDraw", "Ark.YotonGolem.Draw")

local GOLEM_SCALE_DEFAULT = 0.35 * 3.5

net.Receive("Ark_Yoton_Golem_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil
    local scale = enable and net.ReadFloat() or nil

    if IsValid(ply) then
        ply.Ark_IsYotonGolem_Client = enable
        ply.Ark_YotonGolem_ModelName = model
        ply.Ark_YotonGolem_Scale = (enable and scale and scale > 0) and scale or nil
        if not enable and ply.Ark_CSModel_YotonGolem then
            ply.Ark_CSModel_YotonGolem:Remove()
            ply.Ark_CSModel_YotonGolem = nil
        end
        if enable and IsValid(ply.Ark_CSModel_YotonGolem) and ply.Ark_YotonGolem_Scale then
            ply.Ark_CSModel_YotonGolem:SetModelScale(ply.Ark_YotonGolem_Scale, 0)
        end
    end
end)

net.Receive("Ark_Yoton_Golem_Attack", function()
    local ply = net.ReadEntity()
    local anim = net.ReadString()
    local duration = net.ReadFloat()

    if IsValid(ply) and ply.Ark_CSModel_YotonGolem then
        local cs = ply.Ark_CSModel_YotonGolem
        local seq = cs:LookupSequence(anim)
        if seq and seq ~= -1 then
            ply.Ark_YotonGolem_AttackSeq = seq
            ply.Ark_YotonGolem_AttackEnd = CurTime() + duration
            cs:ResetSequence(seq)
            cs:SetCycle(0)
        end
    end
end)

local function GetYotonGolemModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_YotonGolem_ModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_YotonGolem) then
        ply.Ark_CSModel_YotonGolem = ClientsideModel(mdlName)
        if IsValid(ply.Ark_CSModel_YotonGolem) then
            local sc = ply.Ark_YotonGolem_Scale or GOLEM_SCALE_DEFAULT
            ply.Ark_CSModel_YotonGolem:SetModelScale(sc, 0)
            ply.Ark_CSModel_YotonGolem:SetNoDraw(true)
            ply.Ark_CSModel_YotonGolem:SetIK(false)
        end
    end

    return ply.Ark_CSModel_YotonGolem
end

hook.Add("PrePlayerDraw", "Ark_YotonGolem_Draw", function(ply)
    if not ply:GetNWBool("Ark_IsYotonGolem") then
        if ply.Ark_CSModel_YotonGolem then
            ply.Ark_CSModel_YotonGolem:Remove()
            ply.Ark_CSModel_YotonGolem = nil
        end
        return
    end

    local cs = GetYotonGolemModel(ply)
    if not IsValid(cs) then return end

    local speed = ply:GetVelocity():Length2D()
    local playbackRate = 1.0

    if speed > 5 then
        playbackRate = math.Clamp(speed / 150, 0.5, 1.5)
    end

    local currentTargetIndex = -1
    local isAttacking = false

    if ply.Ark_YotonGolem_AttackSeq and ply.Ark_YotonGolem_AttackEnd and CurTime() < ply.Ark_YotonGolem_AttackEnd then
        currentTargetIndex = ply.Ark_YotonGolem_AttackSeq
        isAttacking = true
        playbackRate = 1.0
    else
        ply.Ark_YotonGolem_AttackSeq = nil
        currentTargetIndex = cs:LookupSequence(GOLEM_SEQS.IDLE)
        if not currentTargetIndex or currentTargetIndex == -1 then currentTargetIndex = 0 end
    end

    if cs:GetSequence() ~= currentTargetIndex then
        cs:ResetSequence(currentTargetIndex)
        cs:SetCycle(0.0)
    end

    cs:SetPos(ply:GetPos())
    cs:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    cs:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:DrawModel()

    return true
end)

end

