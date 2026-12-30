-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/naruto_run/cl_naruto_run.lua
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

-- Double saut, course de chakra, dash en l'air : permis hors mode combat si le panel le dit (ARK_DeplacementsLibres,
-- sh_equilibrage.lua, 22/11/2026) ; sans lui, la regle d'avant (mode combat ou porte celeste).
local function DeplacementsLibres(ply)
    if ARK_DeplacementsLibres then return ARK_DeplacementsLibres(ply) end
    return ply:GetNWBool("InCombatMode", false) or ply.Gate_Active ~= nil and ply.Gate_Active ~= false
end

local seqName = "ark_runchakra"
local particleName = "arkaia_trail_chakra_run"
local currentParticles = {}
local currentHelpers = {}

local FINGER_BONES = {
    "ValveBiped.Bip01_R_Finger0",
    "ValveBiped.Bip01_R_Finger1",
    "ValveBiped.Bip01_R_Finger2",
    "ValveBiped.Bip01_L_Finger0",
    "ValveBiped.Bip01_L_Finger1",
    "ValveBiped.Bip01_L_Finger2",
}

local narutoRunYaw = 0
local narutoRunTurnAmount = 0
local lastSendTime = 0
local lastSentValue = 0

local function ClearParticles()
    for _, p in ipairs(currentParticles) do
        if IsValid(p) then
            p:StopEmissionAndDestroyImmediately()
        end
    end
    for _, h in ipairs(currentHelpers) do
        if IsValid(h) then h:Remove() end
    end
    currentParticles = {}
    currentHelpers = {}
end

hook.Add("Think", "ARK_NarutoRun_LocalFX", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local running = ply:GetNWBool("IsNarutoRunning", false)

    if running then
        if #currentHelpers == 0 then

            for _, boneName in ipairs(FINGER_BONES) do
                local boneID = ply:LookupBone(boneName)
                if boneID then
                    local helper = ClientsideModel("models/props_junk/PopCan01a.mdl", RENDERGROUP_OTHER)
                    if IsValid(helper) then
                        helper:SetNoDraw(true)
                        helper:SetModelScale(0.001, 0)
                        helper._boneParent = ply
                        helper._boneID = boneID
                        table.insert(currentHelpers, helper)

                        local p = CreateParticleSystem(helper, particleName, PATTACH_ABSORIGIN_FOLLOW, 0)
                        if IsValid(p) then
                            table.insert(currentParticles, p)
                        end
                    end
                end
            end
        end

        local frameCount = FrameNumber and FrameNumber() or (RealTime() * 66)
        if frameCount % 3 == 0 then
            for _, helper in ipairs(currentHelpers) do
                if IsValid(helper) and IsValid(helper._boneParent) then
                    local matrix = helper._boneParent:GetBoneMatrix(helper._boneID)
                    if matrix then
                        helper:SetPos(matrix:GetTranslation())
                    end
                end
            end
        end
    else
        if #currentHelpers > 0 then
            ClearParticles()
        end
    end
end)

hook.Add("EntityRemoved", "ARK_NarutoRun_ClearFX", function(ent)
    if ent == LocalPlayer() and #currentHelpers > 0 then
        ClearParticles()
    end
end)

net.Receive("ARK_NarutoRun_ForceStop", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    ply:SetNWBool("IsNarutoRunning", false)

    narutoRunTurnAmount = 0
    ClearParticles()
end)

local _narutoRunClientTimeout = 0

hook.Add("CreateMove", "ARK_NarutoRunCreateMove", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local isRunning = ply:GetNWBool("IsNarutoRunning", false)

    if isRunning then
        local rawSprinting = bit.band(cmd:GetButtons(), IN_SPEED) ~= 0
        local inCombat = DeplacementsLibres(ply)   -- 22/11 : plus besoin du mode combat (panel)
        if not rawSprinting or not inCombat or not ply:Alive() then
            _narutoRunClientTimeout = _narutoRunClientTimeout + FrameTime()
            if _narutoRunClientTimeout > 0.3 then

                ply:SetNWBool("IsNarutoRunning", false)
                isRunning = false
                _narutoRunClientTimeout = 0
                narutoRunTurnAmount = 0
                lastSentValue = 0
                ClearParticles()
            end
        else
            _narutoRunClientTimeout = 0
        end
    end

    if not isRunning then

        if ARK_NarutoRunCamYaw then
            cmd:SetViewAngles(Angle(ARK_NarutoRunCamPitch or 0, ARK_NarutoRunCamYaw, 0))
            ARK_NarutoRunCamYaw = nil
            ARK_NarutoRunCamPitch = nil
        end
        narutoRunYaw = ply:EyeAngles().y
        narutoRunTurnAmount = 0
        lastSentValue = 0
        return
    end

    local rawSprinting = bit.band(cmd:GetButtons(), IN_SPEED) ~= 0
    if not rawSprinting then
        return
    end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)

    local dt = FrameTime()
    if dt <= 0 then dt = 0.015 end

    local camYaw = ARK_NarutoRunCamYaw or cmd:GetViewAngles().y

    local rawForward = cmd:GetForwardMove()
    local rawSide = cmd:GetSideMove()
    local hasInput = math.abs(rawForward) > 0.1 or math.abs(rawSide) > 0.1

    if hasInput then

        local inputAngle = math.deg(math.atan2(-rawSide, rawForward))
        local targetYaw = math.NormalizeAngle(camYaw + inputAngle)

        local diff = math.NormalizeAngle(targetYaw - narutoRunYaw)
        local turnSpeed = 22
        narutoRunYaw = math.NormalizeAngle(narutoRunYaw + diff * math.min(dt * turnSpeed, 1))
    end

    local angleDiff = math.NormalizeAngle(narutoRunYaw - camYaw)
    narutoRunTurnAmount = math.Clamp(angleDiff / 45, -1, 1)

    cmd:SetViewAngles(Angle(0, narutoRunYaw, 0))

    if hasInput then

        cmd:SetForwardMove(ply:GetRunSpeed())
        cmd:SetSideMove(0)

        cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_SPEED))
        cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_FORWARD))
    else

        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
    end

    if CurTime() - lastSendTime > 0.1 and math.abs(narutoRunTurnAmount - lastSentValue) > 0.03 then
        net.Start("NarutoRun_TurnAngle")
        net.WriteFloat(narutoRunTurnAmount)
        net.SendToServer()
        lastSendTime = CurTime()
        lastSentValue = narutoRunTurnAmount
    end
end)

