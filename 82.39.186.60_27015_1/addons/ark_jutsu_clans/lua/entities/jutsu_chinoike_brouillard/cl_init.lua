-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_chinoike_brouillard/cl_init.lua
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
local fog_overlay = Material("slayn/arkaia/arkaia_chinoike/blood_blur_2.png")

net.Receive("Chinoike_Invis", function()
    local state = net.ReadBool()
    local ply = LocalPlayer()

    if state == true then
        ply.ChinoikeInvisible = true
        ply:SetNoDraw(true)
    else
        ply.ChinoikeInvisible = false
        ply:SetNoDraw(false)
    end
end)

local blurMat = Material("pp/blurscreen")

local function DrawAnimatedBlur(baseAmount)
    local pulse = 0.6 + math.sin(CurTime() * 4) * 0.9
    local blur = baseAmount * pulse

    surface.SetMaterial(blurMat)
    surface.SetDrawColor(255, 255, 255)

    for i = 1, 4 do
        blurMat:SetFloat("$blur", (i / 1.5) * blur)
        blurMat:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
    end
end

-- Fenetre du voile rouge posee par le client (voir ENT:Think). Meme valeur que
-- l'ancien message serveur : rafraichie a 10 Hz, la couverture est continue.
local OVERLAY_DURATION = 0.5

-- Receveur conserve : la mare de sang envoie encore ce message. Le brouillard,
-- lui, ecrit MareOverlayEnd sans passer par le reseau.
net.Receive("Chinoike_Marre_Overlay", function()
    LocalPlayer().MareOverlayEnd = net.ReadFloat()
end)

hook.Add("HUDPaint", "ChinoikeMareOverlay", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local ply = LocalPlayer()
    if not ply.MareOverlayEnd then return end
    if CurTime() > ply.MareOverlayEnd then return end

    DrawAnimatedBlur(3)

    surface.SetDrawColor(255, 255, 255, 180)
    surface.SetMaterial(overlay)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())

    surface.SetDrawColor(255, 50, 50, 160)
    surface.SetMaterial(fog_overlay)
    surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
end)

hook.Add("PrePlayerDraw", "ChinoikeFogHideSelf", function(ply)
    if ply == LocalPlayer() and ply.ChinoikeInvisible then
        return true
    end
end)

function ENT:Initialize()
    if not IsValid(self) then return end

    local fx_main_temp = CreateParticleSystem(self, "arkaia_0_blood_fog", PATTACH_ABSORIGIN_FOLLOW)
    if fx_main_temp then
        self.FX_Main = fx_main_temp
        self.FX_Main:StartEmission()
    else
        self.FX_Main = nil
    end

    local fx_vortex_temp = CreateParticleSystem(self, "arkaia_chinoike_brouillard", PATTACH_ABSORIGIN_FOLLOW)
    if fx_vortex_temp then
        self.FX_Vortex = fx_vortex_temp
        self.FX_Vortex:StartEmission()
    else
        self.FX_Vortex = nil
    end
end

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

    -- Voile rouge : le client decide seul s'il est dans le brouillard, au lieu
    -- de recevoir un message serveur 4 fois par seconde. Les trois conditions du
    -- serveur sont reproduites : vivant, pas le lanceur (GetOwner est reseau),
    -- pas sous immunite absolue (ARK_IsPerceptionImmune est partage et lit une
    -- NWFloat native, donc lisible ici).
    local lp = LocalPlayer()
    if IsValid(lp) and lp:Alive() and self:GetOwner() ~= lp
       and not (ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(lp)) then
        local r = self.Radius or 600
        if lp:GetPos():DistToSqr(self:GetPos()) <= r * r then
            local untilT = CurTime() + OVERLAY_DURATION
            -- On ne fait qu'allonger la fenetre : la mare de sang ecrit encore ce
            -- champ par message (1,2 s), la raccourcir ouvrirait un trou a la sortie.
            if not lp.MareOverlayEnd or lp.MareOverlayEnd < untilT then
                lp.MareOverlayEnd = untilT
            end
        end
    end

    -- 10 Hz suffisent : la fenetre du voile (0,5 s) et la reprise des particules
    -- tolerent largement. Sans ce SetNextClientThink, le Think tournait a chaque
    -- frame.
    self:SetNextClientThink(CurTime() + 0.1)
    return true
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

