-- oink.industries
-- lua source: addons/floridarp_receleur/lua/floridarp_receleur/client.lua
local frame
local function money(n)
    if DarkRP and isfunction(DarkRP.formatMoney) then return DarkRP.formatMoney(n) end
    return tostring(n) .. " €"
end

net.Receive("frpr_receleur_offer", function()
    local serial = net.ReadUInt(32)
    local name = net.ReadString()
    local price = net.ReadUInt(32)
    if IsValid(frame) then frame:Remove() end

    frame = vgui.Create("DFrame")
    frame:SetSize(430, 250)
    frame:Center()
    frame:SetTitle("Florida RP - Receleur")
    frame:SetDraggable(true)
    frame:MakePopup()

    local heading = vgui.Create("DLabel", frame)
    heading:Dock(TOP)
    heading:DockMargin(14, 12, 14, 0)
    heading:SetTall(28)
    heading:SetFont("DermaLarge")
    heading:SetText("Rachat du véhicule")

    local details = vgui.Create("DLabel", frame)
    details:Dock(TOP)
    details:DockMargin(14, 8, 14, 0)
    details:SetTall(72)
    details:SetWrap(true)
    details:SetText("Véhicule : " .. name .. "\nMontant : " .. money(price) ..
        "\nLe véhicule sera retiré de la ville.")

    local cancel = vgui.Create("DButton", frame)
    cancel:Dock(BOTTOM)
    cancel:DockMargin(14, 4, 14, 8)
    cancel:SetTall(34)
    cancel:SetText("Annuler")
    cancel.DoClick = function() if IsValid(frame) then frame:Close() end end

    local confirm = vgui.Create("DButton", frame)
    confirm:Dock(BOTTOM)
    confirm:DockMargin(14, 4, 14, 4)
    confirm:SetTall(40)
    confirm:SetText("Vendre pour " .. money(price))
    confirm.DoClick = function()
        confirm:SetEnabled(false)
        net.Start("frpr_receleur_confirm")
        net.WriteUInt(serial, 32)
        net.SendToServer()
        if IsValid(frame) then frame:Close() end
    end
end)

