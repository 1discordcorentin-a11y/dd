-- oink.industries
-- lua source: lua/ulx/cl_lib.lua
ulx.common_kick_reasons = ulx.common_kick_reasons or {}
function ulx.populateKickReasons(reasons)
	table.Empty(ulx.common_kick_reasons)
	table.Merge(ulx.common_kick_reasons, reasons)
end

ulx.maps = ulx.maps or {}
function ulx.populateClMaps(maps)
	table.Empty(ulx.maps)
	table.Merge(ulx.maps, maps)
end

ulx.gamemodes = ulx.gamemodes or {}
function ulx.populateClGamemodes(gamemodes)
	table.Empty(ulx.gamemodes)
	table.Merge(ulx.gamemodes, gamemodes)
end

ulx.votemaps = ulx.votemaps or {}
function ulx.populateClVotemaps(votemaps)
	table.Empty(ulx.votemaps)
	table.Merge(ulx.votemaps, votemaps)
end

function ulx.soundComplete(ply, args)
	local targs = string.Trim(args)
	local soundList = {}

	local relpath = targs:GetPathFromFilename()
	local sounds = file.Find("sound/" .. relpath .. "*", "GAME")
	for _, sound in ipairs(sounds) do
		if targs:len() == 0 or (relpath .. sound):sub(1, targs:len()) == targs then
			table.insert(soundList, relpath .. sound)
		end
	end

	return soundList
end

function ulx.blindUser(bool, amt)
	if bool then
		local function blind()
			draw.RoundedBox(0, 0, 0, ScrW(), ScrH(), Color(255, 255, 255, amt))
		end
		hook.Add("HUDPaint", "ulx_blind", blind)
	else
		hook.Remove("HUDPaint", "ulx_blind")
	end
end



net.Receive("ulx_blind", function(ln)
	local bool = net.ReadBool()
	local amt = net.ReadInt(16)
	ulx.blindUser(bool, amt)
end)

local curVote
local curHook

local function DrawMapVoteProgress()
	if not curHook then return end

	local VoteMapInProgress = GetConVarNumber("ulx_VoteMapInProgress")
	local VoteMapVotes = GetConVarNumber("ulx_VoteMapVotes")
	local VoteMapVoters = GetConVarNumber("ulx_VoteMapVoters")
	local successRate = GetConVarNumber("ulx_votemapSuccessratio") * 100
	local identifier = curHook

	if GetConVarNumber("ulx_VoteMapInProgress") == 0 then timer.Simple(3, function() hook.Remove("HUDPaint", identifier) end) end

	local percentage = VoteMapVoters > 0 and math.floor((VoteMapVotes / VoteMapVoters) * 100) or 0
	local success = percentage >= successRate
	local status = success and "Success" or "Fail"
	local color = success and Color(0, 255, 0) or Color(255, 0, 0)

	local text1 = "Your vote matters."
	local text2 = string.format("Votes: %d/%d (%.0f%%) | Status: ", VoteMapVotes, VoteMapVoters, percentage)
	local text3 = status

	surface.SetFont("CustomChatEntry")

	local w2 = surface.GetTextSize(text2)
	local w3 = surface.GetTextSize(text3) + 10
	local width = math.max(math.max(w2, w2 + w3), 220)

	draw.RoundedBox(8, 8, ScrH()*0.01 - 5, width, 55, Color(0, 0, 0, 180))

	draw.DrawText(text1, "CustomChatEntry", 10, ScrH()*0.01, Color(255, 255, 255), TEXT_ALIGN_LEFT)
	draw.DrawText("\n" .. text2, "CustomChatEntry", 10, ScrH()*0.01, Color(255, 255, 255), TEXT_ALIGN_LEFT)
	draw.DrawText("\n" .. text3, "CustomChatEntry", 10 + surface.GetTextSize(text2), ScrH()*0.01, color, TEXT_ALIGN_LEFT)
end

local function optionsDraw()
	if not curVote then return end

	local title = curVote.title
	local options = curVote.options
	local endtime = curVote.endtime
	local map = string.match(title, "Change map to (.+)%?")
	local funny = options[2] and options[2]:find("_") and ULib.fileExists("maps/thumb/" .. options[1] .. ".png") and ULib.fileExists("maps/thumb/" .. options[2] .. ".png")

	if CurTime() > endtime then return end -- Expired
	
	surface.SetFont("Default")
	local w, h = surface.GetTextSize(title)
	w = math.max(200, w)
	local totalh = h * 12 + 20
	if funny then totalh = totalh + 165 end
	draw.RoundedBox(8, 10, ScrH()*0.4 - 10, w + 20, totalh, Color(111, 124, 138, 200))

	optiontxt = ""
	
	if funny then
	
	for i=1, 2 do
		if options[i] and options[i] ~= "" then
			optiontxt = optiontxt .. math.modf(i, 10) .. ". " .. options[i]
		end
		optiontxt = optiontxt .. "\n\n\n\n\n\n\n\n\n\n\n\n"
	end
	draw.DrawText(title .. "\n\n" .. optiontxt, "Default", 20, ScrH()*0.4, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT)

	surface.SetMaterial(Material("maps/thumb/" .. options[1] .. ".png"))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(30, ScrH()*0.4 + 40, 128, 128)
	
	surface.SetMaterial(Material("maps/thumb/" .. options[2] .. ".png"))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(30, ScrH()*0.4 + 185, 128, 128)

	else

	for i=1, 10 do
		if options[i] and options[i] ~= "" then
			optiontxt = optiontxt .. math.modf(i, 10) .. ". " .. options[i]
		end
		optiontxt = optiontxt .. "\n"
	end
	draw.DrawText(title .. "\n\n" .. optiontxt, "Default", 20, ScrH()*0.4, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT)

	end

	if map then

	if (ULib.fileExists("maps/thumb/" .. map .. ".png")) then
		surface.SetMaterial(Material("maps/thumb/" .. map .. ".png"))
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(60, ScrH()*0.4 + 20, 128, 128)
	end

	end

end


net.Receive("ulx_vote", function(ln)
	local title = net.ReadString()
	local timeout = net.ReadInt(16)
	local options = net.ReadTable()

	local function callback(id)
		if id == 0 then id = 10 end

		if not options[id] then
			return -- Returning nil will keep our hook
		end

		RunConsoleCommand("ulx_vote", id)
		curVote = nil
		return true -- Let it know we're done here
	end
	LocalPlayer():AddPlayerOption(title, timeout, callback, optionsDraw)

	curVote = {title=title, options=options, endtime=CurTime()+timeout}
	
	if string.match(title, "Change map to (.+)%?") then 
	curHook = "ULXVoteProgress_" .. CurTime() 
	hook.Add("HUDPaint", curHook, DrawMapVoteProgress) 
	end
	
end)

-- Any language stuff for ULX should go here...

language.Add("Undone_ulx_ent", "Undone ulx ent command")

