-- oink.industries
-- lua source: addons/lp_tirs/lua/autorun/lp_tirs_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_tirs — écho réaliste des tirs (05/11/2026)
    Reprise optimisée et sécurisée de « Dynamic Weapon Reverb » V3 (code : modusmogulus ; sons : Strayed, modus,
    Kotoshmet ; Workshop 2856382594, retiré). Remplace l'addon dynamic_weapon_reverb : NE PAS installer les deux.
    Sons : pack Workshop séparé « lp_tirs_contenu » (sound/lp_tirs/NNN.mp3, 111 fichiers, ≈ 7 Mo au lieu de 134 Mo).
    Dépendances : aucune. Armes : toute arme qui tire des balles (TFA, ArcCW, armes du jeu…).
---------------------------------------------------------------------------]]
LPTirs = LPTirs or {}
LPTirs.Version = "1.0.0"

local base = "lp_tirs/"
for _, f in ipairs({ "sh_config.lua", "sh_sons.lua", "sh_tirs.lua", "cl_tirs.lua" }) do
    if SERVER then AddCSLuaFile(base .. f) end
end
include(base .. "sh_config.lua")
include(base .. "sh_sons.lua")
include(base .. "sh_tirs.lua")
if SERVER then
    include(base .. "sv_tirs.lua")
    hook.Add("Initialize", "LPTirs.Doublon", function()
        timer.Simple(1, function()
            if dwr_supportedAmmoTypes then
                MsgC(Color(230, 120, 80), "[lp_tirs] Dynamic Weapon Reverb est aussi installé : échos en double et failles (sv_dwr_blacklist_*). Retire le dossier dynamic_weapon_reverb.\n")
            end
        end)
    end)
else
    include(base .. "cl_tirs.lua")
end

