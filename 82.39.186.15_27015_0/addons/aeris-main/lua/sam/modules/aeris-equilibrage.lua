-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-equilibrage.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("equilibrage")
    :SetPermission("aeris_equilibrage", "superadmin")
    :Help("Ouvre le menu d'équilibrage des attaques.")
    :OnExecute(function(ply)
        if not IsValid(ply) then return end
        ply:ConCommand("equilibrage")
    end)
:End()

