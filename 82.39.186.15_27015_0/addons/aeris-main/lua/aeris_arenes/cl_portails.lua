-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_portails.lua
local DRAW_RANGE = 1400
local ZONE_INTERVAL = 0.25

timer.Create("aeris/arenes/current-zone", ZONE_INTERVAL, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) or game.GetMap() ~= AerisArenes.MAP then return end

	AerisArenes.CurrentZone = AerisArenes.ZoneAt(ply:GetPos())
end)

local function styleOf(portal)
	if portal.kind == "game" then return AerisArenes.GAMES[portal.game], "Commencer l'épreuve" end
	if portal.kind == "travel" then
		local travel = AerisArenes.TRAVELS[portal.to]

		return travel, travel.action
	end
	if portal.kind == "stadium" then return AerisArenes.STADIUM, "Entrer" end

	return AerisArenes.EXIT, "Repartir"
end

hook.Add("PostDrawTranslucentRenderables", "aeris/arenes/draw-portals", function(depth, skybox)
	if depth or skybox or not AerisArenes.CanDraw() then return end

	local eyePos = EyePos()
	for _, portal in pairs(AerisArenes.PORTALS) do
		local style, action = styleOf(portal)
		local board = {pos = portal.pos, style = style, action = action, spins = portal.kind == "travel"}
		AerisArenes.DrawBoard(board, DRAW_RANGE, eyePos)
	end
end)

net.Receive("aeris/arenes/choice", function()
	local name = net.ReadString()

	local function choose(trial)
		net.Start("aeris/arenes/choose")
		net.WriteString(name)
		net.WriteBool(trial)
		net.SendToServer()
	end

	Aeris.Modals:CreateModal({
		title = AerisArenes.GAMES[name].label,
		content = "Épreuve déjà réussie : que souhaites-tu faire ?",
		type = "two-choices",
		confirm = "Entrer dans l'arène",
		callback = function() choose(false) end,
		second_choice_text = "Refaire l'épreuve",
		second_choice_callback = function() choose(true) end,
	})
end)

