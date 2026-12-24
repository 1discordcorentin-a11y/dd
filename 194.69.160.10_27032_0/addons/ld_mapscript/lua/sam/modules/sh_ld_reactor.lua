-- oink.industries
-- lua source: addons/ld_mapscript/lua/sam/modules/sh_ld_reactor.lua
local sam = _G.sam
if not sam or not sam.command then return end
local command = sam.command
local permission = "ld_mapscript_approve_meltdown"
command.set_category("SCP")
for _, action in ipairs({"status", "approve", "revoke", "abort"}) do
    local name = "reactor_" .. action
    if not command.get_command(name) then
        local cmd = command.new(name)
            :SetPermission(permission, "admin")
            :Help("Réacteur : " .. action .. " (incident en cours)")
            :DisableNotify()
            :OnExecute(function(ply)
                if SERVER and LDMapScriptSafety then LDMapScriptSafety.Action(ply, action) end
            end)
        if action == "status" then cmd:Aliases("reactor", "reacteur") end
        cmd:End()
    end
end

-- Enregistre aussi le droit si les commandes existaient déjà dans ce realm.
local permissions = sam.permissions
if permissions and permissions.exists and not permissions.exists(permission) then
    permissions.add(permission, "Commands - SCP", "admin")
end

if SERVER then
    local IsStaff = include("ld_mapscript/sv_sam_ranks.lua")

    -- Initialise les rangs staff existants sans ecraser une decision explicite.
    local function Grant()
        if not sam.ranks or not sam.ranks.ranks_loaded() then return end
        for name in pairs(sam.ranks.get_ranks() or {}) do
            local rank = sam.ranks.get_rank(name)
            if rank and rank.data.permissions[permission] == nil and IsStaff(name) then
                sam.ranks.give_permission(name, permission)
            end
        end
    end
    hook.Add("SAM.LoadedRanks", "LD.Reactor.Ranks", Grant)
    timer.Simple(3, Grant)
end

