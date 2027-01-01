-- oink.industries
-- lua source: addons/lp_voix/lua/lp_voix/sh_config.lua
--[[-------------------------------------------------------------------------
    LP Voix : configuration (partagée)
    Distances en mètres (1 m ≈ 52,5 unités du jeu). La distance d'un mode est la limite au-delà de laquelle on
    n'entend plus du tout ; en dessous, la voix baisse déjà avec l'éloignement (voix 3D du jeu). Exemple :
    Chuchotement 5 m → on comprend bien jusqu'à 3 m environ, plus rien après 5 m.
---------------------------------------------------------------------------]]
local V = LPVoix

V.Config = {
    Actif = true,                 -- false = voix de proximité DarkRP d'origine (une seule distance)

    Modes = {
        { nom = "Chuchotement", metres = 5 },     -- 3 à 5 m
        { nom = "Normal",       metres = 12 },    -- 10 à 12 m
        { nom = "Crier",        metres = 20 },    -- 15 à 20 m
    },
    Defaut = 2,                   -- mode à l'arrivée sur le serveur (le joueur retrouve ensuite le sien)

    UnitesParMetre = 52.49,
    Voix3D = nil,                 -- nil = réglage DarkRP (GAMEMODE.Config.voice3D)

    ToucheDefaut = "M",           -- chaque joueur peut la changer : lp_voix_touche <touche>
    Delai = 0.25,                 -- s entre deux changements de mode (anti-spam réseau)
    Son = "buttons/lightswitch2.wav",
    VolumeSon = 0.25,

    Indicateur = {
        Actif = true,             -- le joueur peut le masquer : lp_voix_hud 0
        DureeLibelle = 2,         -- s d'affichage du nom du mode après un changement
    },
}

---------------------------------------------------------------- outils communs
local cfg = V.Config
local floor = math.floor

function V.ModeValide(m)
    m = tonumber(m)
    return m and cfg.Modes[floor(m)] and floor(m) or nil
end

function V.Distance(m)
    local mode = cfg.Modes[m] or cfg.Modes[cfg.Defaut]
    return mode.metres * cfg.UnitesParMetre
end

function V.Nom(m)
    local mode = cfg.Modes[m] or cfg.Modes[cfg.Defaut]
    return mode.nom
end

