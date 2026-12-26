-- oink.industries
-- lua source: addons/lbdh_reco/lua/lbdh_reco/sh_config.lua
LBDH_Reco = LBDH_Reco or {}

LBDH_Reco.Config = {
    --[[ Qui peut marquer ]]------------------------------------------------

    -- Spécialités autorisées (champ `specialityGroup` du job DarkRP).
    -- La reconnaissance est désormais un duo par camp : l'observateur ET le
    -- tireur peuvent marquer les cibles.
    AllowedSpecialityGroups = {
        ["us_recon"]  = true,
        ["all_recon"] = true,
    },

    -- Jobs supplémentaires autorisés, par `command` du job DarkRP.
    -- Exemple : ["us_officer"] = true
    AllowedJobCommands = {},

    -- Les utilisateurs de ces groupes SAM peuvent toujours marquer (tests).
    -- Attention : le rank Animateur hérite de superadmin sur ce serveur, on
    -- liste donc les groupes explicitement plutôt que d'utiliser IsAdmin().
    AllowedUserGroups = {},

    --[[ Marquage ]]--------------------------------------------------------

    Cooldown  = 2,      -- secondes entre deux marquages d'un même joueur
    MaxRange  = 25000,  -- portée max de la visée (unités source, ~600 m)
    SnapRadius = 110,   -- rayon d'accrochage autour du point visé
    MaxMarks  = 60,     -- marquages simultanés par camp (les plus vieux sautent)
    RefreshRadius = 200, -- un nouveau marquage à moins de X d'un ancien du même
                         -- type le rafraîchit au lieu d'en créer un second

    -- Durée d'affichage par type de cible, en secondes.
    Durations = {
        infantry = 60,
        vehicle  = 120,
    },

    -- Retirer le marquage dès que la cible meurt / est détruite.
    ClearOnDeath = true,

    --[[ Affichage ]]-------------------------------------------------------

    WorldMarkers = true,   -- repères 3D en jeu (façon Call of Duty)
    WorldMarkerMaxDist = 40000, -- au-delà, le repère 3D n'est plus dessiné
    MinimapMarkers = true, -- repères sur la carte "M" (mg_capture_the_flag)

    -- Liserés autour des cibles. Volontairement limités à la vue à la lunette
    -- des jumelles reco : c'est une aide à la désignation, pas un wallhack
    -- permanent pour tout le camp.
    HaloTarget = true, -- rouge : la cible que le prochain [R] marquerait
    HaloMarked = true, -- vert : les cibles déjà marquées

    PingSound = "buttons/blip1.wav", -- son joué aux alliés à chaque marquage
    MarkSound = "buttons/button17.wav", -- son joué au repéreur qui marque

    --[[ Distribution ]]---------------------------------------------------

    -- Remplacer automatiquement les jumelles classiques d'un joueur éligible
    -- par leur version reco (table LBDH_Reco.Upgrade en bas de ce fichier).
    -- À false, il faut donner les weapon_lbdh_reco_* explicitement dans les
    -- kits / le vendeur.
    AutoUpgrade = true,
}

-- Types de cible : couleur, libellé, forme du repère.
LBDH_Reco.Kinds = {
    infantry = {
        label = "Infanterie",
        color = Color(255, 90, 60),
    },
    vehicle = {
        label = "Blindé",
        color = Color(255, 175, 40),
    },
}

--[[
    Correspondance jumelles d'origine -> jumelles de reconnaissance.

    Un joueur éligible au marquage qui reçoit une paire de jumelles classique
    (kit, vendeur, F4...) la voit automatiquement remplacée par sa copie reco.
    Rien à changer dans limule_kits / kits_armes.
]]
LBDH_Reco.Upgrade = {
    ["weapon_rpw_binoculars"]          = "weapon_lbdh_reco_standard",
    ["weapon_rpw_binoculars_vintage"]  = "weapon_lbdh_reco_vintage",
    ["weapon_rpw_binoculars_scout"]    = "weapon_lbdh_reco_scout",
    ["weapon_rpw_binoculars_explorer"] = "weapon_lbdh_reco_explorer",
    ["weapon_rpw_binoculars_nvg"]      = "weapon_lbdh_reco_nvg",
}

