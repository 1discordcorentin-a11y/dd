-- oink.industries
-- lua source: addons/lp_inventaire/lua/autorun/lp_inventaire_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : inventaire — sac à dos (v1.3 : + gilets pare-balles)
    Le sac à dos (SWEP lp_sac_a_dos, sélecteur d'armes habituel) remplace la poche DarkRP :
    4 emplacements (6 VIP) pour ranger armes et objets. Fouillé par la police, tombe au sol à la mort.
    Dépend de lp_core (base de données) et lp_personnages (personnage actif, statut VIP).
    Ordre de chargement :
      partagé : sh_config → sh_objets → sh_inventaire → sh_gilets
      serveur : sv_stockage → sv_inventaire → sv_armes → sv_monde → sv_entites → sv_police → sv_gilets → sv_net
      client  : cl_inventaire → cl_sac → cl_gilets → cl_coffre
    1.6.0 (29/10) : coffres de la banque (sh_coffre, sv_coffre, cl_coffre, entité lp_coffre_banque) : 10 cases,
    15 VIP, 20 VIP+ par personnage ; casiers posés par le staff (lp_coffre_poser).
    1.7.0 (05/11) : liste blanche des classes rangeables (Config.ListeBlanche), sac et coffres des véhicules.
---------------------------------------------------------------------------]]
LPInv = LPInv or {}
LPInv.Version = "1.9.1"   -- 17/12 (1.9.1) : aperçu 3D réparé (modèles non précachés côté client) ; 1.9.0, 17/12 : aperçu 3D des objets dans les cases (sac, coffres de la banque, coffre des véhicules) au lieu de l'icône à plat ; 1.8.7, 16/12 : /drop des armes FA:S réparé (modèle vide refusé par DarkRP, restrictdrop) ; 1.8.6, 10/12 : sac à emporter du Cuisinier (rfs_bag) rangeable, contenu gardé ; 1.8.5, 09/12 : imprimante refusée dans le coffre de véhicule (DisableDuplicator) ; 1.8.4, 09/12 : coffre de véhicule : objet tenu rangé directement (R), palettes de meth et bocaux de weed ; 1.8.3 (08/12) : toutes les armes FA:S lâchables dans tous les métiers (sauf service police) ; 1.8.2 : arme du Citoyen VIP lâchable (1 arme offerte / 30 min) ; 1.8.1 : entités directement dans le coffre des véhicules (imprimantes, sacs de butin) ; 1.8.0 : armes à feu FA:S 2.0 (conversion des armes rangées, liste blanche)

local dossier = "lp_inventaire/"
local partage = { "sh_config.lua", "sh_objets.lua", "sh_inventaire.lua", "sh_gilets.lua", "sh_coffre.lua" }
local serveur = { "sv_stockage.lua", "sv_inventaire.lua", "sv_armes.lua", "sv_monde.lua", "sv_entites.lua", "sv_police.lua", "sv_gilets.lua", "sv_net.lua", "sv_coffre.lua", "sv_arme_vip.lua" }
local client  = { "cl_inventaire.lua", "cl_apercu.lua", "cl_sac.lua", "cl_gilets.lua", "cl_coffre.lua" }   -- 1.9.0 : cl_apercu (aperçu 3D)

if SERVER then
    if not LPCore then
        ErrorNoHalt("[LP:inventaire] lp_core est introuvable : installe l'addon lp_core.\n")
        return
    end
    for _, f in ipairs(partage) do AddCSLuaFile(dossier .. f) end
    for _, f in ipairs(client) do AddCSLuaFile(dossier .. f) end
    AddCSLuaFile(dossier .. "cl_coffre_staff.lua")
    for _, f in ipairs(partage) do include(dossier .. f) end
    for _, f in ipairs(serveur) do include(dossier .. f) end
else
    for _, f in ipairs(partage) do include(dossier .. f) end
    for _, f in ipairs(client) do include(dossier .. f) end
    -- 1.6.1 : page du panneau staff ; lp_moderation se charge après nous (ordre alphabétique) → à Initialize
    hook.Add("Initialize", "LPInv.CoffresStaff", function() include(dossier .. "cl_coffre_staff.lua") end)
end

