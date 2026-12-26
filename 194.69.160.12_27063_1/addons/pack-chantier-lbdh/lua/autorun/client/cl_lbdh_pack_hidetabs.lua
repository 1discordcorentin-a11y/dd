-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/autorun/client/cl_lbdh_pack_hidetabs.lua
-- Pack Chantier LBDH — retrait de l'onglet « Liste d'objets » du menu Q.
--
-- Le contenu qui y vivait est repris dans l'onglet « Pack Chantier LBDH » :
-- la categorie Plastic (spawnlist GMod 008-plastic) est dans lbdh_pack/data_05.lua.
--
-- ATTENTION : cet onglet accueille aussi tout ce qui passe par le hook
-- PopulateContent, notamment « Roleplay Props » de mdl_props_ww2. Le retirer
-- rend ces props inaccessibles depuis le menu Q.

if not CLIENT then return end

-- Nom interne des onglets a retirer. Ce sont des jetons de traduction, pas le
-- libelle affiche. Jeton releve en jeu via lbdh_pack_onglets : « Liste d'objets »
-- = #spawnmenu.content_tab (et non #spawnmenu.category.browse, qui n'existe pas).
local A_RETIRER = {
	["#spawnmenu.content_tab"] = true,
}

local function ListerOnglets()
	local noms = {}
	for nom in pairs( spawnmenu.GetCreationTabs() ) do
		noms[ #noms + 1 ] = nom
	end
	table.sort( noms )
	return noms
end

local function Purger()
	local tabs = spawnmenu.GetCreationTabs()
	local retires = {}

	for nom in pairs( tabs ) do
		if A_RETIRER[ nom ] then
			tabs[ nom ] = nil
			retires[ #retires + 1 ] = nom
		end
	end

	return retires
end

-- Les onglets de base sont enregistres au chargement du gamemode, donc apres
-- l'autorun, mais AVANT OnGamemodeLoaded, ou sandbox construit le menu Q
-- (hook "CreateSpawnMenu"). Notre abonne, pose ici pendant l'autorun, passe
-- avant le sien : l'onglet est retire avant la construction, et le menu n'a
-- plus a etre reconstruit une seconde fois a l'arrivee en jeu (spawnmenu_reload
-- = tous les onglets repeuples dans la meme image, plusieurs secondes figees).
local retiresTot = {}
local menuDejaBati = false

hook.Add( "OnGamemodeLoaded", "lbdh_pack_purge_onglets_avant_menu", function()
	-- g_SpawnMenu deja la : CreateSpawnMenu est passe avant nous, l'onglet est
	-- donc deja bati ; le filet d'InitPostEntity devra reconstruire le menu.
	menuDejaBati = IsValid( g_SpawnMenu )
	retiresTot = Purger()
end )

-- Filet : onglet encore enregistre a l'arrivee, retire trop tard (menu deja
-- bati avec lui), ou menu jamais bati : ancien comportement, retrait puis
-- reconstruction.
hook.Add( "InitPostEntity", "lbdh_pack_purge_onglets", function()
	timer.Simple( 1, function()
		local retires = Purger()

		if #retires == 0 and ( menuDejaBati or not IsValid( g_SpawnMenu ) ) then
			retires = retiresTot
		end

		if #retires > 0 then
			MsgN( "[pack-chantier-lbdh] onglet(s) retire(s) : " .. table.concat( retires, ", " ) )
			-- reconstruit le menu, sinon l'onglet deja bati reste affiche
			RunConsoleCommand( "spawnmenu_reload" )
		elseif #retiresTot > 0 then
			MsgN( "[pack-chantier-lbdh] onglet(s) retire(s) avant construction du menu : " .. table.concat( retiresTot, ", " ) )
		else
			-- Si le jeton attendu ne correspond pas, on affiche la liste reelle
			-- plutot que d'echouer en silence.
			MsgN( "[pack-chantier-lbdh] aucun onglet retire. Onglets presents :" )
			for _, nom in ipairs( ListerOnglets() ) do
				MsgN( "   " .. nom )
			end
		end
	end )
end )

concommand.Add( "lbdh_pack_onglets", function()
	MsgN( "[pack-chantier-lbdh] onglets du menu Q :" )
	for _, nom in ipairs( ListerOnglets() ) do
		MsgN( "   " .. nom )
	end
end, nil, "Liste le nom interne des onglets du menu Q." )

