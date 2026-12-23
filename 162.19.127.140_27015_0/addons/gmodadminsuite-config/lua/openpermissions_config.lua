-- oink.industries
-- lua source: addons/gmodadminsuite-config/lua/openpermissions_config.lua
--[[

	   ____                   ____                      _           _                 
	  / __ \____  ___  ____  / __ \___  _________ ___  (_)_________(_)___  ____  _____
	 / / / / __ \/ _ \/ __ \/ /_/ / _ \/ ___/ __ `__ \/ / ___/ ___/ / __ \/ __ \/ ___/
	/ /_/ / /_/ /  __/ / / / ____/  __/ /  / / / / / / (__  |__  ) / /_/ / / / (__  ) 
	\____/ .___/\___/_/ /_/_/    \___/_/  /_/ /_/ /_/_/____/____/_/\____/_/ /_/____/  
	    /_/                                                                           

	Welcome to the OpenPermissions configuration file.
	This is where you'll define who is an OpenPermissions Operator.

	Operators have maximum permissions - you could call them "superadmins" of OpenPermissions.
	They have access to changing the permissions of the server, so only add people you trust here!

]]

-- Enter usergroups that should be Operators
-- KAVEN 25/10/2026 (le fondateur) : seuls les fondateurs (SAM « fondateur », qui descend de « superadmin ») ont tout.
-- Les autres grades recoivent leurs droits par notre code (serveur/55d-blogs-acces.lua).
OpenPermissions.Operators.Usergroups = {"fondateur", "superadmin"}

-- Enter SteamIDs or SteamID64s of people who should be Operators
-- KAVEN 25/10/2026 : vide. Le fichier livre donnait les pleins droits aux comptes Steam de l'auteur.
OpenPermissions.Operators.SteamIDs = {}

-- Don't delete the line below; your config will break.
return true
