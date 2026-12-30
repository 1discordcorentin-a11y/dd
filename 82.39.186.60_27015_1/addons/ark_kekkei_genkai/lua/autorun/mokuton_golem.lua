-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/mokuton_golem.lua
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

local JUTSU_ID = "mokuton_golem"
local NATURE = "Mokuton"
local GOLEM_MODEL = "models/arkaia/slayn/83/golemmoku.mdl"

if SERVER then
    util.AddNetworkString("Ark_Mokuton_Golem_Toggle")
    util.AddNetworkString("Ark_Mokuton_Golem_Attack")
end

local GOLEM_SEQS = {
    IDLE = "3hsvawsnut0 (3hsvbod1)",
    RUN = "3hsvawsrun1 (3hsvbod1)",
    JUMP = "3hsvawsdow0 (3hsvbod1)",
    ATTACK0 = "3hsvawsatk00 (3hsvbod1)",
    ATTACK1 = "3hsvawsatk01 (3hsvbod1)",
    ATTACK_RIGHT = "3hsvawsskl1_s (3hsvbod1)",
    SPECIAL = "3hsvawsatk04 (3hsvbod1)"
}

local GOLEM_SEQS_FALLBACK = {
    IDLE = "3hsvawsnut0",
    RUN = "3hsvawsrun1",
    JUMP = "3hsvawsdow0",
    ATTACK0 = "3hsvawsatk00",
    ATTACK1 = "3hsvawsatk01",
    ATTACK_RIGHT = "3hsvawsskl1_s",
    SPECIAL = "3hsvawsatk04"
}

-- Index de sequence de SECOURS (memes anims 3hsv que le golem de sang chinoike).
-- Si LookupSequence par nom echoue dans le .mdl, on retombe sur ces index pour
-- ne JAMAIS laisser la locomotion a -1 (= modele fige).
local GOLEM_SEQ_FALLBACK_INDEX = {
    IDLE = 0,
    RUN  = 13,
    JUMP = 8,
}

if SERVER then include("ark_sv_blocs/autorun/mokuton_golem.lua")(JUTSU_ID, GOLEM_MODEL, NATURE, GOLEM_SEQS) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/mokuton_golem.lua, plus envoyee aux joueurs

if CLIENT then

net.Receive("Ark_Mokuton_Golem_Toggle", function()
    local ply = net.ReadEntity()
    local enable = net.ReadBool()
    local model = enable and net.ReadString() or nil
    if IsValid(ply) then
        ply.Ark_IsGolem_Client = enable
        ply.Ark_Golem_ModelName = model
        if not enable and ply.Ark_CSModel_Golem then
            ply.Ark_CSModel_Golem:Remove()
            ply.Ark_CSModel_Golem = nil
        end
    end
end)

local function SmartLookup(cs, baseName_Full, baseName_Short)
    if not IsValid(cs) then return -1 end
    local seq = cs:LookupSequence(baseName_Full)
    if seq == -1 and baseName_Short then
        seq = cs:LookupSequence(baseName_Short)
    end
    return seq
end

net.Receive("Ark_Mokuton_Golem_Attack", function()
    local ply = net.ReadEntity()
    local anim = net.ReadString()
    local duration = net.ReadFloat()

    if IsValid(ply) and ply.Ark_CSModel_Golem then
        local cs = ply.Ark_CSModel_Golem

        local shortName = string.match(anim, "^(%S+)")
        local seq = SmartLookup(cs, anim, shortName)

        if seq ~= -1 then
            ply.Ark_Golem_CurrentAnim = seq
            ply.Ark_Golem_AnimEnd = CurTime() + duration
            cs:ResetSequence(seq)
            cs:SetCycle(0)

            if anim == GOLEM_SEQS.SPECIAL then

                local attL = cs:LookupAttachment("anim_attachment_LH")
                local attR = cs:LookupAttachment("anim_attachment_RH")

                if attL <= 0 then attL = cs:LookupAttachment("LeftHand") end
                if attR <= 0 then attR = cs:LookupAttachment("RightHand") end

                if attL > 0 then
                    ParticleEffectAttach("arkaia_6_mokuton_roots_add3", PATTACH_POINT_FOLLOW, cs, attL)
                end
                if attR > 0 then
                    ParticleEffectAttach("arkaia_6_mokuton_roots_add3", PATTACH_POINT_FOLLOW, cs, attR)
                end

            end
        end
    end
end)

