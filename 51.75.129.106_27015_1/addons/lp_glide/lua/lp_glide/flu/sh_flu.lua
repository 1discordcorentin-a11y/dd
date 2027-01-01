-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/flu/sh_flu.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : flèche lumineuse de toit (FLU) — partagé
    Véhicules concernés : ENT.LPFlu = true (réglage « flu » du générateur),
    ex. Renault Trafic CRS (lp_gl_crs_trafic_crs).

    - Touche J (assis dans le véhicule) : mode suivant
        Éteinte → Gauche → Fermé (croix) → Droite → Éteinte
      Dès qu'un mode est choisi, le panneau se lève (comme sous Photon) et
      ses LED orange affichent la flèche ; « Éteinte » le rabat.
    - Touche B : éteint et rabat directement.
    - Les 2 LED bleues du panneau clignotent avec les gyrophares (panneau levé).

    Le serveur décide seul (touches lues côté serveur, anti-répétition) ;
    état partagé par une variable réseau NW2 : lpf_mode (0 à 3).
    Géométrie (os du panneau, angle levé, LED, motifs) : lue sur le composant
    Photon « Flu Police Nationale » du serveur quand il est présent, sinon
    valeurs de secours de cl_flu.lua (relevées dans le scan du 10/12).
---------------------------------------------------------------------------]]
LPFlu = LPFlu or {}
local F = LPFlu

F.TOUCHE_MODE    = KEY_J
F.TOUCHE_ETEINDRE = KEY_B
F.DELAI_TOUCHE   = 0.35
F.VIT            = 0.8    -- fraction / s (≈ 1,25 s pour lever ou rabattre)
F.DIST_DESSIN    = 2500   -- au-delà, pas de LED (économie)
-- 17/12 : LED plus visibles (avant : orange 11, bleues 22, sans halo ni décalage)
F.LED_TAILLE       = 20   -- LED orange (unités du monde)
F.LED_TAILLE_BLEUE = 28
F.LED_HALO         = 2.6  -- halo = taille × ce facteur
F.LED_DECALAGE     = 2.5  -- sprite sorti du panneau vers l'arrière (sinon à moitié caché dedans)
F.COMPOSANT      = "Flu Police Nationale"
F.MOTIF_MODELE   = "flu_police"   -- repère l'accessoire FLU parmi les LPProps

-- Modes : nom affiché, étape Photon (séquences « Traffic » du Trafic Paolo), motif orange
F.MODES = {
    [0] = { nom = "éteinte" },
    [1] = { nom = "gauche", etape = "L", motif = "left" },
    [2] = { nom = "fermé",  etape = "D", motif = "diverge" },
    [3] = { nom = "droite", etape = "R", motif = "right" },
}
F.NB_MODES = 4

-- Véhicule à FLU où le joueur est assis (ou nil)
function F.VehiculeDe(ply)
    if not IsValid(ply) or not ply.GlideGetVehicle then return nil end
    local ent = ply:GlideGetVehicle()
    if IsValid(ent) and ent.LPFlu then return ent end
    return nil
end

