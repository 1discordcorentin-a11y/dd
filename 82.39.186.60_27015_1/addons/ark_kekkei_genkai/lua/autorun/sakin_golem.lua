-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sakin_golem.lua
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

-- Hors du kit : sa cle porte la Pyramide du Roi (server/sakin_pyramide.lua). Aucun arbre ne
-- propose plus « sakin_golem_ancien » ; le code reste en place pour pouvoir le reprendre.
local JUTSU_ID = "sakin_golem_ancien"
local NATURE = "Sakin"

local GOLEM_MODEL = "models/arkaia/slayn/83/golemsakin.mdl"

if SERVER then
    util.AddNetworkString("Ark_Sakin_Golem_Toggle")
    util.AddNetworkString("Ark_Sakin_Golem_Attack")
end

local GOLEM_SEQS = {
    IDLE = "golemsakinidle",
    spawn = "golemsakinspawn",
    ATTACK1 = "golemsakinatk1",
    ATTACK2 = "golemsakinatk2",

    RUN = "golemsakinwalk",
    JUMP = "golemsakinjump"
}

if SERVER then include("ark_sv_blocs/autorun/sakin_golem.lua")(JUTSU_ID, GOLEM_MODEL, NATURE, GOLEM_SEQS) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sakin_golem.lua, plus envoyee aux joueurs

if CLIENT then

net.Receive("Ark_Sakin_Golem_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil
    if IsValid(ply) then
        ply.Ark_IsSakinGolem_Client = enable
        ply.Ark_SakinGolem_ModelName = model
        if not enable and ply.Ark_CSModel_SakinGolem then
            ply.Ark_CSModel_SakinGolem:Remove()
            ply.Ark_CSModel_SakinGolem = nil
        end
    end
end)

net.Receive("Ark_Sakin_Golem_Attack", function()
    local ply = net.ReadEntity()
    local anim = net.ReadString()
    local duration = net.ReadFloat()

    if IsValid(ply) and ply.Ark_CSModel_SakinGolem then
        local cs = ply.Ark_CSModel_SakinGolem

        local seq = cs:LookupSequence(anim)
        if seq ~= -1 then
            ply.Ark_SakinGolem_CurrentAnim = seq
            ply.Ark_SakinGolem_AnimEnd = CurTime() + duration
            cs:ResetSequence(seq)
            cs:SetCycle(0)
        end
    end
end)

local function GetSakinGolemModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_SakinGolem_ModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_SakinGolem) then
        ply.Ark_CSModel_SakinGolem = ClientsideModel(mdlName)
        if IsValid(ply.Ark_CSModel_SakinGolem) then
            ply.Ark_CSModel_SakinGolem:SetNoDraw(true)
            ply.Ark_CSModel_SakinGolem:SetIK(false)
        end
    end
    return ply.Ark_CSModel_SakinGolem
end

hook.Add("PrePlayerDraw", "Ark_SakinGolem_Draw", function(ply)
    if not ply:GetNWBool("Ark_IsSakinGolem") then
        if ply.Ark_CSModel_SakinGolem then
            ply.Ark_CSModel_SakinGolem:Remove()
            ply.Ark_CSModel_SakinGolem = nil
        end
        return
    end

    local cs = GetSakinGolemModel(ply)
    if not IsValid(cs) then return end

    local onGround = ply:IsOnGround()
    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local playbackRate = 1.0

    local targetName = GOLEM_SEQS.IDLE

    if not onGround then
        targetName = GOLEM_SEQS.JUMP or GOLEM_SEQS.IDLE
    elseif speed > 5 then
        targetName = GOLEM_SEQS.RUN or GOLEM_SEQS.IDLE
        playbackRate = math.Clamp(speed / 150, 0.4, 1.5)
    end

    local currentTargetIndex = -1
    local isAttacking = false

    if ply.Ark_SakinGolem_CurrentAnim and ply.Ark_SakinGolem_AnimEnd and CurTime() < ply.Ark_SakinGolem_AnimEnd then
        currentTargetIndex = ply.Ark_SakinGolem_CurrentAnim
        isAttacking = true
        playbackRate = 1.0
    else
        currentTargetIndex = cs:LookupSequence(targetName)

        if currentTargetIndex == -1 then currentTargetIndex = 0 end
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

