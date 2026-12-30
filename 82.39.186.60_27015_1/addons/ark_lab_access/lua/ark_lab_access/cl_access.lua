-- oink.industries
-- lua source: addons/ark_lab_access/lua/ark_lab_access/cl_access.lua
local panel
net.Receive("ArkLab_Edit", function()
    local control, level = net.ReadEntity(), net.ReadUInt(2)
    local hospitalKey = net.ReadString()
    local hospital = ARK_LAB_ACCESS.HospitalNames[hospitalKey] or "plusieurs hôpitaux"
    local count, mixed = net.ReadUInt(8), net.ReadBool()
    if not IsValid(control) then return end
    if IsValid(panel) then panel:Remove() end
    panel = vgui.Create("DFrame")
    panel:SetSize(440, 315)
    panel:Center()
    panel:SetTitle("Réglage de l'accès — " .. hospital)
    panel:MakePopup()
    local help = panel:Add("DLabel")
    help:Dock(TOP)
    help:SetTall(105)
    help:SetWrap(true)
    local cards = hospitalKey == "multiple" and "Chaque accès exige la carte de son hôpital." or ("Cartes de " .. hospital .. " uniquement, niveau demandé ou supérieur.")
    help:SetText(count .. " vantail(s) commandé(s). Ce réglage s'applique à tout l'accès et à ses boutons des deux côtés.\n" .. cards .. "\nHôpitaux : accès libre = bouton sans carte, E sur la porte désactivé. Réglage conservé après redémarrage.")
    for i = 0, 3 do
        local choice = i
        local button = panel:Add("DButton")
        button:Dock(TOP)
        button:DockMargin(0, 4, 0, 0)
        button:SetTall(30)
        local label = i == 0 and "Bouton libre — aucune carte" or ("Carte de niveau " .. i)
        button:SetText(label .. (not mixed and level == i and " — actuel" or ""))
        button.DoClick = function()
            net.Start("ArkLab_Save")
            net.WriteEntity(control)
            net.WriteUInt(choice, 2)
            net.SendToServer()
            panel:Close()
        end
    end
end)

