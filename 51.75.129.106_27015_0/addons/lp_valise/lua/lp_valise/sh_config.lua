-- oink.industries
-- lua source: addons/lp_valise/lua/lp_valise/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_valise : configuration (partagée avec les joueurs : rien de secret ici).
---------------------------------------------------------------------------]]
LPValise.Config = {
    Modele = "models/lp_valise/valise.mdl",          -- pack Workshop « Liberty Paris - Valise » (Suitcase, Moon_Studio, CC BY 4.0)
    ModeleSecours = "models/props_c17/suitcase001a.mdl",  -- jeu de base (HL2), si le pack n'est pas installé

    -- métiers qui peuvent ouvrir et désamorcer (noms exacts des métiers DarkRP, jobs.lua)
    Demineurs = { ["Opérateur du RAID"] = true, ["Chef du RAID WL"] = true },

    Minutes = { Defaut = 10, Min = 2, Max = 30 },   -- compte à rebours choisi par le staff
    Penalite = 45,                                  -- s retirées par mauvais fil
    ErreursMax = 3,                                 -- à la 3e erreur, la valise explose
    Fils = 6,                                       -- nombre de fils (6 couleurs au plus), dont le fil piège
    FilPiege = true,                                -- un fil à 0,0 V : le couper = explosion immédiate
    TempsVis = 1.5,                                 -- s à maintenir le clic sur une vis (le curseur ne doit pas sortir)
    TempsMesure = 1.0,                              -- s de clic droit maintenu pour lire la tension d'un fil
    Distance = 130,                                 -- u : distance max du démineur pendant le mini-jeu

    -- 1.2.0 (08/12) : grosse explosion, sans tuer tout le quartier. Deux souffles util.BlastDamage (dégâts qui baissent
    -- avec la distance, murs et obstacles protègent) : ≤ 4-5 m mortel, 5-10 m très blessant, 10-14 m légèrement, au-delà rien.
    -- Avant : un seul souffle de 380 u (≈ 7 m), 260 dégâts.
    -- 1.4.0 : rayon encore agrandi (≈ 21 m) : ≤ 6 m mortel, 6-12 m très blessant, 12-21 m blessant.
    Explosion = {
        Rayon = 1100, Degats = 300,                 -- souffle principal (≈ 21 m ; 1.2.0 : 750)
        Coeur = { Rayon = 350, Degats = 220 },      -- en plus, au plus près (≈ 6,5 m)
        Secondaires = 12,                           -- explosions visuelles en couronne juste après (sans dégâts)
        Secousse = { Force = 35, Duree = 4, Rayon = 5000 },
        Assourdir = 1400,                           -- u : sifflement dans les oreilles (DSP « explosion ») en dessous
        Feux = { Nombre = 6, Duree = 25, Taille = 90 },   -- 1.4.0 : débris en feu autour (env_fire, faibles dégâts)
        Spectacle = 6000,                           -- u : joueurs qui reçoivent le grand effet client (flash, champignon)
    },
    -- 1.3.0 (08/12) : épreuves tirées au hasard entre le couvercle et les fils (chaque valise est différente)
    Modules = {
        Nombre = 2,                                 -- épreuves avant les fils (parmi celles activées ci-dessous)
        -- répéter la séquence lumineuse. 1.4.0 : 6 voyants (avant 4), 4 manches de 4, 5, 6 puis 7 voyants (avant 3 à 5),
        -- démonstration plus rapide (Lecture s par voyant, avant 0,62)
        Simon = { Actif = true, Manches = 4, Depart = 4, Voyants = 6, Lecture = 0.45 },
        Interrupteurs = { Actif = true, Nombre = 5, CoupsMax = 14 },  -- allumer tous les voyants ; au-delà de CoupsMax
                                                    -- manipulations : erreur et nouvelle combinaison
        Frequence = { Actif = true, Tolerance = 3 }, -- caler son signal sur celui du détonateur (échelle 0-100)
    },
    Disparition = 5,                                -- s avant que la valise disparaisse une fois désamorcée / vide
    Appel17 = { Delai = 20 },                       -- s avant l'appel « Colis suspect » d'un témoin (lp_telephone)

    -- couleurs des fils (nom, couleur)
    Couleurs = {
        { "rouge", { 214, 48, 48 } }, { "bleu", { 50, 110, 220 } }, { "jaune", { 236, 196, 40 } },
        { "vert", { 46, 160, 80 } }, { "noir", { 30, 30, 34 } }, { "blanc", { 235, 235, 235 } },
    },

    Sons = {
        Bip = "buttons/blip1.wav", Vis = "buttons/lever4.wav", Couper = "buttons/lever7.wav",
        Erreur = "buttons/button10.wav", Reussite = "buttons/bell1.wav",
        Explosion = "ambient/explosions/explode_4.wav",
        ExplosionLoin = "ambient/explosions/explode_1.wav",   -- 1.2.0 : grondement entendu de loin
    },
}

-- le joueur peut-il désamorcer ? (même règle des deux côtés ; le serveur seul décide)
function LPValise.EstDemineur(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    return LPValise.Config.Demineurs[team.GetName(ply:Team())] == true
end

