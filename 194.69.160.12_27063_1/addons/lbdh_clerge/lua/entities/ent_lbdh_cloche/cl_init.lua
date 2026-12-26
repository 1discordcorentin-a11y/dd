-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_cloche/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------------------------
    Balancement : calculé ici, image par image, autour de l'origine du modèle
    (le point d'accroche, en haut, pour les deux modèles utilisés). Les coups
    tombent aux extrémités du balancement : une volée à 1,2 s entre deux coups
    donne une demi-période de 1,2 s.
-----------------------------------------------------------------------------]]

-- Amplitude (degrés) par motif ; 0 = cloche tintée (seul le battant frappe).
local AMPLITUDE = { messe = 24, angelus = 20, glas = 2.5, tocsin = 3, elevation = 2 }

local function balancement(self)
    local L = LBDH_Clerge
    local debut = self:GetSonneDebut()
    if debut <= 0 or not L then return 0 end

    local motif = self:GetMotif()
    local t = CurTime() - debut
    local duree = L.DureeMotif(motif)
    if t < 0 or t > duree then return 0 end

    local amp = AMPLITUDE[motif] or 0
    local periode = 2.4

    if motif == "angelus" then
        -- Tinté pendant les 3 × 3 coups, la volée ne commence qu'au neuvième.
        local coups = L.CoupsCloche("angelus")
        local debutVolee = coups[10] and coups[10].t or 0
        if t < debutVolee then
            amp = 2
        else
            t = t - debutVolee
            periode = 3.0
        end
    elseif motif == "tocsin" then
        periode = 1.1
    end

    -- Monte en 2 s, s'amortit sur les 4 dernières secondes.
    local env = math.min(1, t / 2) * math.Clamp((duree - (CurTime() - debut)) / 4, 0, 1)
    return math.sin(t * math.pi * 2 / periode) * amp * env
end

function ENT:Draw()
    local a = balancement(self)

    if a ~= 0 then
        local ang = self:GetAngles()
        ang:RotateAroundAxis(ang:Right(), a)
        self:SetRenderAngles(ang)
    else
        self:SetRenderAngles(nil)
    end

    self:DrawModel()
end

