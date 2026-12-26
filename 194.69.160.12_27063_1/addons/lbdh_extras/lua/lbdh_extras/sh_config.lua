-- oink.industries
-- lua source: addons/lbdh_extras/lua/lbdh_extras/sh_config.lua
--[[
    LBDH - Extras : configuration (partagee, envoyee au client : rien de secret ici)
]]

LBDH_Extras.Config = LBDH_Extras.Config or {}
local C = LBDH_Extras.Config

-- Les deux extras vendus sur la boutique. L'id est celui passe par Tebex :
--   lbdh_extras_grant {steamid} titre
-- (Le papier a lettres personnalise du courrier a ete retire le 12/09.)
C.Extras = {
    { id = "titre",  label = "Titre RP",          desc = "Un surnom affiché dans le Tab et le chat, à côté du pseudo." },
    { id = "tenue",  label = "Tenue d'apparat",   desc = "L'uniforme de cérémonie de ton grade, à porter quand tu veux." },
    -- 28/09 : gagnee dans les caisses (jamais vendue au F4). Donnee a chaque apparition.
    { id = "guitare", label = "Guitare",          desc = "Une guitare dans ton paquetage, à chaque déploiement." },
    -- 18/12 : gagne dans la Valise du permissionnaire (Legendaire). Paquet du camp (lbdh_biere_cigarettes),
    -- donne a chaque apparition.
    { id = "cigarettes", label = "Paquet de cigarettes", desc = "Un paquet de cigarettes et un briquet, à chaque déploiement." },
}

-- Guitare ------------------------------------------------------------------------
-- Classe de l'arme (SWEP du Workshop 375416144, « Guitare » acoustique renommee par lbdh_guitare).
-- Tant que l'item n'est pas dans la collection du serveur, l'arme n'existe pas : rien n'est donne et
-- les caisses ne la tirent pas (lbdh_caisses verifie weapons.GetStored).
C.GuitareClasse = "guitar_stalker"

-- Titre RP ---------------------------------------------------------------------
-- Longueur max (en caracteres, pas en octets : les accents comptent pour un).
C.TitreMax = 28
-- Couleur du titre dans le tab et balise echat pour le chat.
C.TitreColor = Color(210, 160, 50)
C.TitreChatTag = "<rgb:210,160,50>"
-- Separateur pose devant le titre ("Pseudo · dit le Renard").
C.TitreSep = "\194\183" -- « · » en UTF-8


-- Tenue d'apparat ---------------------------------------------------------------
-- Uniforme de ceremonie par camp et par palier (en = homme du rang, nco = sous-
-- officier, co = officier). %s = numero de peau (01, 04, 06) repris du modele
-- de combat, pour garder le meme visage.
C.Tenues = {
    US = {
        en  = "models/formal/infantry/en/formal_en_%s.mdl",
        nco = "models/formal/infantry/nco/formal_nco_%s.mdl",
        co  = "models/formal/infantry/co/formal_co_%s.mdl",
    },
    ALL = {
        en  = "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_%s.mdl",
        nco = "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_%s.mdl",
        -- pas de tenue de parade pour les officiers allemands dans le pack
    },
}
-- Peau de repli si le numero repris du modele n'existe pas en version parade.
C.TenueSkinDefaut = "01"
-- Delai (s) apres le spawn avant de poser la tenue : le F4 pose ses bodygroups
-- a +1,5 s, on passe derriere lui.
C.TenueDelaiSpawn = 2

-- Staff autorise a poser un titre (!titre) et a donner/retirer un extra a la main.
-- Compare en EXACT sur ply:GetUserGroup(), comme lbdh_medailles.
C.AdminGroups = {
    ["superadmin"]        = true,
    ["developpeur"]       = true,
    ["super_admin"]       = true,
}
C.AdminSteamIDs = {
    ["76561198823240219"] = true, -- patron (proprietaire)
    ["76561198367187162"] = true, -- acces demande par le patron
}

-- Commande chat qui ouvre le menu du joueur.
C.ChatCommands = { ["!extras"] = true, ["/extras"] = true, ["!extra"] = true }

