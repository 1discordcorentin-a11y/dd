-- oink.industries
-- lua source: addons/lp_secours/lua/lp_secours/sh_darkrp.lua
--[[-------------------------------------------------------------------------
    lp_secours : objets DarkRP (partagé)
    - L'addon crée au F4, en anglais, Beaker / Drug pot / Blood bag / Drip pour ses métiers médecins
      (inexistants ici) : ces entrées sont neutralisées (personne ne peut les acheter, masquées).
      Poches de sang et pieds à perfusion s'achètent avec !secours (boutique des soignants).
    - Seringue de poison : vendue au F4 aux métiers de la catégorie « Illégal » (décision du 27/10).
---------------------------------------------------------------------------]]
local cfg = LPSecours.Config
local NEUTRES = { beaker_medicmod = true, drug_medicmod = true, bloodbag_medicmod = true, drip_medicmod = true }

local function estIllegal(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.Poison.CategorieMetiers
end

local function neutraliser()
    for _, e in ipairs(DarkRPEntities or {}) do
        if NEUTRES[e.ent] and not e.LPSecours then
            e.allowed = {}
            e.customCheck = function() return false end
            e.CustomCheckFailMsg = "Disponible avec !" .. cfg.Medic.Commande .. " (pompiers)."
        end
    end
end
hook.Add("Initialize", "LPSecours.F4", function() timer.Simple(2, neutraliser) end)
hook.Add("OnReloaded", "LPSecours.F4", function() timer.Simple(2, neutraliser) end)

hook.Add("loadCustomDarkRPItems", "LPSecours.Poison", function()
    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if job.category == cfg.Poison.CategorieMetiers then equipes[#equipes + 1] = i end
    end
    DarkRP.createShipment("Seringue de poison", {
        model = "models/medicmod/syringe/w_syringe.mdl", entity = "syringe_poison",
        price = cfg.Poison.Prix * 3, amount = 3, seperate = true, pricesep = cfg.Poison.Prix, noship = false,
        allowed = #equipes > 0 and equipes or nil, customCheck = estIllegal, CustomCheckFailMsg = "Réservé aux métiers illégaux.",
    })
end)

