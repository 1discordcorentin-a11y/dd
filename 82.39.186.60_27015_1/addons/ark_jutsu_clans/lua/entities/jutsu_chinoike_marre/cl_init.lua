-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_chinoike_marre/cl_init.lua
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

include("shared.lua")

local overlay = Material("slayn/arkaia/arkaia_chinoike/effect_9.png")

function ENT:Initialize()
    if not IsValid(self) then return end

    local fx_main_temp = CreateParticleSystem(self, "arkaia_e_chinoike", PATTACH_ABSORIGIN_FOLLOW)
    if fx_main_temp then
        self.FX_Main = fx_main_temp
        self.FX_Main:StartEmission()
    else
        self.FX_Main = nil
    end

    local fx_vortex_temp = CreateParticleSystem(self, "arkaia_chinoike_maree", PATTACH_ABSORIGIN_FOLLOW)
    if fx_vortex_temp then
        self.FX_Vortex = fx_vortex_temp
        self.FX_Vortex:StartEmission()
    else
        self.FX_Vortex = nil
    end
end

net.Receive("Chinoike_Marre_Overlay", function()
    LocalPlayer().MareOverlayEnd = net.ReadFloat()
end)

hook.Add("HUDPaint", "ChinoikeMareOverlay", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local ply = LocalPlayer()
    if not ply.MareOverlayEnd then return end
    if CurTime() > ply.MareOverlayEnd then return end

    surface.SetDrawColor(255, 255, 255, 180)
    surface.SetMaterial(overlay)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
end)

function ENT:Think()
    if not self.FX_Main then
        local fx = CreateParticleSystem(self, "arkaia_e_chinoike", PATTACH_ABSORIGIN_FOLLOW)
        if fx then
            self.FX_Main = fx
            fx:StartEmission()
        end
    end

    if not self.FX_Vortex then
        local fx = CreateParticleSystem(self, "arkaia_chinoike_maree", PATTACH_ABSORIGIN_FOLLOW)
        if fx then
            self.FX_Vortex = fx
            fx:StartEmission()
        end
    end
end

function ENT:OnRemove()

    if self.FX_Main and self.FX_Main:IsValid() and self.FX_Main.StopEmission then
        self.FX_Main:StopEmission(false, true)
    end
    self.FX_Main = nil

    if self.FX_Vortex and self.FX_Vortex:IsValid() and self.FX_Vortex.StopEmission then
        self.FX_Vortex:StopEmission(false, true)
    end
    self.FX_Vortex = nil
end

function ENT:Draw()

end

