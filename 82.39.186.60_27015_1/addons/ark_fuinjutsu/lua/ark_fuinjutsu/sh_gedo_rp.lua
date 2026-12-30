-- oink.industries
-- lua source: addons/ark_fuinjutsu/lua/ark_fuinjutsu/sh_gedo_rp.lua
-- ark_fuinjutsu/sh_gedo_rp.lua (19/12/2026) : GEDŌ MAZŌ, LE SURGISSEMENT. Sort 100 % RP de l'organisation qui tient la statue.
-- Slayn (relayé 19/12) : « un pur spell RP avec beaucoup d'aura, avec beaucoup de pression de chakra […] elle apparaît derrière les
-- ennemis […] en surgissant du sol et en faisant énormément d'aura, énormément de pression ». Aucun dégât, aucun contrôle, aucun effet
-- de jeu : le serveur choisit la place et prévient les clients, tout le reste est dessiné chez chacun (cl_gedo_rp.lua, cl_gedo_rp_fx.lua).
-- Fiche, concept Blender et sons : Documents\Arkaia Project\Labo_GMod\gedo_rp_lab (AMBITION.md, concept\rendus, outils).
-- Repères : 40 u = 1 m. Statue à genoux (séquence « genoux », la planche manga) à l'échelle 2,6 : tête à 24 m, branches à 30 m.
ARK_FUINJUTSU = ARK_FUINJUTSU or {}
local F = ARK_FUINJUTSU
F.GEDO_RP = F.GEDO_RP or {}
local R = F.GEDO_RP

R.JID = "sub_fuinjutsu_gedo_surgissement"
R.ECHELLE = 2.6                    -- échelle du modèle ; repli 2,0 puis 1,5 quand la place manque (serveur)
R.REPLIS = { 2.6, 2.0, 1.5 }
R.HAUT = 470                       -- haut des branches à genoux, échelle 1 (G.HAUTEUR_GENOUX_TOT 457,3 + marge)
R.LARGE = 150                      -- demi-envergure des bras levés, échelle 1 (18 m à 2,6)
R.ENFOUIE = 560                    -- profondeur où rien ne dépasse du sol, échelle 1

-- Déroulé (secondes après les paumes au sol du lanceur) ; la tenue dure `duree` (panel, 30 à 75 s), puis la retombée.
R.T = {
    annonce  = 3.0,    -- 0 -> 3 : la fissure file sous le groupe, le sol gronde, l'air s'assombrit
    agrippe  = 4.4,    -- 3 -> 4,4 : le sol crève, les mains jaillissent et s'abattent sur le bord (la droite 0,3 s après)
    lache    = 7.8,    -- 4,4 -> 9 : le corps se hisse, mains agrippées ; elles lâchent de 7,8 à 9,2
    hisse    = 9.0,
    debout   = 10.0,   -- 9 -> 10 : dernière poussée, à genoux, bras levés
    bam      = 10.3,   -- les neuf yeux s'ouvrent d'un coup
    cri      = 10.6,   -- la bouche s'ouvre, le cri, l'onde
    cri_fin  = 13.5,   -- la bouche se ferme ; début de la tenue
    retombee = 6.0,    -- durée de la retombée (elle s'enfonce, les nuages la couvrent)
}
R.SOUFFLE = 4.5                    -- une respiration toutes les 4,5 s pendant la tenue

R.VUE = 8000                       -- 200 m : au-delà, rien (ni statue ni son)
R.PLEIN = 3600                     -- 90 m : en deçà, tout (nuages, aura, air qui tremble) ; au-delà, la statue seule
R.PRESSION = 1800                  -- 45 m : assombrissement, vignette ; pleine à 15 m
R.MAX = 3                          -- statues à la fois sur le serveur

R.SONS = {                -- mp3 (5 fois plus légers), sauf la boucle de pression qui garde ses chunks cue + smpl en wav
    annonce  = "ark_fuinjutsu/gedo_rp/annonce.mp3",
    percee   = "ark_fuinjutsu/gedo_rp/percee.mp3",
    agrippe  = "ark_fuinjutsu/gedo_rp/agrippe.mp3",
    hisse    = "ark_fuinjutsu/gedo_rp/hisse.mp3",
    yeux     = "ark_fuinjutsu/gedo_rp/yeux.mp3",
    cri      = "ark_fuinjutsu/gedo_rp/cri.mp3",
    souffle  = "ark_fuinjutsu/gedo_rp/souffle.mp3",
    pression = "ark_fuinjutsu/gedo_rp/pression.wav",     -- la seule boucle (chunks cue + smpl) : CSoundPatch arrêté à heure fixe
    retour   = "ark_fuinjutsu/gedo_rp/retour.mp3",
}
-- durées des sons (s) : chaque patch est arrêté à cette heure, même si le moteur voulait le prolonger (leçon Cornix 19/12)
R.DUREES = { annonce = 4.2, percee = 3.5, agrippe = 2.3, hisse = 6.6, yeux = 2.2, cri = 5.4, souffle = 3.7, retour = 7.5 }

--- heure (CurTime) où la retombée commence
function R.DebutRetombee(t0, duree)
    return t0 + R.T.cri_fin + math.max(tonumber(duree) or 30, 5)
end

