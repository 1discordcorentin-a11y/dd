-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_ouverture.lua
-- ============================================================================
--  MENU STAFF ARKAIA — touche d'ouverture (client)
--
--  Par défaut MS.Config.Touche (F7). Si ark_keybindings est chargé, l'action
--  « Menu staff » y est inscrite : le joueur la change dans le menu Touches.
--  Commande console : ark_menustaff (bind possible : bind f7 ark_menustaff).
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS

concommand.Add("ark_menustaff", function() MS.Basculer() end)

-- Inscription dans le menu Touches d'Arkaia (ark_keybindings) : c'est lui qui écoute alors la touche.
local function Inscrire()
    local KB = ARK_KEYBINDINGS
    if not KB or not istable(KB.Binds) then return false end
    for _, b in ipairs(KB.Binds) do if b.id == "menu_staff_rapide" then return true end end
    table.insert(KB.Binds, {
        id = "menu_staff_rapide", name = "Menu staff (rapide)", default = MS.Config.ToucheNom or "f11",
        func = function() MS.Basculer() end,
        visible = function() return MS.EstStaff(LocalPlayer()) end,
    })
    hook.Run("ARK_KeybindsChanged")
    return true
end
MS.ToucheParKeybinds = Inscrire()
hook.Add("InitPostEntity", "ArkMS_Touche", function() MS.ToucheParKeybinds = Inscrire() end)

local bas = false
hook.Add("Think", "ArkMS_Ouverture", function()
    if MS.ToucheParKeybinds then return end   -- ark_keybindings écoute la touche
    local k = MS.Config.Touche
    if not k then return end
    local d = input.IsKeyDown(k)
    if d and not bas then
        local f = vgui.GetKeyboardFocus()
        if not IsValid(f) and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() and not (MS.M and MS.M.saisie) then
            MS.Basculer()
        end
    end
    bas = d
end)

-- Échap ferme le menu (sans ouvrir le menu Échap du serveur) : même mécanisme qu'ARK_UI
hook.Add("OnPauseMenuShow", "ArkMS_Echap", function()
    if MS.M and MS.M.ouvert and not MS.M.saisie then
        MS.Afficher(false)
        return false
    end
end)
hook.Add("ARK_EscapeCapture", "ArkMS_Echap", function()
    if MS.M and MS.M.ouvert and not MS.M.saisie then
        MS.Afficher(false)
        return true
    end
end)

-- état du staff demandé à l'ouverture
hook.Add("ArkMS_Ouvert", "ArkMS_Etat", function() MS.Demander("etat") end)

