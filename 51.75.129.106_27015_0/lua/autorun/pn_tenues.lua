-- oink.industries
-- lua source: lua/autorun/pn_tenues.lua
-- Tenues Police Nationale. Tenues d'origine : Bastien Carter (USSF), converties avec son accord.
if SERVER then AddCSLuaFile() end

-- un modèle par visage de Garry's Mod ; le 7 est le premier modèle de l'addon
local PEAU_NOIRE = { [1] = true, [3] = true }

for i = 1, 9 do
    local nom = "Police Nationale - Polo manches longues" .. ( i == 7 and "" or " (visage " .. i .. ")" )
    local modele = "models/pn_tenues/pn_polo_long" .. ( i == 7 and "" or "_0" .. i ) .. ".mdl"

    player_manager.AddValidModel( nom, modele )
    player_manager.AddValidHands( nom, "models/weapons/c_arms_citizen.mdl", PEAU_NOIRE[i] and 1 or 0, "00000000" )
    list.Set( "PlayerOptionsModel", nom, modele )
end

