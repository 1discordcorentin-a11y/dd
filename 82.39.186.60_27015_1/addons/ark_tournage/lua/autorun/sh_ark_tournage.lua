-- oink.industries
-- lua source: addons/ark_tournage/lua/autorun/sh_ark_tournage.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- OUTIL DE TOURNAGE « ArkCam » (15/11/2026) : la camera et l'interface pour filmer les
-- techniques d'Arkaia (TikTok, OBS 4K 60 i/s, recadre en 9:16 au montage). Aucun effet
-- visuel ici. F10 ouvre le panneau ; chaque fonction a sa commande `arkcam_*` (README.md).
--
-- Chargement : ce fichier (partage) pose ArkCam et les droits, puis inclut le reste. Le
-- serveur verifie TOUJOURS le groupe ; le client ne s'en sert que pour montrer ou non la
-- touche et le panneau. `ark_ui` se charge APRES cet addon (ordre alphabetique) : ARK_UI
-- n'est resolu qu'a l'ouverture du panneau.

ArkCam = ArkCam or {}

-- Groupes SAM autorises. `videaste` n'existe pas encore : a creer dans SAM, ou a remplacer
-- par un groupe existant.
ArkCam.Groupes = { "superadmin", "admin", "videaste" }

local permis
function ArkCam.Autorise(ply)
    if not IsValid(ply) or not ply.GetUserGroup then return false end
    if not permis then
        permis = {}
        for _, g in ipairs(ArkCam.Groupes) do permis[g] = true end
    end
    return permis[ply:GetUserGroup()] == true
end

-- Noms des messages reseau (cadences dans !!!!_sv_net_antispam.lua).
ArkCam.NET_ETAT   = "ArkCam_Etat"     -- client -> serveur : camera active ? reperes actifs ?
ArkCam.NET_POS    = "ArkCam_Pos"      -- client -> serveur : position de la camera (PVS), 10/s au plus
ArkCam.NET_REPERE = "ArkCam_Repere"   -- serveur -> client autorise : une technique lancee

local CL = { "cl_outils.lua", "cl_propre.lua", "cl_cadre.lua", "cl_camera.lua", "cl_reperes.lua", "cl_panneau.lua" }

if SERVER then
    for _, f in ipairs(CL) do AddCSLuaFile("ark_tournage/" .. f) end
    include("ark_tournage/sv_tournage.lua")
else
    for _, f in ipairs(CL) do include("ark_tournage/" .. f) end
end

