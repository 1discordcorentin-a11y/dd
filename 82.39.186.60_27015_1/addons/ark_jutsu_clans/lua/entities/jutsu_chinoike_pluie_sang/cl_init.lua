-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_chinoike_pluie_sang/cl_init.lua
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

local overlayMat = Material("slayn/arkaia/arkaia_chinoike/effect_1.png")

-- ON N'ARRETE QUE CE QU'ON A POSE.
--
-- L'ancienne version nettoyait a coups de `ply:StopParticles()`, qui efface
-- TOUTES les particules du joueur : son aura, sa transformation, la trainee de
-- son arme, tout ce qui n'appartenait pas a la pluie disparaissait avec elle.
--
-- Elle en etait la parce qu'elle posait une particule de sang toutes les 0,6 s
-- sans jamais arreter la precedente : elle n'en connaissait qu'une, la derniere,
-- et le grand coup de balai etait sa seule facon de rattraper les autres.
--
-- StopEmission sans argument coupe l'emission mais laisse les particules deja
-- nees s'eteindre : le rendu reste celui d'avant, sans coupure seche.
local function StopBloodFX(data)
    if not data then return end
    if data.BloodFX and data.BloodFX:IsValid() then
        data.BloodFX:StopEmission()
    end
    data.BloodFX = nil
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-600,-600,-300), Vector(600,600,500))

    self.RainFX = CreateParticleSystem(
        self,
        "arkaia_chinoike_pluie",
        PATTACH_ABSORIGIN_FOLLOW
    )

    self.PlayerFX = {}
end

function ENT:Think()
    local radius = 600
    local pos    = self:GetPos()
    local ct     = CurTime()

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end

        local inside = ply:GetPos():DistToSqr(pos) <= radius * radius

        if inside then
            self.PlayerFX[ply] = self.PlayerFX[ply] or {}
            local data = self.PlayerFX[ply]

            if not data.NextBlood or ct >= data.NextBlood then
                -- Arreter la precedente AVANT d'en poser une nouvelle : sinon
                -- elles s'empilent, une toutes les 0,6 s, et il n'en reste qu'une
                -- de connue.
                StopBloodFX(data)
                data.BloodFX = CreateParticleSystem(
                    ply,
                    "arkaia_blood_2",
                    PATTACH_ABSORIGIN_FOLLOW
                )
                data.NextBlood = ct + 0.6
            end

            ply.ChinoikeRain_Overlay = ct + 0.2

        else
            local data = self.PlayerFX[ply]
            if data then
                StopBloodFX(data)
                self.PlayerFX[ply] = nil
            end
        end
    end

    -- 10Hz suffisent : overlay (fenetre 0.2s) et NextBlood (0.6s) tolerent largement
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

hook.Add("HUDPaint", "ChinoikeRain_Overlay", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local ply = LocalPlayer()
    if not ply.ChinoikeRain_Overlay then return end
    if CurTime() > ply.ChinoikeRain_Overlay then return end

    surface.SetDrawColor(255,255,255,170)
    surface.SetMaterial(overlayMat)
    surface.DrawTexturedRect(0,0,ScrW(),ScrH())
end)

function ENT:OnRemove()
    if IsValid(self.RainFX) then
        self.RainFX:StopEmission(true, false)
    end

    for _, data in pairs(self.PlayerFX) do
        StopBloodFX(data)
    end
    self.PlayerFX = {}
end

function ENT:Draw() end

