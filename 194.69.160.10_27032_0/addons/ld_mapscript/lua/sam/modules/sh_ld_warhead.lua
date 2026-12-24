-- oink.industries
-- lua source: addons/ld_mapscript/lua/sam/modules/sh_ld_warhead.lua
local sam = _G.sam
if not sam or not sam.command then return end
sam.command.set_category("SCP")
if not sam.command.get_command("warhead") then
    sam.command.new("warhead")
        :SetPermission("ld_mapscript_approve_warhead", "admin")
        :Help("Ouvre les demandes d'activation Alpha et Omega.")
        :OnExecute(function(ply)
            if SERVER and _G.LDWarhead then _G.LDWarhead.Action(ply, "status") end
        end)
    :End()
end

if SERVER then
    local IsStaff = include("ld_mapscript/sv_sam_ranks.lua")

    -- Initialise les droits staff sans ecraser les refus explicites des rangs.
    local function Grant()
        if not sam.ranks or not sam.ranks.ranks_loaded() then return end
        for name in pairs(sam.ranks.get_ranks() or {}) do
            local rank = sam.ranks.get_rank(name)
            if rank and rank.data.permissions.ld_mapscript_approve_warhead == nil and IsStaff(name) then
                sam.ranks.give_permission(name, "ld_mapscript_approve_warhead")
            end
        end
    end
    hook.Add("SAM.LoadedRanks", "LD.Warhead.Ranks", Grant)
    timer.Simple(3, Grant)
end

