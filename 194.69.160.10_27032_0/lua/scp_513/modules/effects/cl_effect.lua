-- oink.industries
-- lua source: lua/scp_513/modules/effects/cl_effect.lua
-- SCP-513, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2025 MrMarrant.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

local AddAlpha = 0.1
local DrawAlpha = 0.2
local Delay = 0.05
local tab = {
    [ "$pp_colour_addr" ] = 0,
    [ "$pp_colour_addg" ] = 0,
    [ "$pp_colour_addb" ] = 0,
    [ "$pp_colour_brightness" ] = 0,
    [ "$pp_colour_contrast" ] = 1,
    [ "$pp_colour_colour" ] = 1,
    [ "$pp_colour_mulr" ] = 0,
    [ "$pp_colour_mulg" ] = 0,
    [ "$pp_colour_mulb" ] = 0
}

net.Receive(SCP_513_CONFIG.StartEffect, function()
    local ply = LocalPlayer()
    scp_513.StartEffect(ply)
end)

net.Receive(SCP_513_CONFIG.RemoveClientEffect, function ()
    local ply = LocalPlayer()
    scp_513.RemoveEffect(ply)
end)

net.Receive(SCP_513_CONFIG.SetConvarClientSide, function ()
    local name = net.ReadString()
    local value = net.ReadUInt(14)
    SCP_513_CONFIG[name] = value
end)

local function MoveEntToAPos(ply, ent, targetPos, velocity, toRemove)
    if not IsValid(ent) or not targetPos then return end

    local isEnt = IsEntity(targetPos)

    hook.Add("Think", "Think.SCP513_MoveEntToAPos_" .. ent:EntIndex(), function()
        if not IsValid(ent) or not IsValid(ply) then return end
        local direction = (targetPos - ent:GetPos()):GetNormalized()
        local newPos = ent:GetPos() + direction * velocity

        ent:SetPos(newPos)
        if (ent:GetPos():Distance(targetPos) <= 2) then
            hook.Remove("Think", "Think.SCP513_MoveEntToAPos_" .. ent:EntIndex())
            if (toRemove) then
                ent:Remove()
                ply.SCP513_1 = nil
                hook.Call( "SetNextPhase1", nil, ply )
            end
        end
    end)
end


local function IsSeeingPos(ply, entPos)
    if IsValid(ply) then
        local plyAngles = ply:EyeAngles()
        local viewVector = plyAngles:Forward()

        local entDir = (entPos - ply:EyePos()):GetNormalized()

        return viewVector:Dot(entDir) >= math.cos(math.rad(40))
    end
    return false
end

local function IsBonesInFOV(ply, ent)
    for i = 0, ent:GetBoneCount() - 1 do
        local bonePos = ent:GetBonePosition( i )
        local hasSeen = IsSeeingPos(ply, bonePos)
        if (hasSeen) then return hasSeen end
    end
    return false
end

local function CreateBackWardSound(ply, soundName, duration)
    if (IsValid(ply.SCP513_BackWardSound) or IsValid(ply.SCP513_1)) then return end
    ply.SCP513_BackWardSound = ents.CreateClientside( "scp_513_backward" )
    ply.SCP513_BackWardSound:Spawn()
    ply.SCP513_BackWardSound:Activate()
    ply.SCP513_BackWardSound:SetPos(ply:GetPos() + ply:GetForward() * - 200)
    ply.SCP513_BackWardSound:StartSound(soundName, ply, duration)
end

local function SetData513_1(ply)
    local posForward = ply:GetForward() * -10
    local formatVector = Vector(posForward.x, posForward.y, 0)
    local newPos = ply:GetPos()
    while (newPos:Distance(ply:GetPos()) < 60) do
        newPos = newPos + formatVector
    end
    newPos.z = newPos.z + 1.3 --? Fix correct z pos
    local angle = Angle(0, ply:EyeAngles().y, 0)

    ply.SCP513_1:SetPos( newPos )
    ply.SCP513_1:SetAngles( angle )
