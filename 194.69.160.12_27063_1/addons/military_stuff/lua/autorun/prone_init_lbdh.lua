-- oink.industries
-- lua source: addons/military_stuff/lua/autorun/prone_init_lbdh.lua
-- Copyright 2020, George "Stalker" Petrou. Enjoy!

-- LBDH fix (allongement double-Ctrl) : les fichiers de lua/autorun/ ne sont PAS
-- envoyés automatiquement au client par GMod. Sans ce AddCSLuaFile(), prone_init
-- n'arrive jamais côté client -> le hook Initialize n'y tourne pas -> les
-- concommands "prone"/"prone_config" ne sont pas enregistrées -> double-Ctrl HS.
AddCSLuaFile()

--[[	DOCUMENTATION
prone.Version
	- Version of Prone Mod in YearMonthDay form.

COMMANDS:
	prone
		- Client
		- Enters or exits prone.
	prone_config
		- Client
		- Opens a little config menu for your prone keys.

HOOKS:
	prone.Initialized
		- Shared
		- Called after the Prone Mod has finished loading.
	prone.ShouldChangeCalcView
		- Client
		- Should the Prone Mod handle the transition of the player's view down/up from prone.
		- Arg One:	Local player.
		- Return:	Boolean. False to disable, anything else to enable.
	prone.ShouldChangeCalcViewModelView
		- Client
		- Same as prone.ShouldChangeCalcView but for their view model.

	Note:	These hooks are called on the server and client entering prone
			They are also predicted:
	
	prone.OnPlayerEntered
		- Called when a player is getting down to go prone.
		- Arg One:	Player entering prone.
		- Arg Two:	The length of their get down animation.
	prone.OnPlayerExitted
		- Called when a player just completely exitted prone.
		- Arg One:	The player that exitted prone.
	prone.CanEnter
		- Called to see if a player can enter prone.
		- Arg One:	The player that wants to go prone.
		- Return:	A boolean determining if they can enter prone or not.
	prone.CanExit
		- Called to see if a player can exit prone.
		- Arg One:	The player that wants to exit prone.
		- Return:	A boolean determining if they can exit prone or not.
		
FUNCTIONS:
	Note: None of these functions exist till after the initialize hook is called.
	
	PLAYER:IsProne()
		- Shared
		- Returns true if the player is prone.
	PLAYER:GetProneAnimationState()
		- Shared
		- Returns one of the PRONE_ enums mentionned below.
	prone.Handle(Player)
		- Shared
		- If the player is prone this will make them end, otherwise it will make them enter prone.
		- For prediction try to call this shared if you can.
	prone.Enter(Player)
		- Shared
		- Will make the player go prone, doesn't check to see if they should or if they are already in prone.
		- You should probably check with ply:IsProne() and prone.CanEnter(Player) before using this function.
		- For prediction try to call this shared if you can.
	prone.End(Player)
		- Shared
		- Will make the given player exit prone, doesn't check to see if they should or if they are already out of prone.
		- You should probably check with ply:IsProne() and prone.CanExit(Player) before using this function.
		- For prediction try to call this shared if you can.
	prone.Exit(Player)
		- Shared
		- Will make the player immediately exit prone, skipping the get up animation. Doesn't check to see if a player is already prone.
	prone.Request()
		- Client
		- Will ask the server to exit prone if they are prone or to enter prone if they aren't.
	RunConsoleCommand("prone_config")
		- Client
		- Will open up the in-game prone configuration menu.

	Note: These functions below MUST be called in or after the prone.Initialzed hook has been called.
	prone.AddNewHoldTypeAnimation(holdtype, movingSequenceName, idleSequenceName)
		- Shared
		- Registers a new hold type animation. Requires a sequence name for the moving animation and idle animation for that holdtype.
		- Can be used to override pre-existing holdtypes. Must be called shared.
	prone.GetIdleAnimation(holdtype)
		- Shared
		- Returns the name of the sequence corresponding the idle stance of the given holdtype.
	prone.GetMovingAnimation(holdtype)
		- Shared
		- Returns the name of the sequence corresponding the moving stance of the given holdtype.

ENUMERATIONS:
	PRONE_GETTINGDOWN	= 0
		-- Prone state. Set when the player is getting down into prone.
	PRONE_INPRONE		= 1
		-- Prone state. Set when the player is down in prone.
	PRONE_GETTINGUP		= 2
		-- Prone state. Set when the player is getting up.
	PRONE_NOTINPRONE	= 3
		-- Prone state. Set when a player is not prone.
	PRONE_IMPULSE		= 217
		-- Sent to server from client using CUserCmd:SetImpulse() to signify the user wanting to go prone.
	PRONE_CUSTOM_ANIM_EVENT_NUM		= 69420
		-- Passed as a data arg with Player:DoCustomAnimEvent() to be used in the GM:DoAnimationEvent hook.

CONVARS:
	prone_movespeed
		-- Server (replicated and archived)
		-- Number, speed of moving while prone.
	prone_bindkey_enabled
		-- Client (archived)
		-- Boolean (1 or 0), should a bind key be pressed to enter prone, or just the "prone" command.
	prone_bindkey_key
		-- Client (archived)
		-- Number, representing a KEY enum, for what the bind key should be.
	prone_bindkey_doubletap
		-- Client (archived)
		-- Boolean, should we have to double press the bind key to go prone.
	prone_jumptogetup
		-- Client (archived)
		-- Boolean, should the jump key toggle prone.
	prone_jumptogetup_doubletap
		-- Client (archived)
		-- Boolean, if prone_jumptogetup is enabled, should we have to double tap it.
	prone_disabletransitions
		-- Client (archived)
		-- Boolean, should we disable view transitions when entering and exitting prone.
]]

