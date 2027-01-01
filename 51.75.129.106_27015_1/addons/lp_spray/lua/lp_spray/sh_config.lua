-- oink.industries
-- lua source: addons/lp_spray/lua/lp_spray/sh_config.lua
-- lp_spray : configuration (partagée : le client applique aussi la durée et le plafond)
LPSpray.Config = {
    Duree         = 300,    -- s : un point de peinture disparaît 5 min après avoir été posé (1.1.1, avant 10 min)
    Max           = 12000,  -- points de peinture vivants sur toute la carte (l'addon : 40 000) ; au-delà, les plus anciens partent
    MaxParJoueur  = 3000,   -- points vivants posés par un même joueur ; au-delà, sa bombe ne marque plus
    Aveuglement   = false,  -- false : la peinture au visage n'aveugle pas et ne blesse pas
    PauseLog      = 30,     -- s sans peindre avant qu'un nouveau tag soit journalisé (un log par tag, pas par point)
    Balayage      = 5,      -- s entre deux passages qui retirent les points expirés
    ChiffonEfface = true,   -- 1.1.0 : le chiffon de la bombe (clic droit maintenu) efface les tags (l'addon : coulures seulement)
    RayonChiffon  = 9,      -- 1.1.0 : u effacés à chaque frottement (l'addon : 5 pour les coulures, 9 pour son chiffon spécial)
    JeterVide     = false,  -- 1.1.0 : false = une bombe vide disparaît simplement de la main (l'addon la jette au sol)
    -- armes de l'addon qu'on ne peut pas faire apparaître par le menu Q (sauf superadmin)
    Bloquees = {
        weapon_zspray = true, weapon_zspray_picker = true, weapon_zspray_infinite = true, weapon_zspray_rag = true,
    },
}

