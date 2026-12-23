-- oink.industries
-- lua source: addons/sreport/lua/s_report/core/cl_sits.lua
sReport = sReport or {}
sReport.sits = sReport.sits or {}

local lastSent = CurTime()
local updateAFKStatus = function(afk)
    local curtime = CurTime()

    if tobool(sReport.GetNetVar(LocalPlayer(), "isAway")) == afk or curtime - lastSent < .1 then return end


    net.Start("sReport:Networking")
    net.WriteUInt(3, 3)
    net.WriteUInt(0, 2)
    net.WriteBit(afk and 1 or 0)
    net.SendToServer()

    lastSent = curtime
end

sReport.sits.syncSit = function(plys)
    sReport.sits[plys.sit_id] = plys

    if !IsValid(sReport.sit_menu) then sReport.sits.CreateSitPanel() end
    sReport.sit_menu:SetVisible(true)

    for k, v in ipairs(sReport.sit_menu.frame:GetChildren()) do
        if v.isply then v:Remove() end
    end

    for k, v in ipairs(plys) do
        sReport.sits.AddPlayer(v)
    end

    local meta = FindMetaTable("Player")
    local ent_meta = FindMetaTable("Entity")
    
    sReport.oldAlive = sReport.oldAlive or meta.Alive
    sReport.oldGetPos = sReport.oldGetPos or ent_meta.GetPos
    sReport.oldTraceLine = sReport.oldTraceLine or util.TraceLine

    function meta:Alive(...)
        local alive = sReport.oldAlive(self, ...)

        if sReport.GetNetVar(LocalPlayer(), "sit") != sReport.GetNetVar(self, "sit") then return false end

        return alive
    end

    function meta:GetPos(...)
        if self == LocalPlayer() or sReport.GetNetVar(LocalPlayer(), "sit") == sReport.GetNetVar(self, "sit") then return sReport.oldGetPos(self, ...) end

        return Vector(-9999, 0, -9999)
    end

    util.TraceLine = function(tr)
        tr.filter = function( ent ) return ent != LocalPlayer() and sReport.GetNetVar(LocalPlayer(), "sit") == sReport.GetNetVar(ent, "sit") end
    

        return sReport.oldTraceLine(tr)
    end

    hook.Add("ShouldCollide", "sR:PreventHittingPlayersNotInSit", function(ent1, ent2)
        if sReport.GetNetVar(ent1, "sit") != sReport.GetNetVar(ent2, "sit") then
            return false
        end
    end)

    local lply = LocalPlayer()
    local lastMove, lastMouseX, lastMouseY, afkType, lastResult = CurTime(), gui.MouseX(), gui.MouseY(), 0
    local lastAng = IsValid(lply) and lply:GetAngles() or Vector(0,0,0)

    hook.Add("KeyPress", "sR:AFKDetection", function()
        lastMove = CurTime()
        updateAFKStatus(false)
    end)

    hook.Add("Think", "sR:AFKDetectionHandeler", function()
        local ply = LocalPlayer()
        local nextResult = !system.HasFocus()
        local curtime = CurTime()

        if IsValid(ply) then
            local ang = ply:GetAngles()
            if lastAng != ang or lastMouseX != gui.MouseX() or lastMouseY != gui.MouseY() then lastMove = curtime end

            lastAng, lastMouseX, lastMouseY = ang, gui.MouseX(), gui.MouseY()
        end

        if curtime - lastMove > 10 then nextResult = true end

        if nextResult != lastResult then
            updateAFKStatus(nextResult)
            lastResult = nextResult
        end
    end)

    hook.Add("PlayerFootstep", "sR:PreventFootstepNotInSit", function( ply )
        if sReport.GetNetVar(LocalPlayer(), "sit") != sReport.GetNetVar(ply, "sit") then
            return true
        end
    end)
end

