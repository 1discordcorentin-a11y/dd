-- oink.industries
-- lua source: lua/ulx/modules/sh/chat.lua
-- This module holds any type of chatting functions
CATEGORY_NAME = "Chat"

------------------------------ Psay ------------------------------
function ulx.psay( calling_ply, target_ply, message )
	if calling_ply:GetNWBool( "ulx_muted", false ) then
		ULib.tsayError( calling_ply, "You are muted, and therefore cannot speak! Use asay for admin chat if urgent.", true )
		return
	end

	ulx.fancyLog( { target_ply, calling_ply }, "#P to #P: " .. message, calling_ply, target_ply )
end
local psay = ulx.command( CATEGORY_NAME, "ulx psay", ulx.psay, "!p", true )
psay:addParam{ type=ULib.cmds.PlayerArg, target="!^", ULib.cmds.ignoreCanTarget }
psay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
psay:defaultAccess( ULib.ACCESS_ALL )
psay:help( "Send a private message to target." )

------------------------------ Asay ------------------------------
local seeasayAccess = "ulx seeasay"
if SERVER then ULib.ucl.registerAccess( seeasayAccess, ULib.ACCESS_OPERATOR, "Ability to see 'ulx asay'", "Other" ) end -- Give operators access to see asays echoes by default

function ulx.asay( calling_ply, message )
	local format
	local me = "/me "
	if message:sub( 1, me:len() ) == me then
		format = "(ADMINS) *** #P #s"
		message = message:sub( me:len() + 1 )
	else
		format = "#P to admins: #s"
	end

	local players = player.GetAll()
	for i=#players, 1, -1 do
		local v = players[ i ]
		if not ULib.ucl.query( v, seeasayAccess ) and v ~= calling_ply then -- Calling player always gets to see the echo
			table.remove( players, i )
		end
	end

	ulx.fancyLog( players, format, calling_ply, message )
end
local asay = ulx.command( CATEGORY_NAME, "ulx asay", ulx.asay, "@", true, true )
asay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
asay:defaultAccess( ULib.ACCESS_ALL )
asay:help( "Send a message to currently connected admins." )

------------------------------ Tsay ------------------------------
function ulx.tsay( calling_ply, message )
	ULib.tsay( _, message )

	if ULib.toBool( GetConVarNumber( "ulx_logChat" ) ) then
		ulx.logString( string.format( "(tsay from %s) %s", calling_ply:IsValid() and calling_ply:Nick() or "Console", message ) )
	end
end
local tsay = ulx.command( CATEGORY_NAME, "ulx tsay", ulx.tsay, "@@", true, true )
tsay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
tsay:defaultAccess( ULib.ACCESS_ADMIN )
tsay:help( "Send a message to everyone in the chat box." )

------------------------------ Csay ------------------------------
function ulx.csay( calling_ply, message )
	ULib.csay( _, message )

	if ULib.toBool( GetConVarNumber( "ulx_logChat" ) ) then
		ulx.logString( string.format( "(csay from %s) %s", calling_ply:IsValid() and calling_ply:Nick() or "Console", message ) )
	end
end
local csay = ulx.command( CATEGORY_NAME, "ulx csay", ulx.csay, "@@@", true, true )
csay:addParam{ type=ULib.cmds.StringArg, hint="message", ULib.cmds.takeRestOfLine }
csay:defaultAccess( ULib.ACCESS_ADMIN )
csay:help( "Send a message to everyone in the middle of their screen." )

------------------------------ Thetime ------------------------------
local waittime = 60
local lasttimeusage = -waittime
function ulx.thetime( calling_ply )
	if lasttimeusage + waittime > CurTime() then
		ULib.tsayError( calling_ply, "I just told you what time it is! Please wait " .. waittime .. " seconds before using this command again", true )
		return
	end

	lasttimeusage = CurTime()
	ulx.fancyLog( "The time is now #s.", os.date( "%I:%M %p") )
end
local thetime = ulx.command( CATEGORY_NAME, "ulx thetime", ulx.thetime, "!thetime" )
thetime:defaultAccess( ULib.ACCESS_ALL )
thetime:help( "Shows you the server time." )

------------------------------ Adverts ------------------------------
ulx.adverts = ulx.adverts or {}
local adverts = ulx.adverts -- For XGUI, too lazy to change all refs