end

function scp_513.RemoveEffect(ply)
    hook.Remove("HUDPaint", "HUDPaint.SCP_513_Phase0_".. ply:EntIndex())
    hook.Remove("RenderScreenspaceEffects", "RenderScreenspaceEffects.SCP513_Phase1_".. ply:EntIndex())
    hook.Remove("Think", "Think.SCP_513_HasPlayerSeen_".. ply:EntIndex())
    timer.Remove("SCP_513_RemovePhase0_".. ply:EntIndex())
    timer.Remove("SCP_513_NextPhase1_".. ply:EntIndex())
    timer.Remove("SCP_513_NextPhase2_".. ply:EntIndex())
    timer.Remove("SCP_513_NextPhase3_".. ply:EntIndex())
    timer.Remove("SCP_513_Phase3_ResetModels_".. ply:EntIndex())
    timer.Remove("SCP_513_RemoveBackWardSound_".. ply:EntIndex())
    if (IsValid(ply.SCP513_1)) then 
        ply.SCP513_1:Remove()
        ply.SCP513_1 = nil
    end
    if (IsValid(ply.SCP513_BackWardSound)) then ply.SCP513_BackWardSound:Remove() end
    if (ply.SCP513_EntsPhase3) then
        for key, value in ipairs(ply.SCP513_EntsPhase3) do
            if (IsValid(value)) then
                value:SetModel(value.SCP513_OldModel)
            end
        end
    end
    ply.SCP513_Affected = nil
end

function scp_513.StartEffect(ply)
    CreateBackWardSound(ply, "scp_513/respiration.wav", 10)
    scp_513.Phase0(ply, true)
    if (not ply.SCP513_Affected) then
        ply.SCP513_Affected = true
        hook.Call( "SetNextPhase1", nil, ply )
        local delayPhase2 = 60
        local delayPhase3 = delayPhase2 + 60
        timer.Create("SCP_513_Phase2_" .. ply:EntIndex(), delayPhase2, 1, function()
            if (not IsValid(ply)) then return end
            hook.Call( "SetNextPhase2", nil, ply )
        end)
        timer.Create("SCP_513_Phase3_" .. ply:EntIndex(), delayPhase3, 1, function()
            if (not IsValid(ply)) then return end
            hook.Call( "SetNextPhase3", nil, ply )
        end)
    end
end

function scp_513.Phase0(ply, contrast)
    if (timer.Exists( "SCP_513_RemovePhase0_" .. ply:EntIndex())) then return end

    local CurentTime = CurTime()
    local maxTime = 5

    hook.Add("HUDPaint", "HUDPaint.SCP_513_Phase0_" .. ply:EntIndex(), function()
        if (not IsValid(ply)) then return end

        local timePassed = CurTime() - CurentTime
        if (contrast) then tab[ "$pp_colour_contrast" ] = math.Clamp(timePassed / maxTime, 0, 1) end

        DrawColorModify( tab )
        cam.Start3D()
            render.SetStencilEnable( true )
            render.SetStencilWriteMask( 1 )
            render.SetStencilTestMask( 1 )
            render.SetStencilReferenceValue( 1 )
            render.SetStencilFailOperation( STENCIL_KEEP )
            render.SetStencilZFailOperation( STENCIL_KEEP )

            render.SetStencilCompareFunction( STENCIL_ALWAYS )
            render.SetStencilPassOperation( STENCIL_REPLACE )

            render.SetStencilEnable( false )
        cam.End3D()

        DrawMotionBlur( AddAlpha, DrawAlpha, Delay )
    end)

    timer.Create( "SCP_513_RemovePhase0_" .. ply:EntIndex(), maxTime, 1, function()
        if (not IsValid(ply)) then return end
        hook.Remove("HUDPaint", "HUDPaint.SCP_513_Phase0_" .. ply:EntIndex())
    end )
end