sReport.sits.RemoveFromSit = function(sit_id, identifier)
    local cur_sit, lply = sReport.sits[sit_id], LocalPlayer()

    if identifier == lply:SteamID64() or identifier == lply:EntIndex() then
        sReport.sits.CloseSit()
        sReport.IsSitActive = nil

        if cur_sit then sReport.sits[sit_id] = nil end
    end

    if !cur_sit then return end

    for k,v in ipairs(cur_sit) do
        if identifier == v.sid64 or (tonumber(identifier) or 0) == v.entIndex then
            table.remove(cur_sit, k)

            break
        end
    end

    if !IsValid(sReport.sit_menu) then return end

    for k,v in ipairs(sReport.sit_menu.frame:GetChildren()) do
        if v.isply and identifier == v.identifier then
            v:Remove()
        break end
    end

    sReport.sit_menu.Resize()
end

sReport.sits.CloseSit = function()
    if sReport.CloseSitTools then sReport.CloseSitTools() end
    if IsValid(sReport.sit_menu) then
        sReport.sit_menu:SetVisible(false)
        sReport.sit_menu.dropdownOpen = nil
    end

    local meta = FindMetaTable("Player")
    util.TraceLine = sReport.oldTraceLine or util.TraceLine
    meta.GetPos = sReport.oldGetPos or meta.GetPos
    meta.Alive = sReport.oldAlive or meta.Alive

    hook.Remove("ShouldCollide", "sR:PreventHittingPlayersNotInSit")
    hook.Remove("PlayerFootstep", "sR:PreventFootstepNotInSit")
    hook.Remove("Think", "sR:AFKDetectionHandeler")
    hook.Remove("KeyPress", "sR:AFKDetection")
end

local function handleRendering(ply, hide)
    if !IsValid(ply) then return end
    
    if hide then
        ply.RenderOverride = function(self)
            self:DrawShadow(false)

            local wep = self:GetActiveWeapon()
            if IsValid(wep) and !wep.sRTreated then
                wep.sRTreated = true
                wep.sROldRenderMode = wep:GetRenderMode()
                wep.sROldColor = wep:GetColor()
                wep.RenderOverride = function(self) wep:SetRenderMode(RENDERMODE_TRANSALPHA) wep:SetColor(color_transparent) self:DrawShadow(false) return end 
            end
        end
    else
        ply.RenderOverride = nil
        ply:DrawShadow(true)

        for k,v in ipairs(ply:GetWeapons()) do
            if !v.sRTreated then continue end
            v.RenderOverride = nil
            v.sRTreated = nil

            v:SetRenderMode(v.sROldRenderMode or RENDERMODE_NORMAL)
            v:SetColor(v.sROldColor or color_white)

            v.sROldRenderMode = nil
            v.sROldColor = nil
        end
    end
end

hook.Add("OnEntityCreated", "sR:HandleNewPeople", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) and ply:IsPlayer() then handleRendering(ply, sReport.GetNetVar(LocalPlayer(), "sit") and sReport.GetNetVar(LocalPlayer(), "sit") != sReport.GetNetVar(ply, "sit")) end    
    end)
end)

hook.Add("ShouldCollide", "sR:PreventHittingPlayersNotInSit", function(ent1, ent2)
    if !ent1:IsPlayer() or !ent2:IsPlayer() then return end

    if sReport.GetNetVar(ent1, "sit") != sReport.GetNetVar(ent2, "sit") then
        return false
    end
end)

hook.Add("sR:ChangedNWVar", "sR:HandleShowPeople", function(ply, var, val)
    if var == "sit" then
        if val == 0 then
            sReport.NWVals[ply][var] = nil
        end

        if ply == LocalPlayer() then
            surface.PlaySound("buttons/button9.wav")

            for k,v in ipairs(player.GetAll()) do
                handleRendering(v, sReport.GetNetVar(LocalPlayer(), "sit") and sReport.GetNetVar(LocalPlayer(), "sit") != sReport.GetNetVar(v, "sit") and val != "")
            end
        end

        handleRendering(ply, sReport.GetNetVar(LocalPlayer(), "sit") and sReport.GetNetVar(LocalPlayer(), "sit") != sReport.GetNetVar(ply, "sit"))
    end
end)
