-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/ld_contextmenu/cl_restrictions.lua
-- Retire aussi les anciens blocages si le fichier est rechargé en jeu.
hook.Remove("ContextMenuOpen", "LD.ContextMenu.StaffOnly")
hook.Remove("PlayerBindPress", "LD.ContextMenu.BlockBind")

-- Indique si le joueur local peut voir les raccourcis bodyGroupr.
-- Aucun paramètre. Retourne un booléen.
local function CanSeeBodyGroupr()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end

    local hub = LD_Hub
    if hub and hub.IsStaff then return hub.IsStaff(ply) end

    return ply:IsAdmin()
end

-- Actualise les deux raccourcis à chaque ouverture selon le grade du joueur.
hook.Add("ContextMenuOpened", "LD.ContextMenu.BodyGrouprStaffOnly", function()
    local widgets = IsValid(g_ContextMenu) and g_ContextMenu.DesktopWidgets
    if not IsValid(widgets) then return end

    local visible = CanSeeBodyGroupr()
    local layoutChanged = false
    for _, icon in ipairs(widgets:GetChildren()) do
        local isBodyGroupr = icon.WidgetClass == "BodyManEditor" or icon.WidgetClass == "BodyManAdmin"
        if isBodyGroupr and icon:IsVisible() ~= visible then
            icon:SetVisible(visible)
            layoutChanged = true
        end
    end
    if layoutChanged then widgets:Layout() end
end)

