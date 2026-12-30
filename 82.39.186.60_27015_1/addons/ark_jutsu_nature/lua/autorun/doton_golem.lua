-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/doton_golem.lua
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

local JUTSU_ID = "doton_golem"
local GOLEM_MODEL = "models/arkaia/slayn/491/v2.mdl"

if SERVER then
    util.AddNetworkString("Ark_DotonGolemS_Toggle")
    util.AddNetworkString("Ark_DotonGolemS_Attack")
    util.AddNetworkString("Ark_DotonGolemS_Ball")
end

-- Nom de la couche de resistance du golem (ResistanceLayers.physical/jutsu).
local COUCHE = "doton_golem_s"

-- RESISTANCE PAR LES COUCHES DE RESISTANCE, physique ET jutsu.
--
-- Elle passait par `ply:AddBoost("doton_golem_s", "defense", ...)`, sous
-- `if ply.AddBoost then`. AddBoost N'EXISTE PAS dans le projet : le test etait
-- toujours faux et le golem n'a jamais rien encaisse de moins, quelle que soit
-- la valeur du panneau d'equilibrage (report du 16/10/2026). Meme mecanique que
-- les modes ermite et l'armure Deiton : une couche nommee, puis le recalcul
-- des resistances finales que lit CombatDamage.
local function PoserResistance(ply, valeur)
    if not (ARK_InitResistanceLayers and ARK_RecalculateFinalResistance) then return end
    ARK_InitResistanceLayers(ply)
    local r = math.Clamp(tonumber(valeur) or 0, 0, 0.95)
    ply.Ark_Runtime.ResistanceLayers.physical[COUCHE] = r
    ply.Ark_Runtime.ResistanceLayers.jutsu[COUCHE] = r
    ARK_RecalculateFinalResistance(ply)
end

local function RetirerResistance(ply)
    local couches = ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers
    if not couches then return end
    if couches.physical then couches.physical[COUCHE] = nil end
    if couches.jutsu then couches.jutsu[COUCHE] = nil end
    if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
end

local GOLEM_SEQS = {
    IDLE    = "idle2",
    RUN     = "run",
    ATTACK1 = "atk3",
    ATTACK2 = "atk5",
}

if SERVER then include("ark_sv_blocs/autorun/doton_golem.lua")(JUTSU_ID, RetirerResistance, GOLEM_MODEL, PoserResistance, GOLEM_SEQS) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/doton_golem.lua, plus envoyee aux joueurs

if CLIENT then

hook.Remove("PrePlayerDraw", "Ark.DotonGolem.HidePlayer")
hook.Remove("PlayerFootstep", "Ark.DotonGolem.Footstep")

net.Receive("Ark_DotonGolemS_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil

    if IsValid(ply) then
        ply.Ark_IsDotonGolemS_Client = enable
        ply.Ark_DotonGolemS_ModelName = model
        if not enable then
            if IsValid(ply.Ark_CSModel_DotonGolemS) then
                ply.Ark_CSModel_DotonGolemS:Remove()
                ply.Ark_CSModel_DotonGolemS = nil
            end
            if IsValid(ply.Ark_DotonGolemS_BallModel) then
                ply.Ark_DotonGolemS_BallModel:Remove()
                ply.Ark_DotonGolemS_BallModel = nil
            end
        end
    end
end)

net.Receive("Ark_DotonGolemS_Attack", function()
    local ply = net.ReadEntity()
    local anim = net.ReadString()
    local duration = net.ReadFloat()

    if IsValid(ply) and ply.Ark_CSModel_DotonGolemS then
        local cs = ply.Ark_CSModel_DotonGolemS
        local seq = cs:LookupSequence(anim)
        if seq and seq ~= -1 then
            ply.Ark_DotonGolemS_AttackSeq = seq
            ply.Ark_DotonGolemS_AttackEnd = CurTime() + duration

            local playbackRate = 1.0
            if anim == GOLEM_SEQS.ATTACK1 then
                playbackRate = 1.8
            end

            cs:ResetSequence(seq)
            cs:SetCycle(0)
            cs:SetPlaybackRate(playbackRate)

            ply.Ark_DotonGolemS_AttackRate = playbackRate
        end
    end
end)

