-- oink.industries
-- lua source: addons/ld_cityworker_tools/lua/ld_cityworker_tools/cl_spawnmenu.lua
local editorIcons = setmetatable({}, { __mode = "k" })

-- Rafraîchit la visibilité si le rang SAM est arrivé après la création du menu.
hook.Add("OnSpawnMenuOpen", "LDCityWorkerTools.EditorVisibility", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local visible = LDCityWorkerTools.CanConfigure(ply)
    for icon in pairs(editorIcons) do
        if IsValid(icon) then icon:SetVisible(visible) end
    end
end)

-- Ajoute l’icône du configurateur à l’onglet Armes avec son accès admin.
spawnmenu.AddContentType("ld_cityworker_editor", function(container, data)
    data.admin = true
    local icon = spawnmenu.CreateContentIcon("weapon", container, data)
    if not IsValid(icon) then return end

    icon:SetContentType("ld_cityworker_editor")
    icon:SetTooltip("Équiper le configurateur City Worker")
    local ply = LocalPlayer()
    icon:SetVisible(LDCityWorkerTools.CanConfigure(ply))
    editorIcons[icon] = true
    icon.DoClick = function()
        local config = LDCityWorkerTools
        if not config.CanConfigure(LocalPlayer()) then return end
        if util.NetworkStringToID(config.EquipEditorMessage) == 0 then
            chat.AddText("Le serveur n’a pas chargé l’accès au configurateur City Worker.")
            return
        end
        net.Start(config.EquipEditorMessage)
        net.SendToServer()
    end
    icon.DoMiddleClick = icon.DoClick
    icon.OpenMenuExtra = nil
    return icon
end)

