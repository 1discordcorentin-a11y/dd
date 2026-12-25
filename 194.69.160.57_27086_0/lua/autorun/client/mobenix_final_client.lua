-- oink.industries
-- lua source: lua/autorun/client/mobenix_final_client.lua
--[[
made by:
 ____ _______                    _
|  __|__   __|_  _ __   ____  __| |
 \ \	| |/ _ \| '_ \ / __ )/ _` |
 _\ \   | | (_) | | | | (__ | (_| |
|____|  |_|\___/|_| |_|\__,_)\__,_|
edited by Stik
]]

if game.GetMap() ~= "gm_mobenix_v3_final" then return end

Mobenix = Mobenix or {}
local trainpos = Vector(-9405, -2027, 10407)
local start = Vector(-9405, -2027, 10407)

local playerpos = {}
local playername = {}
local select = select
local math_ceil = math.ceil
local utrain = CreateClientConVar("mobenix_train_updaterate_cl", "0.05", true, false, "Client train update rate for the minimap.", 0.05)
local uplayer = CreateClientConVar("mobenix_player_updaterate", "0.05", true, false, "Player update rate for the minimap.", 0.05)
local drawtrain = CreateClientConVar("mobenix_show_train", "1", true, false, "Renders the train on the minimap.")
local drawplayer = CreateClientConVar("mobenix_show_players", "1", true, false, "Render players on the minimap.")
local maxdist = CreateClientConVar("mobenix_display_distance", "150", true, false, "Maximum distance from the minimap before it stops rendering.")

Mobenix.GetMap = game.GetMap

function Mobenix.UpdateTrain()
	local pos = GetGlobal2Vector("MobenixTrain")

	if not pos:IsEqualTol(vector_origin, 0.5) then
		trainpos = pos
		trainpos.z = 0
		trainpos:Div(190)
		trainpos:Add(start)
	end
end

function Mobenix.UpdatePlayer()
	table.Empty(playerpos)
	table.Empty(playername)

	for k,v in ipairs(player.GetAll()) do
		playername[k] = v:Nick()
		local pos = v:GetPos()
		pos.z = 0
		pos:Div(190)
		pos:Add(start)
		playerpos[k] = pos
	end
end

function Mobenix.HUD()
	local dist = maxdist:GetFloat()
	if (start - LocalPlayer():GetPos()):LengthSqr() < (dist * dist) then
		surface.SetFont("BudgetLabel")
		if (drawtrain:GetBool() == true) then
			local tpos = trainpos:ToScreen()
			local h = select(2, surface.GetTextSize("o <- Train"))
			surface.SetTextPos(math_ceil(tpos.x), math_ceil(tpos.y - h / 2))
			surface.SetTextColor(255, 0, 0, 255)
			surface.DrawText("o <- Train")
		end

		if drawplayer:GetBool() then
			for k, v in ipairs(playerpos) do
				local ppos = v:ToScreen()
				local text = "o <- " .. playername[k]
				local h = select(2, surface.GetTextSize(text))
				surface.SetTextPos(math_ceil(ppos.x), math_ceil(ppos.y - h / 2))
				surface.SetTextColor(0, 255, 0, 255)
				surface.DrawText(text)
			end
		end
	end
end

function Mobenix.Init()
	-- Hook up the HUD so we can see the train/players
		hook.Add("HUDPaint", "Mobenix HUD", Mobenix.HUD)
		timer.Create("mobenix_utrain", utrain:GetFloat(), 0, Mobenix.UpdateTrain)
		timer.Create("mobenix_uplayer", uplayer:GetFloat(), 0, Mobenix.UpdatePlayer)
		-- You happy Redox? Next time, don't just decompile this stuff and post it publicly
		cvars.AddChangeCallback("mobenix_train_updaterate_cl", function(_, o, newvar)
			timer.Adjust("mobenix_utrain", newvar)
		end)

		cvars.AddChangeCallback("mobenix_player_updaterate", function(_, o, newvar)
			timer.Adjust("mobenix_uplayer", newvar)
		end)
end

hook.Add("Initialize", "MobenixInitialize", Mobenix.Init)
concommand.Add("mobenix_reloadminimap",Mobenix.Init,nil,"Reloads the minimap initialization script.")