local function GetGolemModel(ply)
    if not IsValid(ply) then return nil end
    local mdlName = ply.Ark_Golem_ModelName or GOLEM_MODEL

    if not IsValid(ply.Ark_CSModel_Golem) then
        ply.Ark_CSModel_Golem = ClientsideModel(mdlName)
        if IsValid(ply.Ark_CSModel_Golem) then
            ply.Ark_CSModel_Golem:SetNoDraw(true)
            ply.Ark_CSModel_Golem:SetIK(false)
        end
    end
    return ply.Ark_CSModel_Golem
end

-- Resout l'index de sequence de locomotion (IDLE/RUN/JUMP) et le met en cache
-- par modele. Ordre : nom complet -> nom court -> index numerique de secours.
-- Garantit un index >= 0 (jamais -1) pour ne pas figer le golem.
local function ResolveGolemLocoSeq(cs, key)
    if not IsValid(cs) then return 0 end
    cs.Ark_GolemSeqCache = cs.Ark_GolemSeqCache or {}
    local cached = cs.Ark_GolemSeqCache[key]
    if cached ~= nil then return cached end

    local seq = cs:LookupSequence(GOLEM_SEQS[key] or "")
    if seq == -1 then seq = cs:LookupSequence(GOLEM_SEQS_FALLBACK[key] or "") end
    if seq == -1 then seq = GOLEM_SEQ_FALLBACK_INDEX[key] or 0 end

    cs.Ark_GolemSeqCache[key] = seq
    return seq
end

hook.Add("PrePlayerDraw", "Ark_MokutonGolem_Draw", function(ply)
    if not ply:GetNWBool("Ark_IsMokutonGolem") then
        if ply.Ark_CSModel_Golem then
            ply.Ark_CSModel_Golem:Remove()
            ply.Ark_CSModel_Golem = nil
        end
        return
    end

    local cs = GetGolemModel(ply)
    if not IsValid(cs) then return end

    local onGround = ply:IsOnGround()
    local velocity = ply:GetVelocity()
    local speed = velocity:Length2D()
    local playbackRate = 1.0

    -- Machine a etats (spec golemmoku susano-rig 3hsvaws*) :
    --   vel>50 & sol -> run  (3hsvawsrun1, playbackrate = vel/400)
    --   vel>50 & air -> dow0 (3hsvawsdow0)
    --   sinon        -> idle (3hsvawsnut0)
    local seqKey = "IDLE"
    if speed > 50 and not onGround then
        seqKey = "JUMP"
    elseif speed > 50 and onGround then
        seqKey = "RUN"
        playbackRate = speed / 400
    end

    local currentTargetIndex = -1
    local isAttacking = false

    if ply.Ark_Golem_CurrentAnim and ply.Ark_Golem_AnimEnd and CurTime() < ply.Ark_Golem_AnimEnd then
        currentTargetIndex = ply.Ark_Golem_CurrentAnim
        isAttacking = true
        playbackRate = 1.0
    else
        currentTargetIndex = ResolveGolemLocoSeq(cs, seqKey)
    end

    if not isAttacking and currentTargetIndex ~= -1 and cs:GetSequence() ~= currentTargetIndex then
        cs:ResetSequence(currentTargetIndex)
        cs:SetCycle(0)
    end

    -- Orientation : yaw du regard (pitch 0), lisse via LerpAngle (spec golemmoku,
    -- PAS d'orientation vers la velocite). Position : suit le joueur (+Z leger).
    local targetAng = Angle(0, ply:EyeAngles().y, 0)
    cs.Ark_GolemAng = LerpAngle(FrameTime() * 8, cs.Ark_GolemAng or targetAng, targetAng)

    cs:SetPos(ply:GetPos() + Vector(0, 0, 5))
    cs:SetAngles(cs.Ark_GolemAng)
    cs:SetPlaybackRate(playbackRate)

    -- Anim manuelle : avancer le cycle, recalculer les os, dessiner.
    if ARK_AvancerAnim then ARK_AvancerAnim(cs) else cs:FrameAdvance(FrameTime()) end
    cs:SetupBones()

    if not isAttacking and cs:GetCycle() > 0.95 then
        cs:SetCycle(0)
    end

    cs:DrawModel()

    return true
end)

end