-- LBDH : marqueur au scope fichier (s'affiche dès le chargement du fichier,
-- indépendamment du hook Initialize). Sert à prouver que CE fichier SFTP se
-- charge bien côté client, sans collision CRC avec le GMA workshop.
print("[LBDH-PRONE] prone_init_lbdh.lua chargé (realm=" .. (SERVER and "SERVER" or "CLIENT") .. ")")

----------------------------------------------------------------
-- Initialization
----------------------------------------------------------------
prone = prone or {}
prone.Config = prone.Config or {}
prone.Animations = prone.Animations or {}

-- YearMonthDay
prone.Version = 20200711

-- States
PRONE_GETTINGDOWN	= 0
PRONE_INPRONE		= 1
PRONE_GETTINGUP		= 2
PRONE_NOTINPRONE	= 3

-- The impulse number to be used for toggling prone.
-- If anybody steals my number there will be hell to pay.
PRONE_IMPULSE = 127

-- This number is passed as the "data" arg to ply:DoCustomAnimEvent().
-- Again, steal this number and there will be hell to pay.
PRONE_CUSTOM_ANIM_EVENT_NUM = 69420

if SERVER then
	-- LBDH fix : ces AddCSLuaFile DOIVENT être au niveau fichier (pas dans le hook
	-- Initialize). Le hook Initialize ne se rejoue pas au hot-refresh du déploiement
	-- incrémental (l'event Initialize n'est tiré qu'au chargement de map), donc les
	-- fichiers prone n'entraient jamais dans la liste d'envoi client -> cl_prone
	-- absent côté client -> prone_config "Unknown command", sans erreur rouge.
	-- Ici (scope fichier) ils sont réenregistrés à chaque (re)chargement du fichier.
	-- Dossier renommé prone/ -> prone_lbdh/ pour ne pas être masqué par le GMA
	-- workshop 775573383 qui embarque son propre lua/prone/.
	AddCSLuaFile("prone_lbdh/class_prone_statedata.lua")
	AddCSLuaFile("prone_lbdh/config.lua")
	AddCSLuaFile("prone_lbdh/sh_prone.lua")
	AddCSLuaFile("prone_lbdh/sh_thirdparty_compat.lua")
	AddCSLuaFile("prone_lbdh/cl_prone.lua")

	-- LBDH : plus de resource.AddWorkshop("775573383") depuis le 2026-09-11. Ses 6
	-- fichiers de contenu sont deja dans la collection du serveur, a l'identique
	-- (meme CRC) : l'appel faisait telecharger et monter l'item a la connexion pour rien.
end

-- LBDH : chargement au SCOPE FICHIER (garanti de s'exécuter — contrairement au
-- hook Initialize qui, ici, ne se déclenchait pas de façon fiable). On charge
-- immédiatement les fichiers qui ne dépendent pas du gamemode, dont cl_prone.lua
-- qui enregistre les concommands prone / prone_config.
include("prone_lbdh/class_prone_statedata.lua")
include("prone_lbdh/config.lua")
include("prone_lbdh/sh_prone.lua")
if SERVER then
	include("prone_lbdh/sv_prone.lua")
else
	include("prone_lbdh/cl_prone.lua")
end
print("[LBDH-PRONE] chargé au scope fichier - prone_config enregistré (realm=" .. (SERVER and "SERVER" or "CLIENT") .. ")")

-- sh_thirdparty_compat lit GAMEMODE.DerivedFrom (DarkRP) -> il DOIT attendre que
-- le gamemode soit prêt, donc on le laisse dans Initialize (non critique pour les
-- concommands ; ne fait qu'ajouter les hooks prone.CanEnter selon le gamemode).
hook.Add("Initialize", "prone.Initialize.LBDH", function()
	include("prone_lbdh/sh_thirdparty_compat.lua")
	hook.Call("prone.Initialized")
end)


----------------------------------------------------------------
-- Pre-Library
---------------
-- Collection of small functions used throughout the addon.
----------------------------------------------------------------

---------------------
-- prone.WritePlayer
---------------------
-- Desc:		Writes a player entity via the net library.
-- Arg One:		Player, to write.
function prone.WritePlayer(ply)
	if IsValid(ply) then
		net.WriteUInt(ply:EntIndex(), 7)
	else
		net.WriteUInt(0, 7)
	end
end

--------------------
-- prone.ReadPlayer
--------------------
-- Desc:		Reads a player entity via the net library.
-- Arg One:		Player, to read.
function prone.ReadPlayer()
	local i = net.ReadUInt(7)
	if not i then
		return
	end
	return Entity(i)
end

-- Sandbox C-Menu
if CLIENT then
	hook.Add("PopulateToolMenu", "prone.SandboxOptionsMenu", function()
		spawnmenu.AddToolMenuOption("Utilities", "User", "prone_options", "Prone Options", "", "", function(panel)
			panel:SetName("Prone Mod")
			panel:AddControl("Header", {
				Text = "",
				Description = "Configuration menu for the Prone Mod."
			})

			panel:AddControl("Checkbox", {
				Label = "Enable the bind key",
				Command = "prone_bindkey_enabled"
			})

			panel:AddControl("Checkbox", {
				Label = "Double-tap the bind key",
				Command = "prone_bindkey_doubletap"
			})

			panel:AddControl("Checkbox", {
				Label = "Can press jump to get up",
				Command = "prone_jumptogetup"
			})

			panel:AddControl("Checkbox", {
				Label = "Double-tap jump to get up",
				Command = "prone_jumptogetup_doubletap"
			})

			panel:AddControl("Numpad", {
				Label = "Set the Bind-Key",
				Command = "prone_bindkey_key"
			})
		end)
	end)
end