net.Receive("Ark_DotonGolemS_Ball", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) or not IsValid(ply.Ark_CSModel_DotonGolemS) then return end

    local cs = ply.Ark_CSModel_DotonGolemS

    if IsValid(ply.Ark_DotonGolemS_BallModel) then
        ply.Ark_DotonGolemS_BallModel:Remove()
    end

    ply.Ark_DotonGolemS_BallModel = ClientsideModel("models/arkaia/slayn/491/ball.mdl", RENDERGROUP_BOTH)
    if not IsValid(ply.Ark_DotonGolemS_BallModel) then return end

    local possibleBones = { "Bip001-R-Hand", "ValveBiped.Bip01_R_Hand", "hand_r", "RightHand" }
    local foundBone = nil

    for _, boneName in ipairs(possibleBones) do
        local boneID = cs:LookupBone(boneName)
        if boneID then
            foundBone = boneID
            break
        end
    end

    if foundBone then
        ply.Ark_DotonGolemS_BallModel:FollowBone(cs, foundBone)
        ply.Ark_DotonGolemS_BallModel:SetLocalPos(Vector(0, 50, -100))
    else
        ply.Ark_DotonGolemS_BallModel:SetPos(cs:GetPos())
        ply.Ark_DotonGolemS_BallModel:SetParent(cs)
    end

    timer.Simple(3, function()
        if IsValid(ply) and IsValid(ply.Ark_DotonGolemS_BallModel) then
            ply.Ark_DotonGolemS_BallModel:Remove()
            ply.Ark_DotonGolemS_BallModel = nil
        end
    end)
end)

local function GetDotonGolemSModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_DotonGolemS_ModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_DotonGolemS) then
        ply.Ark_CSModel_DotonGolemS = ClientsideModel(mdlName)
        if IsValid(ply.Ark_CSModel_DotonGolemS) then
            ply.Ark_CSModel_DotonGolemS:SetNoDraw(true)
            ply.Ark_CSModel_DotonGolemS:SetIK(false)
        end
    end

    return ply.Ark_CSModel_DotonGolemS
end

hook.Add("PrePlayerDraw", "Ark_DotonGolemS_Draw", function(ply)
    if not ply:GetNWBool("Ark_IsDotonGolemS") then
        if IsValid(ply.Ark_CSModel_DotonGolemS) then
            ply.Ark_CSModel_DotonGolemS:Remove()
            ply.Ark_CSModel_DotonGolemS = nil
        end
        return
    end

    local cs = GetDotonGolemSModel(ply)
    if not IsValid(cs) then return end

    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local playbackRate = 1.0
    local zOffset = -30

    local targetSeqName = GOLEM_SEQS.IDLE
    if speed > 5 then
        targetSeqName = GOLEM_SEQS.RUN
        playbackRate = math.Clamp(speed / 200, 0.5, 1.2)
    end

    local isAttacking = false
    if ply.Ark_DotonGolemS_AttackSeq and ply.Ark_DotonGolemS_AttackEnd and CurTime() < ply.Ark_DotonGolemS_AttackEnd then
        if cs:GetSequence() ~= ply.Ark_DotonGolemS_AttackSeq then
            cs:ResetSequence(ply.Ark_DotonGolemS_AttackSeq)
            cs:SetCycle(0)
        end
        isAttacking = true
        playbackRate = ply.Ark_DotonGolemS_AttackRate or 1.0
    else
        ply.Ark_DotonGolemS_AttackSeq = nil
    end

    if not isAttacking then
        local seqId = cs:LookupSequence(targetSeqName)
        if seqId and seqId ~= -1 then
            if cs:GetSequence() ~= seqId then
                cs:ResetSequence(seqId)
                cs:SetCycle(0)
            end
        end
    end

    local ang
    if speed > 10 then
        ang = Angle(0, velocity:Angle().y, 0)
    else
        ang = Angle(0, ply:EyeAngles().y, 0)
    end

    local pos = ply:GetPos()
    pos.z = pos.z + zOffset
    cs:SetPos(pos)
    cs:SetAngles(ang)
    cs:SetPlaybackRate(playbackRate)
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:SetupBones()
    cs:DrawModel()

    return true
end)

hook.Add("PlayerFootstep", "Ark_DotonGolemS_Footstep_CL", function(ply)
    if ply:GetNWBool("Ark_IsDotonGolemS") then return true end
end)

end

