-- oink.industries
-- lua source: addons/lp_boucliers/lua/lp_boucliers/sh_boucliers.lua
--[[-------------------------------------------------------------------------
    lp_boucliers : réglages appliqués à l'addon Ballistic Shields (partagé)
    Ses armes rechargent leur fichier de config au chargement : on applique donc nos valeurs
    une fois tout le Lua chargé (Initialize), puis à chaque rechargement de fichiers.
---------------------------------------------------------------------------]]
local B = LPBoucliers
local cfg = B.Config

function B.Appliquer()
    if not bshields or not bshields.config then return false end
    bshields.config.language = cfg.Langue
    bshields.config.rshielddmgmin = cfg.DegatsAntiEmeute
    bshields.config.rshielddmgmax = cfg.DegatsAntiEmeute
    bshields.config.rshieldbp = cfg.ArretBalles.bs_rshield == true
    -- textures téléchargées par l'addon : désactivées, l'apparence est gérée par cl_boucliers.lua
    bshields.config.hShieldTexture, bshields.config.rShieldTexture, bshields.config.dShieldTexture = "", "", ""
    if CLIENT then
        bshields.hShieldTexture, bshields.rShieldTexture, bshields.dShieldTexture = "", "", ""
    end
    for classe, nom in pairs(cfg.Noms) do
        local w = weapons.GetStored(classe)
        if w then w.PrintName = nom end
    end
    return true
end

hook.Add("Initialize", "LPBoucliers", function()
    if not B.Appliquer() then
        print("[lp_boucliers] addon « Ballistic Shields » introuvable : rien n'est appliqué.")
    end
end)
-- 1.1.1 : B.Appliquer renvoie true / false. Branchée telle quelle, cette valeur arrêtait tous les hooks InitPostEntity
-- (et OnReloaded) des addons appelés après le nôtre, ainsi que la fonction du mode de jeu. Un hook ne renvoie rien.
hook.Add("InitPostEntity", "LPBoucliers", function() B.Appliquer() end)
hook.Add("OnReloaded", "LPBoucliers", function() B.Appliquer() end)