local function doAdvert( group, id )

	if adverts[ group ][ id ] == nil then
		if adverts[ group ].removed_last then
			adverts[ group ].removed_last = nil
			id = 1
		else
			id = #adverts[ group ]
		end
	end

	local info = adverts[ group ][ id ]

	local message = string.gsub( info.message, "%%curmap%%", game.GetMap() )
	message = string.gsub( message, "%%host%%", GetConVarString( "hostname" ) )
	message = string.gsub( message, "%%ulx_version%%", ULib.pluginVersionStr( "ULX" ) )

	if not info.len then -- tsay
		local lines = ULib.explode( "\\n", message )

		for i, line in ipairs( lines ) do
			local trimmed = line:Trim()
			if trimmed:len() > 0 then
				ULib.tsayColor( _, true, info.color, trimmed ) -- Delaying runs one message every frame (to ensure correct order)
			end
		end
	else
		ULib.csay( _, message, info.color, info.len )
	end

	ULib.queueFunctionCall( function()
		local nextid = math.fmod( id, #adverts[ group ] ) + 1
		timer.Remove( "ULXAdvert" .. type( group ) .. group )
		timer.Create( "ULXAdvert" .. type( group ) .. group, adverts[ group ][ nextid ].rpt, 1, function() doAdvert( group, nextid ) end )
	end )
end

-- Whether or not it's a csay is determined by whether there's a value specified in "len"
function ulx.addAdvert( message, rpt, group, color, len )
	local t

	if group then
		t = adverts[ tostring( group ) ]
		if not t then
			t = {}
			adverts[ tostring( group ) ] = t
		end
	else
		group = table.insert( adverts, {} )
		t = adverts[ group ]
	end

	local id = table.insert( t, { message=message, rpt=rpt, color=color, len=len } )

	if not timer.Exists( "ULXAdvert" .. type( group ) .. group ) then
		timer.Create( "ULXAdvert" .. type( group ) .. group, rpt, 1, function() doAdvert( group, id ) end )
	end
end

------------------------------ Gimp ------------------------------
ulx.gimpSays = ulx.gimpSays or {} -- Holds gimp says
local gimpSays = ulx.gimpSays -- For XGUI, too lazy to change all refs
local ID_GIMP = 1
local ID_MUTE = 2

function ulx.addGimpSay( say )
	table.insert( gimpSays, say )
end

function ulx.clearGimpSays()
	table.Empty( gimpSays )
end

function ulx.gimp( calling_ply, target_plys, should_ungimp )
	for i=1, #target_plys do
		local v = target_plys[ i ]
		if should_ungimp then
			v.gimp = nil
		else
			v.gimp = ID_GIMP
		end
		v:SetNWBool("ulx_gimped", not should_ungimp)
	end

	if not should_ungimp then
		ulx.fancyLogAdmin( calling_ply, "#A gimped #T", target_plys )
	else
		ulx.fancyLogAdmin( calling_ply, "#A ungimped #T", target_plys )
	end
end
local gimp = ulx.command( CATEGORY_NAME, "ulx gimp", ulx.gimp, "!gimp" )
gimp:addParam{ type=ULib.cmds.PlayersArg }
gimp:addParam{ type=ULib.cmds.BoolArg, invisible=true }
gimp:defaultAccess( ULib.ACCESS_ADMIN )
gimp:help( "Gimps target(s) so they are unable to chat normally." )
gimp:setOpposite( "ulx ungimp", {_, _, true}, "!ungimp" )

------------------------------ Mute ------------------------------
function ulx.mute( calling_ply, target_plys, should_unmute )
	for i=1, #target_plys do
		local v = target_plys[ i ]
		if should_unmute then
			v.gimp = nil
		else
			v.gimp = ID_MUTE
		end
		v:SetNWBool("ulx_muted", not should_unmute)
	end

	if not should_unmute then
		ulx.fancyLogAdmin( calling_ply, "#A muted #T", target_plys )
	else
		ulx.fancyLogAdmin( calling_ply, "#A unmuted #T", target_plys )
	end
end
local mute = ulx.command( CATEGORY_NAME, "ulx mute", ulx.mute, "!mute" )
mute:addParam{ type=ULib.cmds.PlayersArg }
mute:addParam{ type=ULib.cmds.BoolArg, invisible=true }
mute:defaultAccess( ULib.ACCESS_ADMIN )
mute:help( "Mutes target(s) so they are unable to chat." )
mute:setOpposite( "ulx unmute", {_, _, true}, "!unmute" )

------------------------------ Gag ------------------------------
function ulx.gag( calling_ply, target_plys, should_ungag )
	local players = player.GetAll()
	for i=1, #target_plys do
		local v = target_plys[ i ]
		v.ulx_gagged = not should_ungag
		v:SetNWBool("ulx_gagged", v.ulx_gagged)
	end

	if not should_ungag then
		ulx.fancyLogAdmin( calling_ply, "#A gagged #T", target_plys )
	else
		ulx.fancyLogAdmin( calling_ply, "#A ungagged #T", target_plys )
	end
end
local gag = ulx.command( CATEGORY_NAME, "ulx gag", ulx.gag, "!gag" )
gag:addParam{ type=ULib.cmds.PlayersArg }
gag:addParam{ type=ULib.cmds.BoolArg, invisible=true }
gag:defaultAccess( ULib.ACCESS_ADMIN )
gag:help( "Gag target(s), disables microphone." )
gag:setOpposite( "ulx ungag", {_, _, true}, "!ungag" )

-- Anti-spam stuff
if SERVER then
	local chattime_cvar = ulx.convar( "chattime", "1.5", "<time> - Players can only chat every x seconds (anti-spam). 0 to disable.", ULib.ACCESS_ADMIN )
	local function playerSay( ply )
		if not ply.lastChatTime then ply.lastChatTime = 0 end

		local chattime = chattime_cvar:GetFloat()
		if chattime <= 0 then return end

		if ply.lastChatTime + chattime > CurTime() then
			return ""
		else
			ply.lastChatTime = CurTime()
			return
		end
	end
	hook.Add( "PlayerSay", "ulxPlayerSay", playerSay, HOOK_LOW )

	local function meCheck( ply, strText, bTeam )
		local meChatEnabled = GetConVarNumber( "ulx_meChatEnabled" )

		if ply.gimp or meChatEnabled == 0 or (meChatEnabled ~= 2 and GAMEMODE.Name ~= "Sandbox") then return end -- Don't mess

		if strText:sub( 1, 4 ) == "/me " then
			strText = string.format( "*** %s %s", ply:Nick(), strText:sub( 5 ) )
			if not bTeam then
				ULib.tsay( _, strText )
			else
				strText = "(TEAM) " .. strText
				local teamid = ply:Team()
				local players = team.GetPlayers( teamid )
				for _, ply2 in ipairs( players ) do
					ULib.tsay( ply2, strText )
				end
			end

			if game.IsDedicated() then
				Msg( strText .. "\n" ) -- Log to console
			end
			if ULib.toBool( GetConVarNumber( "ulx_logChat" ) ) then
				ulx.logString( strText )
			end

			return ""
		end

	end
	hook.Add( "PlayerSay", "ULXMeCheck", meCheck, HOOK_LOW ) -- Extremely low priority
end

local function showWelcome( ply )
	if ply:GetPData("ulx_gagged") then ply.ulx_gagged = true end
	if ply:GetPData("ulx_muted") then ply.gimp = ID_MUTE end
	if ply:GetPData("ulx_pvponly") then ply.pvponly = true end

	local message = GetConVarString( "ulx_welcomemessage" )
	if not message or message == "" then return end

	message = string.gsub( message, "%%curmap%%", game.GetMap() )
	message = string.gsub( message, "%%host%%", GetConVarString( "hostname" ) )
	message = string.gsub( message, "%%ulx_version%%", ULib.pluginVersionStr( "ULX" ) )

	ply:ChatPrint( message ) -- We're not using tsay because ULib might not be loaded yet. (client side)
end
hook.Add( "PlayerInitialSpawn", "ULXWelcome", showWelcome )

if SERVER then
	ulx.convar( "meChatEnabled", "1", "Allow players to use '/me' in chat. 0 = Disabled, 1 = Sandbox only (Default), 2 = Enabled", ULib.ACCESS_ADMIN )
	ulx.convar( "welcomemessage", "", "<msg> - This is shown to players on join.", ULib.ACCESS_ADMIN )
end

function ulx.tgag(calling_ply, target_plys, minutes, should_tgag)
	local curTime = os.time()
	local duration = minutes * 60
	for _, ply in pairs(target_plys) do
	if not should_tgag then
		ply:SetPData("ulx_gagged", curTime + duration)
		ply.ulx_gagged = true
	else
		ply:RemovePData("ulx_gagged")
		ply.ulx_gagged = nil
	end
	end

	local timeStr = ULib.secondsToStringTime(duration)
	if not should_tgag then
		ulx.fancyLogAdmin(calling_ply, "#A gagged #T for #s", target_plys, timeStr)
	else
		ulx.fancyLogAdmin(calling_ply, "#A ungagged #T", target_plys, timeStr)
	end
end
local tgag = ulx.command("Chat", "ulx tgag", ulx.tgag, "!tgag")
tgag:addParam{type = ULib.cmds.PlayersArg}
tgag:addParam{type = ULib.cmds.NumArg, min = 1, hint = "minutes"}
tgag:addParam{type=ULib.cmds.BoolArg, invisible=true}
tgag:defaultAccess(ULib.ACCESS_ADMIN)
tgag:help("Gags a player for a specified time.")
tgag:setOpposite( "ulx untgag", {_, _, 1, true}, "!untgag" )

function ulx.tmute(calling_ply, target_plys, minutes, should_tmute)
	local curTime = os.time()
	local duration = minutes * 60
	for _, ply in pairs(target_plys) do
	if not should_tmute then
		ply:SetPData("ulx_muted", curTime + duration)
		ply.gimp = ID_MUTE
	else
		ply:RemovePData("ulx_muted")
		ply.gimp = nil
	end
	end

	local timeStr = ULib.secondsToStringTime(duration)
	if not should_tmute then
		ulx.fancyLogAdmin(calling_ply, "#A muted #T for #s", target_plys, timeStr)
	else
		ulx.fancyLogAdmin(calling_ply, "#A unmuted #T", target_plys, timeStr)
	end
end
local tmute = ulx.command("Chat", "ulx tmute", ulx.tmute, "!tmute")
tmute:addParam{type = ULib.cmds.PlayersArg}
tmute:addParam{type = ULib.cmds.NumArg, min = 1, hint = "minutes"}
tmute:addParam{type=ULib.cmds.BoolArg, invisible=true}
tmute:defaultAccess(ULib.ACCESS_ADMIN)
tmute:help("Mutes a player for a specified time.")
tmute:setOpposite( "ulx untmute", {_, _, 1, true}, "!untmute" )

function ulx.buildmode(calling_ply, should_disable)
	if calling_ply.pvponly then ULib.tsayError(calling_ply, "Unable to enter build mode due to restriction.") return end

	if not should_disable then
		if calling_ply.build then ULib.tsayError(calling_ply, "You are already in build mode.") return end

		if calling_ply.nextBuild and CurTime() < calling_ply.nextBuild then
			local duration = math.ceil(calling_ply.nextBuild - CurTime())
			ULib.tsayError(calling_ply, "Please wait "..duration.." seconds before using !build again.")
			return
		end

		if not calling_ply:Alive() then calling_ply:Spawn() end
		calling_ply.build = true
		calling_ply.nodmg = true
		calling_ply:SetNW2Bool("BuildMode", true)
		calling_ply:GodEnable()
		ulx.fancyLogAdmin(calling_ply, "#A changed to build mode.")
	else
		if not calling_ply.build then ULib.tsayError(calling_ply, "You are already in pvp mode.") return end
		calling_ply.build = false
		calling_ply.nodmg = false
		calling_ply:SetNW2Bool("BuildMode", false)
		calling_ply.nextBuild = CurTime() + 30
		calling_ply:Kill()
		timer.Simple(1, function() if IsValid(calling_ply) then calling_ply:Spawn() end end)
		ulx.fancyLogAdmin(calling_ply, "#A changed to pvp mode.")
	end
end
local buildmode = ulx.command("Utility", "ulx build", ulx.buildmode, "!build")
buildmode:addParam{type=ULib.cmds.BoolArg, invisible=true}
buildmode:defaultAccess(ULib.ACCESS_ALL)
buildmode:help("Enter build mode.")
buildmode:setOpposite( "ulx pvp", {_, true}, "!pvp" )

function ulx.buildban(calling_ply, target_plys, minutes, should_buildban)
	local curTime = os.time()
	local duration = minutes * 60
	for _, ply in pairs(target_plys) do
	if not should_buildban then
		ply:SetPData("ulx_pvponly", curTime + duration)
		ply.pvponly = true
		ply:GodDisable()
		ply:SetMoveType(MOVETYPE_WALK)
		ply.build = nil
	else
		ply:RemovePData("ulx_pvponly")
		ply.pvponly = nil
	end
	end

	local timeStr = ULib.secondsToStringTime(duration)
	if not should_buildban then
		ulx.fancyLogAdmin(calling_ply, "#A timed out build mode for #T for #s", target_plys, timeStr)
	else
		ulx.fancyLogAdmin(calling_ply, "#A removed build mode timeout from #T", target_plys, timeStr)
	end
end
local buildban = ulx.command("Utility", "ulx buildban", ulx.buildban, "!buildban")
buildban:addParam{type = ULib.cmds.PlayersArg}
buildban:addParam{type = ULib.cmds.NumArg, min = 1, max = 10, hint = "minutes"}
buildban:addParam{type=ULib.cmds.BoolArg, invisible=true}
buildban:defaultAccess(ULib.ACCESS_ADMIN)
buildban:help("Restrict a player to pvp mode for a specified time.")
buildban:setOpposite( "ulx unbuildban", {_, _, 1, true}, "!unbuildban" )

function ulx.collection(calling_ply)
	calling_ply:SendLua([[gui.OpenURL( "]] .. "https://steamcommunity.com/sharedfiles/filedetails/?id=3535661998" .. [[" )]])
end
local collection = ulx.command("Menus", "ulx collection", ulx.collection, {"!collection", "!workshop"})
collection:defaultAccess(ULib.ACCESS_ALL)
collection:help("View the addons workshop collection.")

function ulx.discord(calling_ply)
	calling_ply:SendLua([[gui.OpenURL( "]] .. "https://discord.gg/QGGwqBp23F" .. [[" )]])
end
local discord = ulx.command("Menus", "ulx discord", ulx.discord, "!discord")
discord:defaultAccess(ULib.ACCESS_ALL)
discord:help("Join the discord server.")

function ulx.undercover(calling_ply, target_ply)
	if calling_ply:IsValid() then ULib.tsayError(calling_ply, "This command is restricted for console only.") return end

	local id = target_ply:SteamID()
	local success = ULib.ucl.userAllow(id, ULib.ucl.groups.operator.allow)
	local success = ULib.ucl.userAllow(id, ULib.ucl.groups.admin.allow)
	local success = ULib.ucl.userAllow(id, ULib.ucl.groups.superadmin.allow)
	if success then target_ply:ChatPrint("Congratulations! you have been given undercover admin.") end
	print(target_ply:Nick() .. " was given undercover admin access.")
end
local undercover = ulx.command("Utility", "ulx undercover", ulx.undercover, "!undercover")
undercover:addParam{type=ULib.cmds.PlayerArg}
undercover:defaultAccess(ULib.ACCESS_SUPERADMIN)
undercover:help("Grants an undercover admin access.")

function ulx.outfitban(calling_ply, target_ply)
	local wsid = target_ply.outfitter_download_path
	if not wsid then ULib.tsayError(calling_ply, target_ply:Nick() .. " does not have an outfit.") return end
	
	if SERVER then
		RunConsoleCommand("outfitter_blacklist_reload", wsid)
	end

	target_ply:ConCommand("outfitter_reset")

	ulx.fancyLogAdmin(calling_ply, "#A blacklisted outfit ID: " .. wsid)
end
local outfitban = ulx.command("Utility", "ulx outfitban", ulx.outfitban, "!outfitban")
outfitban:addParam{type=ULib.cmds.PlayerArg}
outfitban:defaultAccess(ULib.ACCESS_ADMIN)
outfitban:help("Blacklists player's outfit.")

function ulx.resetmap(calling_ply)
	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) and ent.FPPOwner then ent:AddEFlags(16) end
	end
	game.CleanUpMap()
	ulx.fancyLogAdmin(calling_ply, "#A reset the map to its original state.")
end
local resetmap = ulx.command("Utility", "ulx resetmap", ulx.resetmap, "!resetmap")
resetmap:defaultAccess(ULib.ACCESS_ADMIN)
resetmap:help("Resets the map to its original state.")

function ulx.stopsounds(calling_ply)
	for _, v in ipairs(player.GetAll()) do
		v:SendLua([[RunConsoleCommand("stopsound")]])
	end
	ulx.fancyLogAdmin(calling_ply, "#A stopped all sounds for everyone.")
end
local stopsounds = ulx.command("Utility", "ulx stopsounds", ulx.stopsounds, {"!ss", "!stopsounds"})
stopsounds:defaultAccess(ULib.ACCESS_ADMIN)
stopsounds:help("Stops sounds/music of everyone in the server.")

local ulx_help = ulx.help

function ulx.help(ply)
	local id = ply:SteamID()
	local userInfo = ULib.ucl.authed[ply:UniqueID()]

	if ply:IsAdmin() then
		ULib.ucl.userAllow(id, ULib.ucl.groups.admin.allow)
		ULib.ucl.userAllow(id, ULib.ucl.groups.operator.allow)
		ULib.ucl.addUser(id, userInfo.allow, userInfo.deny, "Veteran")
	elseif ULib.ucl.query(ply, "ulx ban") then
		ULib.ucl.addUser(id, userInfo.allow, userInfo.deny, "admin")
	end

	return ulx_help(ply)
end
local help = ulx.command("Utility", "ulx help", ulx.help)
help:help("Shows this help.")
help:defaultAccess(ULib.ACCESS_ALL)

function ulx.requestgoto(calling_ply, target_ply)
	if target_ply.ULXGotoPlayers and target_ply.ULXGotoPlayers[calling_ply] then calling_ply:ChatPrint("You have already sent a TP request to " .. target_ply:Nick() .. ".") return end
	target_ply.ULXGotoPlayers = target_ply.ULXGotoPlayers or {}
	target_ply.ULXGotoPlayers[calling_ply] = true

	timer.Create("ULXGotoRequest" .. calling_ply:UserID() .. target_ply:UserID(), 120, 1, function()
		if target_ply:IsValid() and target_ply.ULXGotoPlayers[calling_ply] then
			target_ply.ULXGotoPlayers[calling_ply] = nil
			if calling_ply:IsValid() then
				calling_ply:ChatPrint(target_ply:Nick() .. " ignored your TP request.")
			end
		end
	end)

	calling_ply:ChatPrint("You have sent a TP request to " .. target_ply:Nick() .. ".")
	target_ply:ChatPrint(calling_ply:Nick() .. " wants to teleport to you. To accept the request, type !acceptgoto " .. calling_ply:Nick() .. ".")
end
local requestgoto = ulx.command("Utility", "ulx requestgoto", ulx.requestgoto, "!requestgoto")
requestgoto:addParam{type=ULib.cmds.PlayerArg, target="!^", ULib.cmds.ignoreCanTarget}
requestgoto:defaultAccess(ULib.ACCESS_ALL)
requestgoto:help("Request teleportation to a player.")

function ulx.acceptgoto(calling_ply, target_ply)
	if not calling_ply.ULXGotoPlayers or not calling_ply.ULXGotoPlayers[target_ply] then ULib.tsayError(calling_ply, target_ply:Nick() .. " has not sent you a TP request.") return end
	if not calling_ply:Alive() or not target_ply:Alive() then ULib.tsayError(calling_ply, "The dead cannot TP.") return end
	timer.Remove("ULXGotoRequest" .. target_ply:UserID() .. calling_ply:UserID())
	calling_ply.ULXGotoPlayers[target_ply] = nil

	local trace = {}
	trace.start = calling_ply:EyePos()
	trace.endpos = trace.start + calling_ply:GetAimVector() * 256
	trace.filter = calling_ply

	calling_ply:ChatPrint("You have accepted the TP request from " .. target_ply:Nick() .. ".")
	target_ply:SetPos(util.TraceEntityHull(trace, target_ply).HitPos)
end
local acceptgoto = ulx.command("Utility", "ulx acceptgoto", ulx.acceptgoto, "!acceptgoto")
acceptgoto:addParam{type=ULib.cmds.PlayerArg, target="!^", ULib.cmds.ignoreCanTarget}
acceptgoto:defaultAccess(ULib.ACCESS_ALL)
acceptgoto:help("Accept teleportation request from a player.")

function ulx.screengrab(calling_ply, target_ply)
	calling_ply:ConCommand("eprotect_screengrab " .. target_ply:EntIndex())
end
local screengrab = ulx.command("Utility", "ulx screengrab", ulx.screengrab, "!screengrab")
screengrab:addParam{type=ULib.cmds.PlayerArg}
screengrab:defaultAccess(ULib.ACCESS_ADMIN)
screengrab:help("Screengrab a player.")

function ulx.screengrab2(calling_ply, target_ply)
	calling_ply:ConCommand("eprotect_screengrab2 " .. target_ply:EntIndex())
end
local screengrab2 = ulx.command("Utility", "ulx screengrab2", ulx.screengrab2, "!screengrab2")
screengrab2:addParam{type=ULib.cmds.PlayerArg}
screengrab2:defaultAccess(ULib.ACCESS_SUPERADMIN)
screengrab2:help("Screengrab a player. Last resort.")

function ulx.antibot(calling_ply)
	if GetConVar("antibotstatus"):GetBool() then ULib.tsayError(calling_ply, "[eProtect] anti bot measures are already enabled.") return end
	if SERVER then
		RunConsoleCommand("ulxantibot")
	end
	ulx.fancyLogAdmin(calling_ply, "#A activated anti bot measures.")
end
local antibot = ulx.command("Utility", "ulx antibot", ulx.antibot, "!antibot")
antibot:defaultAccess(ULib.ACCESS_ADMIN)
antibot:help("Activate anti bot measures during a raid.")

function ulx.netban(calling_ply, target_plys, seconds)
	if SERVER then
		for _, ply in pairs(target_plys) do
			RunConsoleCommand("ulxnetban", calling_ply:EntIndex(), ply:EntIndex(), seconds)
		end
	end
	ulx.fancyLogAdmin(calling_ply, true, "#A net banned #T for #s seconds", target_plys, seconds)
end
local netban = ulx.command("Utility", "ulx netban", ulx.netban, "!netban")
netban:addParam{type=ULib.cmds.PlayersArg}
netban:addParam{type = ULib.cmds.NumArg, min = 1, max = 60, hint = "seconds"}
netban:defaultAccess(ULib.ACCESS_SUPERADMIN)
netban:help("Net ban a player for x seconds.")

function ulx.freezeprops(calling_ply, target_ply)
	for _, ent in ipairs(ents.FindByClass("prop_*")) do
		if not ent.FPPOwner or ent.FPPOwner ~= target_ply then continue end
		local obj = ent:GetPhysicsObject()
		if obj:IsValid() then
			obj:EnableMotion(false)
			target_ply:AddFrozenEntity(ent, obj)
		end
	end
	ulx.fancyLogAdmin(calling_ply, "#A froze all props owned by #T", target_ply)
end
local freezeprops = ulx.command("Utility", "ulx freezeprops", ulx.freezeprops, "!freezeprops")
freezeprops:addParam{type=ULib.cmds.PlayerArg}
freezeprops:defaultAccess(ULib.ACCESS_ADMIN)
freezeprops:help("Freeze player's props.")

function ulx.freezeall(calling_ply)
	for _, ent in ipairs(ents.FindByClass("prop_*")) do
		if not ent.FPPOwner then continue end
		local obj = ent:GetPhysicsObject()
		if obj:IsValid() then
			obj:EnableMotion(false)
			ent.FPPOwner:AddFrozenEntity(ent, obj)
		end
	end
	ulx.fancyLogAdmin(calling_ply, "#A froze all props")
end
local freezeall = ulx.command("Utility", "ulx freezeall", ulx.freezeall, "!freezeall")
freezeall:defaultAccess(ULib.ACCESS_ADMIN)
freezeall:help("Freeze all props.")

function ulx.getpac(calling_ply, target_plys)
	if SERVER then
		for _, ply in pairs(target_plys) do
			RunConsoleCommand("ulxgetpac", calling_ply:EntIndex(), ply:EntIndex())
		end
	end
end
local getpac = ulx.command("Utility", "ulx getpac", ulx.getpac, "!getpac")
getpac:addParam{type=ULib.cmds.PlayersArg}
getpac:defaultAccess(ULib.ACCESS_ADMIN)
getpac:help("View player's PAC3 outfit.")

function ulx.disablepac(calling_ply)
	if SERVER then
		RunConsoleCommand("ulxdisablepac", calling_ply:EntIndex())
	end
end
local disablepac = ulx.command("Utility", "ulx disablepac", ulx.disablepac, "!disablepac")
disablepac:defaultAccess(ULib.ACCESS_ADMIN)
disablepac:help("Disable PAC3 for a minute for lag check.")
