-- oink.industries
-- lua source: addons/ld_server_rules/lua/autorun/sh_footsteps.lua
if SERVER then AddCSLuaFile() end

local model = "models/azimuth/titanfall_2/bt/titanbt7274_player.mdl"
local armorSound = "fol_armorpower_01.wav"
local hasArmorSound = SERVER and file.Exists("sound/" .. armorSound, "GAME")
local metalSound = "physics/metal/metal_box_footstep%d.wav"

-- Remplace le pas du modèle d'armure sur les deux realms, avec un seul son émis par le serveur.
-- ply (Player), retourne true pour couper le son par défaut, nil pour les autres modèles.
hook.Add("PlayerFootstep", "LDServerRules.PowerArmorFootsteps", function(ply)
    if ply:GetModel() ~= model then return end

    if SERVER then
        local soundPath = hasArmorSound and armorSound or string.format(metalSound, math.random(1, 4))
        ply:EmitSound(soundPath, 75, 100, math.Rand(0.2, 0.35))
    end

    return true
end)

