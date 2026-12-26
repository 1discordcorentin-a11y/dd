-- oink.industries
-- lua source: addons/lbdh_blessures/lua/lbdh_blessures/sh_classification.lua
-- ============================================================
-- LBDH Blessures - Classification des armes
-- Détection automatique via le HoldType, avec overrides config
-- ============================================================

LBDH_BLESSURES = LBDH_BLESSURES or {}

-- HoldTypes considérés comme arme SECONDAIRE (armes de poing)
local HOLD_SECONDAIRE = {
    ["pistol"]   = true,
    ["revolver"] = true,
    ["duel"]     = true,
}

-- HoldTypes considérés comme arme PRINCIPALE (armes d'épaule)
local HOLD_PRINCIPALE = {
    ["ar2"]      = true,
    ["smg"]      = true,
    ["shotgun"]  = true,
    ["crossbow"] = true,
    ["rpg"]      = true,
    ["ml"]       = true,
    ["physgun"]  = false, -- jamais restreint
}

-- Retourne : "principale", "secondaire" ou "libre"
function LBDH_BLESSURES.ClasserArme(wep)
    if not IsValid(wep) then return "libre" end

    local cfg = LBDH_BLESSURES.Config
    local class = wep:GetClass()

    -- 1) Overrides manuels
    if cfg.ArmesIgnorees[class]    then return "libre" end
    if cfg.ArmesPrincipales[class] then return "principale" end
    if cfg.ArmesSecondaires[class] then return "secondaire" end

    -- 2) Détection auto par HoldType
    local hold = ""
    if wep.GetHoldType then
        hold = wep:GetHoldType() or ""
    end
    if hold == "" then
        hold = wep.HoldType or ""
    end
    hold = string.lower(hold)

    if HOLD_SECONDAIRE[hold] then return "secondaire" end
    if HOLD_PRINCIPALE[hold] then return "principale" end

    -- Tout le reste (mêlée, grenades, mains, outils RP...) reste utilisable
    return "libre"
end

-- Retourne true si le joueur a le droit d'utiliser cette arme avec ses PV actuels
function LBDH_BLESSURES.ArmeAutorisee(ply, wep)
    if not IsValid(ply) or not IsValid(wep) then return true end

    local cfg  = LBDH_BLESSURES.Config
    local hp   = ply:Health()
    local type = LBDH_BLESSURES.ClasserArme(wep)

    if type == "principale" and hp < cfg.SeuilPrincipale then
        return false
    end
    if type == "secondaire" and hp < cfg.SeuilSecondaire then
        return false
    end

    return true
end

