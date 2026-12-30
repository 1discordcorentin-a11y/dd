-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_livre/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- Un léger halo doré quand on le vise de près : on sait qu'il s'ouvre.
local VISE = Color(214, 176, 98)

function ENT:Draw()
    self:DrawModel()
end

hook.Add("PreDrawHalos", "ARK_Livre_Halo", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tr = lp:GetEyeTrace()
    local e = tr.Entity
    if IsValid(e) and e:GetClass() == "ent_ark_academy_livre" and tr.HitPos:DistToSqr(lp:EyePos()) < 140 * 140 then
        halo.Add({ e }, VISE, 2, 2, 1, true, false)
    end
end)

