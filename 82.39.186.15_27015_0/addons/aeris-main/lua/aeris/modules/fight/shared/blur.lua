-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/blur.lua
local meta = FindMetaTable("Player")

if SERVER then
    util.AddNetworkString("Aeris.Fight:AddBlur")
    util.AddNetworkString("Aeris.Fight:RemoveBlur")
    util.AddNetworkString("Aeris.Fight:DarkZoneEffect")
    util.AddNetworkString("Aeris.Fight:RemoveDarkZoneEffect")
    util.AddNetworkString("Aeris.Fight:WaterOverlay")
    util.AddNetworkString("Aeris.Fight:RemoveWaterOverlay")
end

local DARK_ZONE_MOTION_BLUR_ADD = 0.26
local DARK_ZONE_MOTION_BLUR_DRAW = 0.81
local DARK_ZONE_MOTION_BLUR_DELAY = 0.05
local DARK_ZONE_OVERLAY = Color(95, 25, 145, 255)
local WATER_OVERLAY_MATERIAL = "effects/water_warp01"
local WATER_OVERLAY_INTENSITY = 0.1

function meta:AddBlur(timeBlur, nMaxAlpha, cTint)
    nMaxAlpha = nMaxAlpha or 255
    cTint = cTint or Color(0, 0, 0, 255)
    self.AerisBlurCount = math.max((self.AerisBlurCount or 0) + 1, 0)

    if SERVER then
        net.Start("Aeris.Fight:AddBlur")
        net.WriteFloat(timeBlur or 0)
        net.WriteUInt(nMaxAlpha, 8)
        net.WriteColor(cTint)
        net.Send(self)

        if timeBlur and timeBlur > 0 then
            timer.Simple(timeBlur, function()
                if IsValid(self) then
                    self:RemoveBlur()
                end
            end)
        end
        return
    end

    if LocalPlayer().AerisBlurFrame == nil then
        local RNDX = Argon.RNDX
        LocalPlayer().AerisBlurFrame = vgui.Create("DPanel")
        LocalPlayer().AerisBlurFrame:SetSize(ScrW(), ScrH())
        LocalPlayer().AerisBlurFrame:SetPos(0, 0)
        LocalPlayer().AerisBlurFrame:SetMouseInputEnabled(false)
        LocalPlayer().AerisBlurFrame:SetKeyboardInputEnabled(false)
        LocalPlayer().AerisBlurFrame.alphaBlur = 0
        LocalPlayer().AerisBlurFrame.maxAlpha = nMaxAlpha
        LocalPlayer().AerisBlurFrame.tintColor = cTint
        LocalPlayer().AerisBlurFrame.Paint = function(s, w, h)
            s.alphaBlur = Lerp(FrameTime() * 0.5, s.alphaBlur, s.maxAlpha or 255)
            local cTintColor = s.tintColor or Color(0, 0, 0, 255)
            RNDX.Draw(0, 0, 0, w, h, Color(cTintColor.r, cTintColor.g, cTintColor.b, s.alphaBlur), RNDX.BLUR)
        end
    else
        local oFrame = LocalPlayer().AerisBlurFrame
        oFrame.maxAlpha = math.max(oFrame.maxAlpha or 0, nMaxAlpha)
        oFrame.tintColor = cTint
        local RNDX = Argon.RNDX
        oFrame.Paint = function(s, w, h)
            s.alphaBlur = Lerp(FrameTime() * 0.5, s.alphaBlur, s.maxAlpha or 255)
            local cTintColor = s.tintColor or Color(0, 0, 0, 255)
            RNDX.Draw(0, 0, 0, w, h, Color(cTintColor.r, cTintColor.g, cTintColor.b, s.alphaBlur), RNDX.BLUR)
        end
    end
end

function meta:AddDarkZoneEffect(timeEffect)
    if Aeris.Fight.IsStaffOnDuty(self) then return end

    timeEffect = timeEffect or 0

    if SERVER then
        net.Start("Aeris.Fight:DarkZoneEffect")
        net.WriteFloat(timeEffect)
        net.Send(self)

        local sTimer = "Aeris.Fight:DarkZoneEffect:" .. self:SteamID64()
        timer.Remove(sTimer)
        if timeEffect > 0 then
            timer.Create(sTimer, timeEffect, 1, function()
                if IsValid(self) then
                    self:RemoveDarkZoneEffect()
                end
            end)
        end

        return
    end

    local nEndTime = timeEffect > 0 and (CurTime() + timeEffect) or nil
    local tEffect = LocalPlayer().AerisDarkZoneEffect

    if tEffect and tEffect.endTime then
        tEffect.endTime = math.max(tEffect.endTime, nEndTime or tEffect.endTime)
    else
        LocalPlayer().AerisDarkZoneEffect = {
            endTime = nEndTime,
            overlayAlpha = 0,
        }
    end
end

function meta:RemoveDarkZoneEffect()
    if SERVER then
        timer.Remove("Aeris.Fight:DarkZoneEffect:" .. self:SteamID64())
        net.Start("Aeris.Fight:RemoveDarkZoneEffect")
        net.Send(self)
        return
    end

    LocalPlayer().AerisDarkZoneEffect = nil
