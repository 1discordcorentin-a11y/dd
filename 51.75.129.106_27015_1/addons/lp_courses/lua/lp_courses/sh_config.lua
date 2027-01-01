-- oink.industries
-- lua source: addons/lp_courses/lua/lp_courses/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_courses : configuration (partagée avec les joueurs : rien de secret ici).
---------------------------------------------------------------------------]]
LPCourses.Config = {
    Mise = { Min = 500, Max = 10000, Defaut = 1000 },  -- € par pilote
    Places = { Min = 2, Max = 6, Defaut = 4 },
    Parts = { 0.70, 0.20 },              -- part du pot pour le 1er, le 2e ; le reste est détruit (anti-inflation)
    BanqueDes = 20000,                   -- gain versé en banque à partir de ce montant (lp_economie), sinon en liquide

    CoursesMax = 3,                      -- courses ouvertes ou en cours en même temps (une seule par parcours)
    Inscription = 600,                   -- s : course annulée (mises rendues) si elle n'est pas lancée à temps
    DistanceDepart = 900,                -- u : distance max du départ pour être « prêt » au lancement
    CompteARebours = 5,                  -- s
    FauxDepart = { Distance = 200, Penalite = 5 },     -- u bougés pendant le compte à rebours → + s
    Rayon = 320,                         -- u : rayon d'un point de passage
    HorsVehicule = 10,                   -- s hors du véhicule avant l'élimination
    DureeMax = 600,                      -- s : au-delà, les pilotes encore en course sont éliminés
    Teleport = 3500,                     -- u parcourus en une mesure (0,15 s) = téléportation → éliminé

    PointsMin = 3,                       -- départ + au moins un point + arrivée
    PointsMax = 40,

    Police = { Chance = 0.5, Delai = 8 }, -- appel 17 « Rodéo urbain » une course sur deux, 8 s après le départ

    Couleurs = { Point = { 255, 190, 40 }, Arrivee = { 90, 220, 120 }, Depart = { 80, 160, 255 } },
    Sons = { Bip = "buttons/blip1.wav", Go = "buttons/button17.wav", Point = "buttons/button14.wav",
             Arrivee = "buttons/bell1.wav", Elimine = "buttons/button10.wav" },
}

-- longueur d'un parcours (u), à partir d'une liste de Vector
function LPCourses.Longueur(points)
    local l = 0
    for i = 2, #points do l = l + points[i]:Distance(points[i - 1]) end
    return l
end
function LPCourses.Km(u) return (string.format("%.1f km", u * 0.01905 / 1000):gsub("%.", ",")) end
function LPCourses.Chrono(s)
    s = math.max(0, s or 0)
    return (string.format("%d:%04.1f", math.floor(s / 60), s % 60):gsub("%.", ","))
end