function scp_513.Phase1(ply)
    if (ply.SCP513_1) then return end

    ply.SCP513_1 = ents.CreateClientside( "scp_513_1" )
    SetData513_1(ply)
    local CurentTime = CurTime()
    local maxTime = 4
    ply.SCP513_1:Spawn()
    ply.SCP513_1:Activate()

    hook.Add("Think", "Think.SCP_513_HasPlayerSeen_" .. ply:EntIndex(), function()
        if (not IsValid(ply)) then return end

        local timePassed = CurTime() - CurentTime
        local HasSeen = IsBonesInFOV(ply, ply.SCP513_1)

        if HasSeen then
            hook.Remove("Think", "Think.SCP_513_HasPlayerSeen_" .. ply:EntIndex())
            ply:EmitSound( "scp_513/it_can_touch_you.wav" )
            ply.SCP513_1:ResetSequence( "run" )
            scp_513.Phase0(ply, true) -- TODO : Faire juste un effet de flou ? Passer un tab en param ?
            MoveEntToAPos(ply, ply.SCP513_1, ply.SCP513_1:GetPos() + ply.SCP513_1:GetForward() * - 5000, 2, true)
        elseif (timePassed >= maxTime) then --? We replace the position if player didnt see the entity since 4 seconds
            SetData513_1(ply)
            CurentTime = CurTime()
        end
    end)
end

function scp_513.Phase2(ply)
    net.Start(SCP_513_CONFIG.SetPhase2)
    net.SendToServer()
    ply:EmitSound("scp_513/sfx_phase_2.mp3", 75, math.random(90, 110))
    scp_513.Phase0(ply, false)
    hook.Call( "SetNextPhase2", nil, ply )
end

function scp_513.Phase3(ply)
    local filterEnts, entsFound = scp_513.GetInSpherePlayers(ply, 1000)
    if (next(filterEnts) == nil) then hook.Call( "SetNextPhase3", nil, ply ) return end
    for key, value in ipairs(filterEnts) do
        value.SCP513_OldModel = value:GetModel()
        value:SetModel("models/scp_513/scp_513_1.mdl")
    end
    ply:EmitSound( "scp_513/light_on.mp3")
    ply.SCP513_EntsPhase3 = filterEnts
    timer.Create("SCP_513_Phase3_ResetModels_" .. ply:EntIndex(), 2, 1, function()
        if not IsValid(ply) then return end
        for key, value in ipairs(filterEnts) do
            if (IsValid(value)) then
                value:SetModel(value.SCP513_OldModel)
            end
        end
        ply:EmitSound( "scp_513/light_off.mp3")
        hook.Call( "SetNextPhase3", nil, ply )
    end)
end

-- CUSTOMS HOOKS
hook.Add("SetNextPhase1", "SetNextPhase1.SCP_513", function(ply)

    local interval = SCP_513_CONFIG.ClientIntervalPhase1
    local delayPhase = math.random(interval - 5, interval + 5)
    timer.Create( "SCP_513_NextPhase1_" .. ply:EntIndex(), delayPhase, 1, function()
        if (not IsValid(ply)) then return end
        scp_513.Phase1(ply)
    end )
end)

hook.Add("SetNextPhase2", "SetNextPhase2.SCP_513", function(ply)
    local interval = SCP_513_CONFIG.ClientIntervalPhase2
    local delayPhase = math.random(interval - 5, interval + 5)
    timer.Create( "SCP_513_NextPhase2_" .. ply:EntIndex(), delayPhase, 1, function()
        if (not IsValid(ply)) then return end
        scp_513.Phase2(ply)
    end )
end)

hook.Add("SetNextPhase3", "SetNextPhase3.SCP_513", function(ply)
    local interval = SCP_513_CONFIG.ClientIntervalPhase3
    local delayPhase = math.random(interval - 5, interval + 5)
    timer.Create( "SCP_513_NextPhase3_" .. ply:EntIndex(), delayPhase, 1, function()
        if (not IsValid(ply)) then return end
        scp_513.Phase3(ply)
    end )
end)
