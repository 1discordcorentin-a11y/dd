-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cl_init.lua
include("shared.lua")





local RACINE = (GM and GM.FolderName or "darkrp") .. "/gamemode/"

local function charger(dossier)
	local fichiers = file.Find(RACINE .. dossier .. "/*.lua", "LUA")
	table.sort(fichiers)
	for _, f in ipairs(fichiers) do include(dossier .. "/" .. f) end
	return #fichiers
end






local function verifier(n, quoi)
	if n > 0 then return n end
	MsgN("")
	MsgC(Color(240, 106, 90),
		"[KAVEN] AUCUN FICHIER TROUVE dans " .. RACINE .. quoi .. "/")
	MsgN("")
	MsgN("        Le gamemode occupe le dossier " .. tostring(GM and GM.FolderName))
	MsgN("        Si ce n'est pas celui attendu, RACINE est faux.")
	MsgN("")
	return 0
end

local n = verifier(charger("commun"), "commun") + verifier(charger("client"), "client")
MsgC(Color(34, 201, 190), "[KAVEN] " .. GM.Version .. " cote joueur, " .. n .. " fichiers charges.\n")

