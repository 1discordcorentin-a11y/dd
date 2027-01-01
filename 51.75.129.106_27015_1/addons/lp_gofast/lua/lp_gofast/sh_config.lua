-- oink.industries
-- lua source: addons/lp_gofast/lua/lp_gofast/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_gofast : configuration (partagée client + serveur) — v3 « la drogue dans le véhicule »
    Distances en unités (1 u ≈ 1,9 cm ; 1 000 u ≈ 19 m). Durées en secondes. Montants en €.
    Décisions du 23/10 (v3) : la cargaison = des BLOCS (modèle zgo2_weedblock) chargés un par un dans UN véhicule ;
    il faut garder le véhicule 3 min 30 en mouvement (8 min jusqu'au 10/11) ; immobile 30 s ou véhicule perdu = échec ; gain proportionnel
    aux blocs gardés ; la police reçoit la position toutes les 30 s.
    Mise / gain : valeurs « gros enjeu » du 22/10, à recaler avec l'économie.
---------------------------------------------------------------------------]]
LPGoFast.Config = {
    ------------------------------------------------------------ qui
    -- catégories DarkRP qui ne peuvent ni lancer ni faire partie d'une équipe (+ agents et staff en service)
    CategoriesInterdites = { ["Police nationale"] = true, ["RAID"] = true, ["Sapeurs-pompiers"] = true },
    EquipeMax       = 4,       -- chef compris
    InvitationRayon = 400,     -- équipiers proposés : joueurs à moins de ça du Contact
    InvitationDelai = 60,      -- pour accepter une invitation

    ------------------------------------------------------------ quand
    PoliceMin       = 3,       -- agents en service nécessaires pour lancer
    DelaiServeur    = 45 * 60, -- entre deux go-fast (tout le serveur), compté depuis la fin
    DelaiChef       = 90 * 60, -- entre deux go-fast lancés par le même joueur

    ------------------------------------------------------------ argent
    Mise            = 10000,   -- payée par le chef au lancement (perdue en cas d'échec)
    Gain            = 15000,   -- ancien gain unique (3.0.1) : ne sert plus que si Gains est absent
    -- 3.0.3 (15/11) : gain TOTAL de la cargaison complète selon le nombre d'équipiers présents à l'arrivée
    -- (× blocs gardés / Blocs), partagé entre eux. Seul 35 000, duo 60 000 (30 000 chacun), puis 30 000 par joueur.
    Gains           = { 35000, 60000, 90000, 120000 },
    PrimeSaisie     = 2500,    -- 3.0.1 : 5 000 → 2 500 ;   -- police : saisie de TOUTE la cargaison (× blocs saisis / Blocs), partagée entre les agents proches

    ------------------------------------------------------------ déroulé
    DelaiRecuperation = 10 * 60, -- pour aller chercher et charger la cargaison au point de récupération
    Chrono          = 5 * 60,    -- 3.1.0 (17/12) : 5 min (3 min 30 depuis le 10/11, 8 min avant) ; à garder la cargaison dans le véhicule
    ------------------------------------------------------------ 3.1.0 (17/12) : livraison à l'acheteur après le chrono
    -- Après les 5 min, un acheteur (PNJ) attend sur un point « livraison » (lp_gofast_poser livraison) :
    -- on y amène la voiture, on sort les blocs du coffre un par un (E sur la voiture) et on les lui remet (E sur lui).
    -- Gain ∝ blocs remis. Sans point « livraison » posé : paiement direct à la fin du chrono (comme avant).
    DelaiLivraison  = 5 * 60,    -- pour livrer après la fin du chrono ; à la fin, on est payé pour ce qui a été remis
    LivraisonRayon  = 600,       -- la voiture doit être à moins de ça de l'acheteur pour sortir les blocs du coffre
    AcheteurDistance = 110,      -- E sur l'acheteur
    AcheteurModele  = "models/player/group03/male_04.mdl",
    Blocs           = 6,         -- blocs sur la palette (décision du 23/10 : chargés un par un)
    Depart          = 800,       -- le chrono démarre quand le véhicule chargé s'éloigne de ça du point de récupération
                                 -- (ou quand la palette est vide) ; les blocs non chargés sont alors perdus
    ChargerDistance = 90,        -- joueur → bord du véhicule pour y charger un bloc (E sur le véhicule)
    SaisieVitesse   = 60,        -- police : le véhicule doit rouler moins vite que ça (u/s) pour être fouillé
    SaisieRayon     = 900,       -- agents qui partagent la prime ; véhicule immobile 30 s avec un agent à moins de ça = saisie
    ImmobileMax     = 30,        -- secondes sans bouger = go-fast raté (décision du 23/10)
    ImmobileAlerte  = 10,        -- l'équipe est prévenue (compte à rebours) à partir de là
    Mouvement       = 300,       -- il faut s'éloigner d'au moins ça de sa dernière position pour « bouger »
                                 -- (tourner en rond sur place ne compte pas)
    RamassageRayon  = 120,       -- E sur un bloc au sol / la palette
    LacherDelai     = 1.5,       -- anti-spam de la touche « poser le bloc »

    ------------------------------------------------------------ police
    Renseignement = { Chance = 0.6, DelaiMin = 20, DelaiMax = 40, Flou = 800 },
    Traceur  = { Intervalle = 30, Flou = 500 },              -- position floue envoyée aux agents (décision du 23/10)
    Camera   = { Rayon = 450, Delai = 60, Marqueur = 30 },   -- délai : même caméra, même cible
    Reperage = { Distance = 1500, Duree = 3, Suivi = 60 },   -- secondes vu → suivi en direct pendant « Suivi » après la perte

    ------------------------------------------------------------ modèles (addon de drogue zgo2 du serveur ; secours HL2 s'il manque)
    ModeleBloc      = "models/zerochain/props_growop2/zgo2_weedblock.mdl",   -- décision du 23/10
    ModeleBlocSecours = "models/props_junk/cardboard_box004a.mdl",
    ModelePalette   = "models/zerochain/props_growop2/zgo2_palette.mdl",
    ModelePaletteSecours = "models/props_junk/wood_pallet001a.mdl",

    ------------------------------------------------------------ Contact (PNJ)
    ContactModele     = "models/player/group03/male_07.mdl",
    ContactDeplacement = 60 * 60, -- change de cachette
    ContactDistance   = 110,

    ------------------------------------------------------------ téléphone
    -- numéro « jetable » du Contact (préfixe 09 : jamais attribué à un joueur)
    NumeroPrefixe = "09",
}

-- 3.0.2 : durée lisible (« 3 min 30 », « 8 min ») pour les textes du Contact, des SMS et du menu
function LPGoFast.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    local m, r = math.floor(s / 60), s % 60
    if r == 0 then return m .. " min" end
    if m == 0 then return r .. " s" end
    return string.format("%d min %02d", m, r)
end

