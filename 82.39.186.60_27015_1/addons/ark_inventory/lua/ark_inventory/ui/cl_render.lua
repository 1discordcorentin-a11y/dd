-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_render.lua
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

ArkRender = ArkRender or {}

function ArkRender.DrawInventoryModel(panel)

    local viewMode = ArkInventory and ArkInventory.ViewMode
        and IsValid(ArkInventory.ViewBodyEnt) and IsValid(ArkInventory.ViewHeadEnt)

    local bodyEnt = viewMode and ArkInventory.ViewBodyEnt or ArkRender.BodyEnt
    local headEnt = viewMode and ArkInventory.ViewHeadEnt or ArkRender.HeadEnt

    if not IsValid(bodyEnt) or not IsValid(headEnt) then

        return
    end

    local oldPos = bodyEnt:GetPos()
    local oldAng = bodyEnt:GetAngles()

    local x, y = panel:LocalToScreen(0, 0)
    local w, h = panel:GetWide(), panel:GetTall()

    local camPos = Vector(60, 0, 43)
    local camAng = Angle(0, 180, 0)

    cam.Start3D(camPos, camAng, 35, x, y, w, h, 5, 4096)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)

        render.SetAmbientLight(0.3, 0.3, 0.3)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
        render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

        bodyEnt:SetAngles(Angle(0, CurTime() * 20 % 360, 0))
        bodyEnt:SetPos(Vector(0, 0, -55))

        bodyEnt:DrawModel()
        headEnt:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(headEnt) end

        render.SuppressEngineLighting(false)
    cam.End3D()

    bodyEnt:SetPos(oldPos)
    bodyEnt:SetAngles(oldAng)
end

