-- oink.industries
-- lua source: addons/lp_vol/lua/lp_vol/cl_vol.lua
--[[-------------------------------------------------------------------------
    lp_vol : client — l'armoire serveur de l'addon dans la catégorie « Liberty Paris » du menu des entités (au lieu de
    « Autres »), avec un nom français. On modifie la liste du menu (list « SpawnableEntities »), pas l'addon.
    Si le menu est déjà construit quand on passe, il est reconstruit une fois (spawnmenu_reload).
---------------------------------------------------------------------------]]
local CLASSE = "hacktool_server"

local function ranger()
    local l = list.GetForEdit("SpawnableEntities")
    local e = l and l[CLASSE]
    if not e then return false end
    if e.Category == "Liberty Paris" then return true end
    e.Category = "Liberty Paris"
    e.PrintName = "Armoire serveur (piratable)"
    if IsValid(g_SpawnMenu) then RunConsoleCommand("spawnmenu_reload") end
    return true
end

hook.Add("OnGamemodeLoaded", "LPVol.Menu", function() ranger() end)
hook.Add("InitPostEntity", "LPVol.Menu", function() ranger() end)

