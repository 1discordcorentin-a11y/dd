-- oink.industries
-- lua source: addons/lp_ghomes/lua/autorun/sh_exproperties.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_ghomes — logements à louer
    Fork de gHomes (ExtReMLapin / LPN64, licence MIT : voir LICENSE), adapté le 03/11/2026 :
      - location seulement, à la porte (panneau 3D ou F2) ; PNJ réservé au staff ; pas de « valise » (DLC retiré) ;
      - logement rattaché au PERSONNAGE (lp_personnages) ; loyer payé par la banque puis le liquide (lp_economie) ;
      - failles corrigées : meubles dupliqués via « ghomes_gettable », locations de 1 s, colocataires envoyés par le
        client, boîte aux lettres ; durée bornée côté serveur, prolongation qui s'ajoute au bail ;
      - français, journal (panneau staff), bélier de police (lp_police) et menu G (lp_hud) branchés.
    Conception : claude/conception_ghomes.md.
---------------------------------------------------------------------------]]
ghomes = ghomes or {}
ghomes.list = ghomes.list or {}
ghomes.dlcs = {}
ghomes.debug = false
ghomes.rgb = Color(50, 255, 50)
ghomes.lpVersion = "1.0.1"
ghomes.percentageOnSell = 0.9   -- sans effet ici (pas d'achat)
ghomes.emulate2Dmode = false    -- false : panneau 3D devant la porte ; true : menu en F2 sur la porte

ghomes.enabledhousenames = true -- nom du logement affiché en 3D
ghomes.maxpropertiesperuser = 1 -- logements loués en même temps par personnage (colocations en plus)
ghomes.alarmprice = 2000        -- sans effet (DLC retiré)
ghomes.cooldownspawnafterrobbery = 60 * 5
ghomes.autosellafternotconnecterforxdays = 3600 * 24 * 30 -- libéré si le locataire ne se connecte pas pendant 30 jours

-- Durée de location (heures RÉELLES) : de 1 heure à 8 heures ; la prolongation s'ajoute au bail, sans dépasser 8 heures
-- (1.0.1, décision du 03/11 : 8 h max). Valeur en jours : 8 / 24.
ghomes.maxdaysrent = 8 / 24
ghomes.minrentseconds = 3600

ghomes.shouldsaveprops = false  -- 1.0.1 : logement libéré à la déconnexion → plus de sauvegarde des meubles
ghomes.delayPropSaving = 60

ghomes.propsSecurity = false    -- true : retire toutes les 15 s les props posés dans un logement par quelqu'un d'autre
ghomes.propsSecurityDelay = 15

-- 1.0.1 (décision du 03/11) : le logement redevient libre quand le locataire se déconnecte ou change de personnage,
-- et au redémarrage du serveur. Pas de remboursement du temps restant.
ghomes.sellwhenplayerleaves = true
ghomes.onlyAllowFriendsAsCoOwner = false

local metaplayer = FindMetaTable("Player")

function metaplayer:CanMasterHouse()
	return self:IsUserGroup("superadmin")
end

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("ghomes_system/sh_lang.lua")
	AddCSLuaFile("ghomes_system/client/mails.lua")
	AddCSLuaFile("ghomes_system/client/network.lua")
	AddCSLuaFile("ghomes_system/client/rendernames.lua")
	AddCSLuaFile("ghomes_system/client/3d2dvgui.lua") -- 3d vgui, modded
	AddCSLuaFile("ghomes_system/client/dermabuddy.lua") -- derma popup
	AddCSLuaFile("ghomes_system/client/ghomes_render_lib.lua")
	AddCSLuaFile("ghomes_system/ezlibs.lua")
	AddCSLuaFile("ghomes_system/sh_network.lua")
	AddCSLuaFile("ghomes_system/sh_lp.lua")
	include("ghomes_system/sh_lang.lua")
	include("ghomes_system/ezlibs.lua")
	include("ghomes_system/sh_lp.lua")             -- LP : clé personnage, droits des portes
	include("ghomes_system/server/sv_lp.lua")      -- LP : paiement, personnages, journal
	include("ghomes_system/server/houses.lua") -- houses functions with right system
	include("ghomes_system/server/save.lua") -- houses save (vars)
	include("ghomes_system/server/propsave.lua") -- prop saving system  
	include("ghomes_system/server/mails.lua") -- mails system
	include("ghomes_system/server/npc_restore.lua") -- restore the npc
	include("ghomes_system/sh_network.lua")
	include("ghomes_system/server/debug.lua")
	include("ghomes_system/sh_compatibility/main.lua")
	AddCSLuaFile()
	local filesCompatibility = select(1,file.Find( "ghomes_system/sh_compatibility/*", "LUA" ))
	local pathComp = "ghomes_system/sh_compatibility/"
	for k, v in pairs(filesCompatibility) do
		AddCSLuaFile(pathComp .. v)
	end

	resource.AddWorkshop("1217926859") -- icons and bell sound
end

if CLIENT then
	include("ghomes_system/sh_lang.lua")
	include("ghomes_system/client/network.lua")
	include("ghomes_system/client/rendernames.lua")
	include("ghomes_system/client/dermabuddy.lua")
	include("ghomes_system/client/ghomes_render_lib.lua")
	include("ghomes_system/client/mails.lua")
	include("ghomes_system/ezlibs.lua")
	include("ghomes_system/sh_lp.lua")
	include("ghomes_system/sh_network.lua")
	include ("ghomes_system/sh_compatibility/main.lua")

end

-- available choices :
--[[
	ghomes.picklanguage(ghomes.languages.fr) -- baguette
	ghomes.picklanguage(ghomes.languages.en) -- yer bloody wanker
	ghomes.picklanguage(ghomes.languages.ru) -- cyka blyat
--]] 
ghomes.picklanguage(ghomes.languages.fr)   -- LP : français

