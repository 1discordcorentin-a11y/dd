-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/doton_golem_terre.lua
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
    util.AddNetworkString("Ark_Doton_Golem_Toggle")
    util.AddNetworkString("Ark_Doton_Golem_Attack")
end

local JUTSU_ID = "doton_golem_terre"
local GOLEM_MODEL = "models/arkaia/slayn/491/v2.mdl"

local GOLEM_SEQS = {
    IDLE = "idle2",
    RUN = "run",
    ATTACK_LEFT = "atk5",
    ATTACK_RIGHT = "atk2"
}

if SERVER then include("ark_sv_blocs/autorun/doton_golem_terre.lua")(JUTSU_ID, GOLEM_SEQS, GOLEM_MODEL) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/doton_golem_terre.lua, plus envoyee aux joueurs

if CLIENT then

net.Receive("Ark_Doton_Golem_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil

    if IsValid(ply) then
        if not enable and ply.Ark_CSModel_Golem then
            ply.Ark_CSModel_Golem:Remove()
            ply.Ark_CSModel_Golem = nil
        end
        ply.Ark_GolemModelName = model
    end
end)

net.Receive("Ark_Doton_Golem_Attack", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()

    if IsValid(ply) and ply.Ark_CSModel_Golem then
        local csModel = ply.Ark_CSModel_Golem
        local seqId = csModel:LookupSequence(seqName)

        if seqId and seqId ~= -1 then
            local dur = csModel:SequenceDuration(seqId)
            ply.Ark_GolemAttackSeq = seqId
            ply.Ark_GolemAttackEnd = CurTime() + dur
            csModel:ResetSequence(seqId)
            csModel:SetCycle(0)
        end
    end
end)

local function GetGolemModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_GolemModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_Golem) then
        ply.Ark_CSModel_Golem = ClientsideModel(mdlName)
        ply.Ark_CSModel_Golem:SetNoDraw(true)
    end

    return ply.Ark_CSModel_Golem
end

hook.Add("PrePlayerDraw", "Ark_Golem_Draw_" .. JUTSU_ID, function(ply)
    local isGolem = ply:GetNWBool("Ark_IsDotonGolem", false)

    if not isGolem then
        if ply.Ark_CSModel_Golem then
            ply.Ark_CSModel_Golem:Remove()
            ply.Ark_CSModel_Golem = nil
        end
        return
    end

    local csModel = GetGolemModel(ply)
    if not IsValid(csModel) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local desiredSeqName = GOLEM_SEQS.IDLE
    local playbackRate = 1.0
    local zOffset = 0

    if speed > 5 then
        desiredSeqName = GOLEM_SEQS.RUN
        playbackRate = math.Clamp(speed / 200, 0.5, 1.2)
        zOffset = 0
    else
        zOffset = -65
    end

    local isAttacking = false
    if ply.Ark_GolemAttackSeq and ply.Ark_GolemAttackEnd and CurTime() < ply.Ark_GolemAttackEnd then
         if csModel:GetSequence() ~= ply.Ark_GolemAttackSeq then
             csModel:ResetSequence(ply.Ark_GolemAttackSeq)
             csModel:SetCycle(0)
         end
         isAttacking = true
         playbackRate = 1.0
         zOffset = -65
    end

    if not isAttacking then
        local seqId = csModel:LookupSequence(desiredSeqName)
        if seqId and seqId ~= -1 then
            if csModel:GetSequence() ~= seqId then
                csModel:ResetSequence(seqId)
                csModel:SetCycle(0)
            end
        end
    end

    local pos = ply:GetPos()
    pos.z = pos.z + zOffset

    csModel:SetPos(pos)
    csModel:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    csModel:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(csModel) else csModel:FrameAdvance(FrameTime()) end
    csModel:DrawModel()

    return true
end)

end

