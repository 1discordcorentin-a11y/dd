-- oink.industries
-- lua source: addons/lbdh_propinfo/lua/lbdh_propinfo/sh_config.lua
--[[---------------------------------------------------------------------------
    LBDH Prop Info -- configuration partagée + helpers (IsProp, IsAdminMode).
-----------------------------------------------------------------------------]]

LBDH_PropInfo = LBDH_PropInfo or {}

LBDH_PropInfo.Config = {
    -- Classes pour lesquelles on AFFICHE le panneau quand on les vise.
    -- (Les entités gmod_* -- sièges, portes, outils wire... -- sont acceptées en
    -- plus via le préfixe, cf. IsProp.)
    PropClasses = {
        ["prop_physics"] = true,
        ["prop_physics_multiplayer"] = true,
        ["prop_physics_override"] = true,
        ["prop_dynamic"] = true,
        ["prop_ragdoll"] = true,
    },

    -- Classes COMPTÉES dans "Constructions". Volontairement identique à la
    -- définition du HUD mode admin (hud.lua, ipr_IsBuildEntity) et de la
    -- commande !constructions, pour que les trois affichent le même nombre.
    BuildClasses = {
        ["prop_physics"] = true,
        ["prop_physics_multiplayer"] = true,
        ["prop_dynamic"] = true,
    },

    -- Intervalle mini (s) de rafraîchissement des données serveur quand on
    -- fixe le même prop : garde le compteur vivant sans spammer le réseau.
    RefreshInterval = 1.0,

    -- Délai mini (s) entre deux requêtes réseau (anti-spam quand on balaie
    -- plusieurs props à la suite).
    QueryCooldown = 0.25,
}

-- Vrai si l'entité est un "prop" consultable (panneau affiché en la visant).
function LBDH_PropInfo.IsProp(ent)
    if not IsValid(ent) then return false end

    local class = ent:GetClass()
    if LBDH_PropInfo.Config.PropClasses[class] then return true end

    return string.StartWith(class, "gmod_")
end

-- Vrai si la classe compte comme "construction" (même règle que le HUD admin).
function LBDH_PropInfo.IsBuildClass(class)
    if LBDH_PropInfo.Config.BuildClasses[class] then return true end
    return string.StartWith(class, "gmod_")
end

--[[
    Le joueur est-il en MODE ADMIN ?

    Sur LBDH, `!admin` vient de l'Improved Admin System (addon
    `improved_admin_system`, cf. sh_command.lua : ipr_Commands["Mode_Cmd"]),
    PAS de SAM. IPR expose l'état via la méthode partagée `ply:AdminStatus()`
    (nwvar "State", posée serveur dans net_func.lua et répliquée aux clients).

    Le cloak SAM reste accepté en filet de sécurité pour le staff qui utilise
    `!cloak` sans passer par le mode admin IPR.
]]
function LBDH_PropInfo.IsAdminMode(ply)
    if not IsValid(ply) then return false end

    if ply.AdminStatus and ply:AdminStatus() == true then return true end
    if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") == true then return true end

    return false
end