end

function meta:RemoveBlur()
    self.AerisBlurCount = math.max((self.AerisBlurCount or 0) - 1, 0)

    if SERVER then
        net.Start("Aeris.Fight:RemoveBlur")
        net.Send(self)
        return
    end

    if not LocalPlayer().AerisBlurFrame then return end

    local RNDX = Argon.RNDX
    LocalPlayer().AerisBlurFrame.Paint = function(s, w, h)
        s.alphaBlur = Lerp(FrameTime() * 10, s.alphaBlur, 0)
        RNDX.Draw(0, 0, 0, w, h, Color(0, 0, 0, s.alphaBlur), RNDX.BLUR)
        if s.alphaBlur <= 1 then
            s:Remove()
            LocalPlayer().AerisBlurFrame = nil
        end
    end
end

function meta:AddWaterOverlay(timeEffect, nIntensity)
    timeEffect = timeEffect or 0
    nIntensity = nIntensity or WATER_OVERLAY_INTENSITY

    if SERVER then
        net.Start("Aeris.Fight:WaterOverlay")
        net.WriteFloat(timeEffect)
        net.WriteFloat(nIntensity)
        net.Send(self)

        local sTimer = "Aeris.Fight:WaterOverlay:" .. self:SteamID64()
        timer.Remove(sTimer)
        if timeEffect > 0 then
            timer.Create(sTimer, timeEffect, 1, function()
                if IsValid(self) then
                    self:RemoveWaterOverlay()
                end
            end)
        end

        return
    end

    local nEndTime = timeEffect > 0 and (CurTime() + timeEffect) or nil
    local tEffect = LocalPlayer().AerisWaterOverlay

    if tEffect and tEffect.endTime then
        tEffect.endTime = math.max(tEffect.endTime, nEndTime or tEffect.endTime)
        tEffect.intensity = nIntensity
    else
        LocalPlayer().AerisWaterOverlay = {
            endTime = nEndTime,
            intensity = nIntensity,
        }
    end
end

function meta:RemoveWaterOverlay()
    if SERVER then
        timer.Remove("Aeris.Fight:WaterOverlay:" .. self:SteamID64())
        net.Start("Aeris.Fight:RemoveWaterOverlay")
        net.Send(self)
        return
    end

    LocalPlayer().AerisWaterOverlay = nil
end

if CLIENT then
    net.Receive("Aeris.Fight:AddBlur", function()
        LocalPlayer():AddBlur(net.ReadFloat(), net.ReadUInt(8), net.ReadColor())
    end)

    net.Receive("Aeris.Fight:RemoveBlur", function()
        LocalPlayer():RemoveBlur()
    end)

    net.Receive("Aeris.Fight:DarkZoneEffect", function()
        LocalPlayer():AddDarkZoneEffect(net.ReadFloat())
    end)

    net.Receive("Aeris.Fight:RemoveDarkZoneEffect", function()
        if not IsValid(LocalPlayer()) then return end

        LocalPlayer():RemoveDarkZoneEffect()
    end)

    net.Receive("Aeris.Fight:WaterOverlay", function()
        LocalPlayer():AddWaterOverlay(net.ReadFloat(), net.ReadFloat())
    end)

    net.Receive("Aeris.Fight:RemoveWaterOverlay", function()
        if not IsValid(LocalPlayer()) then return end

        LocalPlayer():RemoveWaterOverlay()
    end)

    hook.Add("RenderScreenspaceEffects", "Aeris.Fight:DarkZoneEffect", function()
        local tEffect = LocalPlayer().AerisDarkZoneEffect
        if not tEffect then return end
        if tEffect.endTime and CurTime() >= tEffect.endTime then
            LocalPlayer().AerisDarkZoneEffect = nil
            return
        end

        DrawMotionBlur(DARK_ZONE_MOTION_BLUR_ADD, DARK_ZONE_MOTION_BLUR_DRAW, DARK_ZONE_MOTION_BLUR_DELAY)
    end)

    hook.Add("RenderScreenspaceEffects", "Aeris.Fight:WaterOverlay", function()
        local tEffect = LocalPlayer().AerisWaterOverlay
        if not tEffect then return end
        if tEffect.endTime and CurTime() >= tEffect.endTime then
            LocalPlayer().AerisWaterOverlay = nil
            return
        end

        DrawMaterialOverlay(WATER_OVERLAY_MATERIAL, tEffect.intensity or WATER_OVERLAY_INTENSITY)
    end)

    hook.Add("HUDPaint", "Aeris.Fight:DarkZoneEffect", function()
        local tEffect = LocalPlayer().AerisDarkZoneEffect
        if not tEffect then return end
        if tEffect.endTime and CurTime() >= tEffect.endTime then return end

        local nTargetAlpha = math.floor(DARK_ZONE_MOTION_BLUR_DRAW * 255)
        tEffect.overlayAlpha = Lerp(FrameTime() * 5, tEffect.overlayAlpha or 0, nTargetAlpha)

        surface.SetDrawColor(DARK_ZONE_OVERLAY.r, DARK_ZONE_OVERLAY.g, DARK_ZONE_OVERLAY.b, tEffect.overlayAlpha)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end)
end

