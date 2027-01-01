-- oink.industries
-- lua source: addons/lp_blueatm/lua/batm_scenes/transfer.lua
--[[-------------------------------------------------------------------------
Draws the last 20 transactions of an account
---------------------------------------------------------------------------]]

surface.CreateFont( "batm_transfer_large", {
	font = "Roboto",
	extended = false,
	size = 35,
	weight = 300,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

surface.CreateFont( "batm_transfer_med", {
	font = "Coolvetica",
	extended = false,
	size = 32,
	weight = 300,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )


surface.CreateFont( "batm_transfer_small", {
	font = "Coolvetica",
	extended = false,
	size = 30,
	weight = 300,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

local scene = {}
scene.page = 1
local ScrW = 1024 
local ScrH = 676
--Called when the scene is loaded
function scene.Load(ent)
	scene.page = 1 --Reset page
	scene.maxpage = math.ceil(player.GetCount() / 10)

	scene.SetUpButton(ent)
end

--This is used so that when the user changes page we can clear the buttons and re-create them
function scene.SetUpButton(ent)
	ent:ClearButtons()

	--Offline user button
	ent:AddButton(ScrW/2 - 100, 585, 200, 50,
		function() --On pressed
			-- Liberty Paris : virements uniquement vers un joueur connecté
			chat.AddText(Color(120, 170, 255), "[Banque] ", color_white, BATM.Lang["[ATM] Transfers only to a connected player."])
		end
	)

	--Previous buttons
	ent:AddButton(ScrW/2 - 350, 585, 150, 50, 
		function() --On Pressed
			if scene.page > 1 then
				scene.page = scene.page - 1
				scene.SetUpButton(ent) --setup buttons
			end
		end
	)

	--Next buttons
	ent:AddButton(ScrW/2 + 350 - 150, 585, 150, 50,
		function() --On Pressed
			if scene.page < scene.maxpage  then
				scene.page = scene.page + 1
				scene.SetUpButton(ent) --setup buttons
			end
		end
	)

	--back button
	ent:AddButton(35, 135, 64, 64, 
		function() --On pressed
			if BATM.SelectedAccount == "personal" then
				ent:SetScene("personalaccount")
			end
		end
	)

	--Now add the buttons for the acctualy rows
	local yOffset = 135
	local players = player.GetAll()
	--Show previous history
	for i = 1 , 10 do
		local index = ((scene.page -1) * 10) + i

		--Skip if no history exists
		if players[index] == nil then continue end
 
		--Add the button
		ent:AddButton(ScrW/2 - 350, yOffset, 700, 40, function()
			BATM.Scenes["transfer_amount"].targetPlayer = players[index]
			BATM.Scenes["transfer_amount"].targetPlayerName = BATM.NomVisible(players[index])
			ent:SetScene("transfer_amount")
		end)

		--add to offset
		yOffset = yOffset + 45
	end 
end

local back = Material("bluesatm/back.png", "noclamp smooth")

--Draw code
function scene.Draw(ent, ScrW, ScrH)

	local account = BATM.GetActiveAccount()
	if account == nil then return end --This should not happen but just incase

	scene.maxpage = math.ceil(player.GetCount() / 10)
	if scene.page > scene.maxpage then scene.page = scene.maxpage end --Dont allow pages that dont exist

	--Draw the background
	BATM.Scenes["background"].Draw(ent, ScrW, ScrH)

	--Draw back button
	surface.SetDrawColor(Color(255,255,255,100))
	surface.SetMaterial(back)
	surface.DrawTexturedRect(35, 135, 64, 64)

	local yOffset = 135
	local players = player.GetAll()
	--Show previous history
	for i = 1 , 10 do
		local index = ((scene.page -1) * 10) + i

		--Skip if no history exists
		if players[index] == nil then continue end

		--draw a transaction
		local color = Color(19, 30, 54)
		if i%2 == 0 then
			color = Color(38,55,83)
		end
		draw.RoundedBox(0,ScrW/2 - 350, yOffset, 700, 40, color)

		draw.SimpleText(BATM.NomVisible(players[index]), "batm_transfer_large",ScrW/2 - 350 + 10, yOffset + 20, Color(255,255,255, 230), 0, 1)
		-- Liberty Paris : pas de SteamID affiché

		--add to offset
		yOffset = yOffset + 45
	end 

	--Draw next and previous buttons
	if scene.page > 1 then 
		draw.RoundedBox(0, ScrW/2 - 350, 585, 150, 50,Color(19, 30, 54))
		draw.SimpleText(BATM.Lang["Previous"], "batm_transfer_med",ScrW/2 - 350 + 75, 585 + 25, Color(243,239,227,255), 1, 1)
	else
		draw.RoundedBox(0, ScrW/2 - 350, 585, 150, 50,Color(19, 30, 54, 80))
		draw.SimpleText(BATM.Lang["Previous"], "batm_history_med",ScrW/2 - 350 + 75, 585 + 25, Color(255,255,255,30), 1, 1)
	end

	if scene.page < scene.maxpage then 
		draw.RoundedBox(0, ScrW/2 + 350 - 150, 585, 150, 50,Color(19, 30, 54))
		draw.SimpleText(BATM.Lang["Next"], "batm_history_med",ScrW/2 + 350 - 75, 585 + 25, Color(243,239,227,255), 1, 1)
	else
		draw.RoundedBox(0, ScrW/2 + 350 - 150, 585, 150, 50,Color(19, 30, 54, 80))
		draw.SimpleText(BATM.Lang["Next"], "batm_history_med",ScrW/2 + 350 - 75, 585 + 25, Color(255,255,255,30), 1, 1)
	end

	draw.RoundedBox(0, ScrW/2 - 100, 585, 200, 50,Color(19, 30, 54, 94))
	draw.SimpleText(BATM.Lang["Offline User"], "batm_history_med",ScrW/2, 585 + 25, Color(243,239,227,255), 1, 1)
	--Draw the cursor
	BATM.Scenes["cursor"].Draw(ent, ScrW, ScrH)

end

--Think code (dt = FrameTime())
function scene.Think(ent, dt)

end

--Called when the scene is unloaded
function scene.Unload(ent, newSceneName)

end

--Register the scene
BATM.RegisterScene(scene, "transfer")

