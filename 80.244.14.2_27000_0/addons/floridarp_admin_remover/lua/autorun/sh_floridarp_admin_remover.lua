-- oink.industries
-- lua source: addons/floridarp_admin_remover/lua/autorun/sh_floridarp_admin_remover.lua
-- FloridaRP Admin Remover 2.1 - shared permission checks, server-authoritative removal.
if SERVER then AddCSLuaFile() end

local props = {
    prop_physics = true, prop_physics_multiplayer = true,
    prop_physics_override = true, prop_dynamic = true,
    prop_dynamic_override = true, prop_ragdoll = true
}

-- Identical privileges for both exact ULX groups. No inheritance requirement.
local function authorized(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local rank = string.lower(tostring(ply:GetUserGroup() or ""))
    return rank == "admin" or rank == "superadmin"
end

local function eligible(ent)
    if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() or ent:IsNPC()
        or ent:IsWeapon() or ent:CreatedByMap() then return false end
    return props[ent:GetClass()] == true or ent:IsVehicle()
        or ent:GetMoveType() == MOVETYPE_VPHYSICS
end

local function rootVehicle(ent)
    if not IsValid(ent) or not ent:IsVehicle() then return ent end
    local p = ent:GetParent()
    while IsValid(p) and p:IsVehicle() do
        ent = p
        p = ent:GetParent()
    end
    return ent
end

local function targetAllowed(ent)
    return eligible(ent) and eligible(rootVehicle(ent))
end

local function canMove(ply, ent)
    return authorized(ply) and targetAllowed(ent)
end

local function override(event, ply, a, b, c, d)
    if event ~= "PhysgunPickup" and event ~= "CanPlayerUnfreeze"
        and event ~= "CanTool" and event ~= "CanProperty" then return end
    if not authorized(ply) then return end
    if event == "PhysgunPickup" or event == "CanPlayerUnfreeze" then
        if canMove(ply, a) then return true end
    elseif event == "CanTool" then
        -- Only single-target remover. Do not grant unrelated tools.
        if b == "remover" and (d == nil or d == 1) and a
            and targetAllowed(a.Entity) then return true end
    elseif event == "CanProperty" then
        if (a == "remove" or a == "floridarp_admin_remove") and targetAllowed(b) then
            return true
        end
    end
end

-- Standard hooks are a fallback for hook libraries that cache their dispatcher.
for _, event in ipairs({"PhysgunPickup", "CanPlayerUnfreeze", "CanTool", "CanProperty"}) do
    local name = event
    hook.Add(name, "FloridaRP_AdminRemover2_Allow", function(...)
        return override(name, ...)
    end)
end

-- A normal hook may lose to another hook's earlier false return.
-- Intercept only the four permission events and only the authorized targets.
-- All other calls, including other ranks, use the existing dispatcher unchanged.
local installed = false
local function installDispatcher()
    if installed then return end
    installed = true
    local original = hook.Call
    hook.Call = function(event, gm, ...)
        local result = override(event, ...)
        if result ~= nil then return result end
        return original(event, gm, ...)
    end
end
hook.Add("InitPostEntity", "FloridaRP_AdminRemover2_Init", function()
    timer.Simple(0, installDispatcher)
end)

if SERVER then
    local function logAction(ply, ent)
        local msg = string.format("[FloridaRP Admin Remover] %s (%s) supprime %s (%s)",
            ply:Nick(), ply:SteamID(), ent:GetClass(), ent:GetModel() or "?")
        print(msg)
        file.Append("floridarp_admin_remover.txt", os.date("%Y-%m-%d %H:%M:%S") .. " " .. msg .. "\n")
    end

    local function removeEntity(ply, target)
        if not authorized(ply) then return end
        if not targetAllowed(target) then
            ply:ChatPrint("[FloridaRP] Cible non autorisee (props, vehicules et objets physiques uniquement).")
            return
        end
        local ent = rootVehicle(target)
        if ent:IsVehicle() then
            for _, occupant in ipairs(player.GetAll()) do
                if occupant:InVehicle() then
                    local seat = occupant:GetVehicle()
                    while IsValid(seat) do
                        if seat == ent then occupant:ExitVehicle() break end
                        seat = seat:GetParent()
                    end
                end
            end
        end
        if not IsValid(ent) then return end
        logAction(ply, ent)
        if FloridaRPLogs and type(FloridaRPLogs.Record) == "function" then
            local owner
            if ent.CPPIGetOwner then
                local ok, result = pcall(ent.CPPIGetOwner, ent)
                if ok and IsValid(result) and result:IsPlayer() then owner = result end
            end
            pcall(FloridaRPLogs.Record, ent:IsVehicle() and "Vehicules" or "Objets",
                ply, owner, "Suppression admin directe : " .. ent:GetClass() .. " | " .. (ent:GetModel() or "?"))
        end
        ent:Remove()
        ply:ChatPrint("[FloridaRP] Objet supprime.")
    end

    local function removeTarget(ply)
        if not authorized(ply) then return end
        removeEntity(ply, ply:GetEyeTrace().Entity)
    end

    concommand.Add("florida_remove", removeTarget)
    hook.Add("PlayerSay", "FloridaRP_AdminRemover_Chat", function(ply, msg)
        if string.Trim(string.lower(msg)) ~= "!supprimer" or not authorized(ply) then return end
        removeTarget(ply)
        return ""
    end)

    -- Direct server-authorized action, independent of prop protection.
    util.AddNetworkString("FloridaRP_AdminRemover2_Remove")
    net.Receive("FloridaRP_AdminRemover2_Remove", function(_, ply)
        if not authorized(ply) then return end
        local ent = net.ReadEntity()
        if not targetAllowed(ent) then return end
        if ply:EyePos():DistToSqr(ent:WorldSpaceCenter()) > 4096 * 4096 then return end
        removeEntity(ply, ent)
    end)

    print("[FloridaRP Admin Remover] v2.1 charge.")
else
    -- Dedicated action in the C context menu. Server rechecks the rank and target.
    properties.Add("floridarp_admin_remove", {
        MenuLabel = "FloridaRP - Supprimer (Admin / Superadmin)",
        Order = 1001,
        MenuIcon = "icon16/delete.png",
        Filter = function(self, ent, ply)
            return authorized(ply) and targetAllowed(ent)
        end,
        Action = function(self, ent)
            if not self:Filter(ent, LocalPlayer()) then return end
            Derma_Query("Supprimer cet objet ?", "FloridaRP",
                "Supprimer", function()
                    if not IsValid(ent) then return end
                    net.Start("FloridaRP_AdminRemover2_Remove")
                    net.WriteEntity(ent)
                    net.SendToServer()
                end, "Annuler")
        end
    })
end

