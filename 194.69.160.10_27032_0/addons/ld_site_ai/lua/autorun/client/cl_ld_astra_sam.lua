-- oink.industries
-- lua source: addons/ld_site_ai/lua/autorun/client/cl_ld_astra_sam.lua
local register = include("sam/modules/sh_ld_astra.lua")

-- Charge la commande avant l'ouverture du menu, même si SAM a été chargé tard (-> booléen).
local function installMenu()
    local menu = sam and sam.menu
    if not menu or not menu.open_menu then return false end
    if menu.open_menu == menu.LDAstraOpenMenu then return true end

    local open = menu.open_menu
    menu.LDAstraOpenMenu = function(...)
        register()
        return open(...)
    end
    menu.open_menu = menu.LDAstraOpenMenu
    return true
end

-- Rétablit les entrées si le module partagé a été chargé avant SAM (-> booléen).
local function boot()
    local registered = register()
    return installMenu() and registered
end

hook.Add("InitPostEntity", "LD.Astra.SAM", function() boot() end)
if not boot() then
    timer.Create("LD.Astra.SAM", 0.25, 120, function()
        if boot() then timer.Remove("LD.Astra.SAM") end
    end)
end

