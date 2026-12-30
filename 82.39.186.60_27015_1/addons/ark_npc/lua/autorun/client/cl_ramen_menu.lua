-- oink.industries
-- lua source: addons/ark_npc/lua/autorun/client/cl_ramen_menu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

net.Receive("OpenRamenMenu", function()
    if IsValid(RamenShopMenu) and RamenShopMenu:IsVisible() then
        RamenShopMenu:Close()
        return
    end

    local RamenShopMenu = vgui.Create("DFrame")
    RamenShopMenu:SetSize(300, 150)
    RamenShopMenu:SetTitle("Ichiraku Ramen")
    RamenShopMenu:Center()
    RamenShopMenu:MakePopup()

    local label = vgui.Create("DLabel", RamenShopMenu)
    label:SetPos(15, 35)
    label:SetText("Un bol de ramen gratuit pour vous.")
    label:SizeToContents()

    local buyButton = vgui.Create("DButton", RamenShopMenu)
    buyButton:SetText("Prendre un Ramen")
    buyButton:SetPos(75, 80)
    buyButton:SetSize(150, 40)
    buyButton.DoClick = function()
        net.Start("BuyRamen")
        net.SendToServer()
        RamenShopMenu:Close()
    end
end)

