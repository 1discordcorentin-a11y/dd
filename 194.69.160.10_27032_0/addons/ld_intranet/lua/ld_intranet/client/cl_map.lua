-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_map.lua
local I, N = LD_Intranet, LDNet
local C, S = N.C, N.S
local channel = "ld_intranet_map"
local points, byId, squads = {}, {}, {}
local pointsVersion
local liftLinks, liftDraft, linkingUntil = {}, nil, 0
local mapToolFrame, mapToolMap, mapToolPendingUntil = nil, nil, 0
local agents, agentsById, agentRoster = {}, {}, {}
local agentsUntil = 0
local squadColors = {[0] = C.muted}

-- Couleur stable d'une escouade (id numérique), partagée par le plan et la liste.
local function squadColor(id)
	if not squadColors[id] then squadColors[id] = HSVToColor((id * 137.508) % 360, 0.58, 0.96) end
	return squadColors[id]
end
local page, target, busyUntil
local routeChannel = "ld_intranet_map_route"
local traceChannel = "ld_intranet_map_trace"
local route, step, instruction, retryAt, checkedAt
local turn, nextMeters, remainingMeters, routeLengths
local heading
local reached, reachedUntil
local deviationSince
local transfer
local serial = 0
local nextRequest = 0
local routeRequestedFrom

-- Envoie uniquement l'intention ; les positions sont relevées côté serveur.
local function request(op, id, value, palette)
	net.Start(channel)
	net.WriteString(op)
	if op == "read" or op == "read_security" then
		if pointsVersion then net.WriteString(pointsVersion) end
	else
		net.WriteUInt(id or 0, 32)
	end
	if op == "rally" or op == "link" or op == "unlink" or op == "delete_lift" then net.WriteUInt(value, 32)
	elseif value then net.WriteString(value) end
	if palette then net.WriteString(palette) end
	net.SendToServer()
end

-- Ouvre le menu des catégories. L’option « Toutes » est réservée au filtre.
-- @param anchor Panel  @param selected string  @param onSelect function  @param includeAll boolean?
local function openPaletteMenu(anchor, selected, onSelect, includeAll)
	local menu = DermaMenu()
	menu:SetMinimumWidth(math.max(S(192), anchor:GetWide()))
	menu.Paint = function(_, w, h) draw.RoundedBox(S(4), 0, 0, w, h, C.panel) end
	menu.Think = function(self) if not IsValid(anchor) then self:Remove() end end
	local function addOption(key, label, color)
		local option = menu:AddOption(label, function() if IsValid(anchor) then onSelect(key) end end)
		option:SetFont("LDN.Small")
		option:SetTextColor(C.text)
		option:SetTextInset(color and S(30) or S(10), 0)
		option.Paint = function(self, w, h)
			if self:IsHovered() or key == selected then draw.RoundedBox(S(4), 0, 0, w, h, C.card) end
			if color then draw.RoundedBox(S(2), S(10), (h - S(12)) * 0.5, S(12), S(12), color) end
		end
	end
	if includeAll then addOption("all", "Toutes les catégories") end
	for _, key in ipairs(I.MapPointPaletteOrder) do
		local preset = I.MapPointPalette[key]
		addOption(key, preset.label, preset.color or C.tealBright)
	end
	local x, y = anchor:LocalToScreen(0, anchor:GetTall())
	menu:Open(x, y, true, anchor)
end

-- Ajoute le choix d’une couleur prédéfinie à un formulaire d’édition.
-- @param ui table  @param parent Panel  @param current string?  @param onChange function?  @return Panel
local function palettePicker(ui, parent, current, onChange)
	local presets = I.MapPointPalette
	local picker = ui.Button(parent, "", "secondary", function(btn)
		openPaletteMenu(btn, btn._palette, function(key)
			if onChange then return onChange(key) end
			btn._palette = key
			btn._label = "Couleur du lieu · " .. presets[key].label
		end)
	end)
	picker._palette = presets[current] and current or "default"
	picker._label = "Couleur du lieu · " .. presets[picker._palette].label
	picker:Dock(TOP)
	return picker
end

-- Invalide aussi les réponses encore en transit.
local function stop()
	target, route, instruction, heading = nil, nil, nil, nil
	turn, nextMeters, remainingMeters, routeLengths = nil, nil, nil, nil
	deviationSince = nil
	transfer = nil
	routeRequestedFrom = nil
	serial = (serial + 1) % 65536
	if IsValid(page) then page.Refresh() end
end

-- Demande le trajet depuis la position réelle du joueur, aussi après un détour.
local function recalculate()
	route, heading = nil, nil
	turn, nextMeters, remainingMeters = nil, nil, nil
	deviationSince = nil
	transfer = nil
	instruction = "Calcul de l’itinéraire…"
	if RealTime() < nextRequest then
		retryAt = nextRequest
		routeRequestedFrom = nil
		return
	end
	nextRequest = RealTime() + 1
	retryAt = RealTime() + 45
	routeRequestedFrom = LocalPlayer():GetPos()
	serial = (serial + 1) % 65536
	net.Start(routeChannel)
	net.WriteUInt(target.id, 32)
	net.WriteUInt(serial, 16)
	net.SendToServer()
end

local function guide(point)
	stop()
	target, checkedAt = point, 0
	reached = nil
	recalculate()
	if IsValid(page) then page.Refresh() end
end

net.Receive(routeChannel, function()
	if net.ReadUInt(16) ~= serial or not target then return end
	local count = net.ReadUInt(11)
	if count < 2 then
		instruction = "Aucun itinéraire piéton trouvé"
		retryAt = RealTime() + 15
		return
	end
	route, step = {}, 2
	for i = 1, count do route[i] = net.ReadVector() end
	routeLengths = {[count] = 0}
	for i = count-1, 2, -1 do
		routeLengths[i] = routeLengths[i+1] + route[i]:Distance(route[i+1])
	end
	if net.ReadBool() then transfer = {arrival = net.ReadVector(), label = net.ReadString()} end
	retryAt = RealTime() + 2
end)

-- Vérifie le prochain passage à hauteur de marche, même si le lieu est derrière une cloison.
local function clearPassage(ply, pos, dest)
	return I.IsMapPassageClear(ply, pos, dest, true)
end

-- Cherche un passage centré ou légèrement décalé à proximité d’un point intermédiaire.
-- @param ply Player  @param pos Vector  @param index number  @return Vector|nil
local function aimForRouteStep(ply, pos, index)
	local dest = route[index]
	if clearPassage(ply, pos, dest) then return dest end
	if index == #route or pos:DistToSqr(dest) > 112^2 or math.abs(dest.z - pos.z) > 32 then return end
	if I.IsMapPassageClear(ply, pos, dest, true, true) then return dest end

	local delta = dest - route[index - 1]
	local side = Vector(-delta.y, delta.x, 0)
	if side:LengthSqr() < 1 then return end
	side:Normalize()
	for direction = -1, 1, 2 do
		local candidate = dest + side * (direction * 12)
		if clearPassage(ply, pos, candidate) then return candidate end
	end
end

-- Affiche une mesure ponctuelle du passage que le GPS essaie de suivre.
concommand.Add("aros_map_trace", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not target then
		print("[AROS GPS] Choisissez une destination et lancez le guidage.")
		return
	end
	local pos = ply:GetPos()
	local status = (instruction or "-"):gsub("[^ -~]", "?")
	print(string.format("[AROS GPS client] %s | requete=%d lieu=%d | position=%s | %s",
		game.GetMap(), serial, target.id, tostring(pos), status))
	if route then
		local offset = util.DistanceToLine(route[step - 1], route[step], pos)
		print(string.format("[AROS GPS client] point=%d/%d ecart=%.1f blocage=%.1fs",
			step, #route, offset, deviationSince and RealTime() - deviationSince or 0))
		for index = step, math.min(step + 1, #route) do
			local dest = route[index]
			local _, hit = clearPassage(ply, pos, dest)
			local aim = aimForRouteStep(ply, pos, index)
			print(string.format("[AROS GPS client] point %d %s | %s | visee=%s",
				index, tostring(dest), I.DescribeMapTrace(hit), aim and tostring(aim) or "aucune"))
		end
	end
	if not I.CanManageMapLocations(ply) or util.NetworkStringToID(traceChannel) == 0 then return end
	net.Start(traceChannel)
	net.WriteUInt(serial, 16)
	net.WriteUInt(route and step or 0, 11)
	net.SendToServer()
end)

-- Regarde environ trois mètres en avant sur le parcours, indépendamment du nombre de points.
local function lookAhead(closest)
	local a, remaining = closest, 120
	for i = step, #route do
		local b = route[i]
		local span = a:Distance(b)
		if span >= remaining then return LerpVector(remaining/span, a, b) end
		a, remaining = b, remaining - span
	end
	return a
end

-- Recherche à proximité, dans l'ordre du trajet, pour rattraper les points dépassés.
local function rejoinRoute(ply, pos, bestDistance, currentClear)
	local bestStep, explored = nil, 0
	local limit = currentClear and math.min(bestDistance - 20, 160) or 160
	for i = step + 1, math.min(#route, step + 8) do
		local a, b = route[i-1], route[i]
		if explored > 640 then break end
		explored = explored + a:Distance(b)
		local distance, closest = util.DistanceToLine(a, b, pos)
		if distance < limit and math.abs(closest.z - pos.z) <= 56
			and clearPassage(ply, pos, closest) and clearPassage(ply, pos, b) then
			bestStep, limit = i, distance
		end
	end
	return bestStep
end

hook.Add("Think", "LD_Intranet.MapGuidance", function()
	if not target then return end
	local now = RealTime()
	if now < checkedAt then return end
	checkedAt = now + 0.1
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not I.IsModuleEnabled("map") or not ply:Alive() then stop() return end
	local pos = ply:GetPos()
	local moved = not routeRequestedFrom or pos:DistToSqr(routeRequestedFrom) >= 96^2
	if not route then
		if now >= retryAt and moved then recalculate() end
		return
	end
	if transfer then
		if pos:DistToSqr(transfer.arrival) <= 64^2 then
			recalculate()
			return
		end
		local boarding = route[#route]
		if pos:DistToSqr(boarding) <= 64^2 and clearPassage(ply, pos, boarding) then
			step, heading = #route, nil
			turn, nextMeters, remainingMeters = nil, nil, nil
			deviationSince = nil
			instruction = "Prendre l’ascenseur"
			return
		end
	end
	local passage
	while step < #route and pos:DistToSqr(route[step]) < 52^2 do
		local nextPassage = aimForRouteStep(ply, pos, step + 1)
		if not nextPassage then break end
		step, passage = step + 1, nextPassage
	end
	local dest = route[step]
	passage = passage or aimForRouteStep(ply, pos, step)
	local offset, closest = util.DistanceToLine(route[step-1], dest, pos)
	local joined
	if not passage or offset > 20 then joined = rejoinRoute(ply, pos, offset, passage ~= nil) end
	if joined then
		step = joined
		dest = route[step]
		offset, closest = util.DistanceToLine(route[step-1], dest, pos)
		passage = dest
	end
	local delta = dest - pos
	if step < #route and passage == dest and delta:LengthSqr() < 12^2 then passage = nil end
	if not transfer and step == #route and delta:Length() < 36 and passage then
		reached, reachedUntil = target.name, now + 4
		stop()
		if I.IsOpen() then N.Toast("Destination atteinte.", "ok") end
		return
	end
	local offRoute = offset > 192 or math.abs(closest.z - pos.z) > 72
	if not passage or offRoute then
		deviationSince = deviationSince or now
		local elapsed = now - deviationSince
		-- Une collision brève au seuil ne coupe pas la direction déjà affichée.
		if not offRoute and elapsed < 1.25 then return end
		heading = nil
		turn, nextMeters, remainingMeters = nil, nil, nil
		if elapsed >= 0.7 then
			instruction = passage and "Hors itinéraire" or "Passage obstrué"
			if now >= retryAt and moved then recalculate() end
		end
		return
	end
	deviationSince = nil
	local aim = (passage == dest and lookAhead(closest) or passage) - pos
	if aim:Length2DSqr() < 12^2 then aim = delta end
	if aim:Length2DSqr() >= 12^2 then
		local desired = aim:Angle().y
		heading = heading and math.ApproachAngle(heading, desired, 32) or desired
	end
	local angle = heading and math.AngleDifference(heading, ply:EyeAngles().y) or 0
	local direction = math.abs(angle) < 15 and "Devant" or (angle > 0 and "À gauche" or "À droite")
	if math.abs(angle) > 155 then direction = "Derrière" end
	local passageLabel = step == #route and (transfer and "Ascenseur" or "Arrivée") or "Prochain passage"
	if math.abs(delta.z) > 56 then
		direction = direction .. (delta.z > 0 and " · Monter" or " · Descendre")
	end
	turn = heading and angle
	nextMeters = math.ceil(delta:Length() * 0.0254)
	remainingMeters = math.ceil((delta:Length() + routeLengths[step]) * 0.0254)
	instruction = passageLabel .. " · " .. direction
end)

hook.Remove("PostDrawTranslucentRenderables", "LD_Intranet.MapHologram")

hook.Add("HUDPaint", "LD_Intranet.MapWaypoint", function()
	local arrived = not target and reached and RealTime() < reachedUntil
	if not (target or arrived) or I.IsOpen() then return end
	local accent = arrived and C.ok or ((turn or transfer) and C.tealBright or C.warn)
	local w, h, pad = S(326), S(68), S(12)
	local x, y, cut = (ScrW()-w)/2, 0, S(14)
	draw.NoTexture()
	surface.SetDrawColor(C.inset)
	surface.DrawPoly({
		{x=x,y=0}, {x=x+w,y=0}, {x=x+w,y=h-cut},
		{x=x+w-cut,y=h}, {x=x+cut,y=h}, {x=x,y=h-cut},
	})
	surface.SetDrawColor(C.border)
	surface.DrawLine(x,0,x,h-cut)
	surface.DrawLine(x,h-cut,x+cut,h)
	surface.DrawLine(x+cut,h,x+w-cut,h)
	surface.DrawLine(x+w-cut,h,x+w,h-cut)
	surface.DrawLine(x+w,h-cut,x+w,0)
	local cx, cy = x+S(36), y+h/2
	draw.RoundedBox(S(22), cx-S(22), cy-S(22), S(44), S(44), C.card)
	if turn then
		local angle = math.rad(turn)
		local dx,dy = -math.sin(angle),-math.cos(angle)
		local tip, foot, side = S(14), S(8), S(8)
		draw.NoTexture()
		surface.SetDrawColor(accent)
		surface.DrawPoly({
			{x=cx+dx*tip, y=cy+dy*tip},
			{x=cx-dx*foot-dy*side, y=cy-dy*foot+dx*side},
			{x=cx-dx*foot+dy*side, y=cy-dy*foot-dx*side},
		})
	else
		draw.SimpleText(arrived and "✓" or "•", "LDN.Headline", cx, cy, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local tx = x+S(70)
	draw.SimpleText(N.Truncate(target and target.name or reached, "LDN.Subhead", w-S(84)),
		"LDN.Subhead", tx, y+S(11), C.text)
	local statusWidth = w-S(84)-(nextMeters and S(62) or 0)
	draw.SimpleText(N.Truncate(arrived and "Destination atteinte" or instruction, "LDN.Small", statusWidth), "LDN.Small",
		tx, y+S(33), accent)
	if nextMeters then
		draw.SimpleText(nextMeters .. " m", "LDN.Subhead", x+w-pad, y+S(33), C.text, TEXT_ALIGN_RIGHT)
		local label = transfer and "Jusqu’à l’ascenseur" or "Trajet restant"
		draw.SimpleText(label .. " · " .. remainingMeters .. " m", "LDN.Caption", tx, y+S(50), C.muted)
	end
end)

net.Receive(channel, function()
	local message = net.ReadString()
	local size = net.ReadUInt(16)
	local data = I.NetUnpack(net.ReadData(size), size)
	agents, agentsById, agentRoster = {}, {}, {}
	local securityView = IsValid(page) and page._securityMap
	if securityView and data.agents and LocalPlayer():Alive() and I.IsSquadEligible(LocalPlayer()) then
		agentsUntil = RealTime() + 9
		agents = data.agents
		table.sort(agents, function(a, b)
			if a.unit ~= b.unit then return a.unit < b.unit end
			if a.name ~= b.name then return a.name < b.name end
			return a.uid < b.uid
		end)
		for _, agent in ipairs(agents) do
			agent.pos = Vector(agent.x, agent.y, agent.z)
			agentsById[agent.uid] = agent
			agentRoster[#agentRoster + 1] = {agent.uid, agent.name, agent.squad, agent.unit}
		end
	end
	squads = securityView and data.squads or {}
	liftLinks = data.links or {}
	liftDraft = data.liftDraft
	if istable(data.points) then
		points, byId = {}, {}
		pointsVersion = data.pointsVersion
		local names = {}
		for _, point in ipairs(data.points) do
			point.id = tonumber(point.id)
			local name = string.lower(point.name)
			if not byId[point.id] and not names[name] then
				point.pos = Vector(tonumber(point.x), tonumber(point.y), tonumber(point.z))
				points[#points + 1] = point
				byId[point.id], names[name] = point, true
			end
		end
	elseif not pointsVersion or data.pointsVersion ~= pointsVersion then
		-- Une réponse non exploitable impose une liste complète au prochain passage.
		points, byId, pointsVersion = {}, {}, nil
	end
	if target then
		local updated = byId[target.id]
		if not updated then stop()
		elseif updated.name ~= target.name or updated.pos ~= target.pos then guide(updated) end
	end
	if message ~= "" then
		busyUntil = nil
		N.Toast(message)
	end
	if IsValid(page) then page.Refresh() end
	if IsValid(mapToolFrame) then mapToolFrame.RefreshLift() end
end)

-- Vérifie que le joueur peut utiliser le SWEP équipé.
-- @param weapon Weapon  @return boolean
local function canUseMapTool(weapon)
	local ply = LocalPlayer()
	return IsValid(weapon) and I.CanManageMapLocations(ply) and ply:Alive()
		and ply:GetActiveWeapon() == weapon and I.IsModuleEnabled("map")
end

-- Envoie une action du SWEP par le même canal que le panneau A.R.O.S.
-- @param weapon Weapon  @param op string  @param name string?  @param palette string?  @return boolean
local function submitMapTool(weapon, op, name, palette)
	if not canUseMapTool(weapon) or RealTime() < mapToolPendingUntil then return false end
	mapToolPendingUntil = RealTime() + 1.5
	request(op, 0, name, palette)
	return true
end

-- Valide sur le terrain le second arrêt du brouillon conservé par le serveur.
-- @param weapon Weapon
function I.FinishMapToolLift(weapon)
	if IsValid(mapToolMap) or IsValid(mapToolFrame) then return end
	submitMapTool(weapon, "lift_b")
end

-- Ouvre le formulaire de création à la position du joueur.
-- @param weapon Weapon
function I.OpenMapTool(weapon)
	local ui = _G.LDUI
	if not ui or not canUseMapTool(weapon) or IsValid(mapToolFrame) or IsValid(mapToolMap)
		or RealTime() < mapToolPendingUntil then return end

	local frame = ui.Frame({title = "Cartographie A.R.O.S.", overline = "Position actuelle",
		minW = 420, maxW = 420, minH = 304, maxH = 304, footerH = 0, menuIdle = false})
	mapToolFrame = frame
	local content = frame._content
	local scale = ui.S
	local name = ui.Input(content, "Nom du lieu ou de l’ascenseur")
	name:Dock(TOP)
	name:SetTall(scale(38))
	name.Entry:SetMaximumCharCount(64)
	name.Entry:RequestFocus()
	local picker = palettePicker(ui, content)
	picker:DockMargin(0, scale(8), 0, 0)
	picker:SetTall(scale(38))

	local function action(label, op, maxLength)
		local button = ui.Button(content, label, "secondary", function(btn)
			local actionOp = op == "lift_a" and liftDraft and "lift_b" or op
			local value
			if maxLength and actionOp ~= "lift_b" then
				value = string.Trim(name.Entry:GetValue())
				if #value == 0 or #value > maxLength or value:find("%c") then
					N.Toast("Saisissez un nom valide de 1 à " .. maxLength .. " octets.", "warn")
					return
				end
			end
			local palette = actionOp == "create_palette" and picker._palette or nil
			if submitMapTool(weapon, actionOp, value, palette) then
				btn:SetEnabled(false)
				frame:Close()
			end
		end)
		button:Dock(TOP)
		button:DockMargin(0, scale(8), 0, 0)
		button:SetTall(scale(38))
		return button
	end
	local place = action("Enregistrer le lieu", "create_palette", 64)
	local liftStop = action("Enregistrer le premier arrêt", "lift_a", 60)
	local cancel = action("Annuler cet ascenseur", "lift_cancel")
	name.Entry.OnEnter = function() place:DoClick() end
	frame.RefreshLift = function()
		liftStop._label = liftDraft and "Enregistrer le second arrêt" or "Enregistrer le premier arrêt"
		cancel:SetVisible(liftDraft ~= nil)
	end
	frame.RefreshLift()

	local think = frame.Think
	frame.Think = function(self)
		if not canUseMapTool(weapon) then self:Remove() return end
		if think then think(self) end
	end
	request("read")
end

-- Construit le plan, son répertoire et les outils accessibles à l'utilisateur.
local function buildMap(host, editing, securityView)
	agents, agentsById, agentRoster, squads = {}, {}, {}, {}
	page = N.Page(host, {noScroll = true})
	local view = page
	view._securityMap = securityView
	local header = N.PageHeader(view, editing and "Lieux et ascenseurs A.R.O.S." or "Carte du site",
		"Glisser pour déplacer · clic droit pour pivoter · molette pour zoomer")
	local ply = LocalPlayer()
	local editor = DynamicMinimap and DynamicMinimap.Editor
	if not editing and editor and editor.RequestOpen then
		I.CanEditMap(ply, function(allowed)
			if not allowed or not IsValid(header) then return end
			local edit = N.Button(header, "Éditer la carte", "secondary", function()
				if editor.IsOpen() then
					I.Close()
					return
				end
				-- Garde la tablette ouverte tant que l’éditeur n’est pas prêt.
				hook.Add("DynamicMinimapEditorOpened", view, function()
					hook.Remove("DynamicMinimapEditorOpened", view)
					I.Close()
				end)
				editor.RequestOpen()
			end)
			edit:Dock(RIGHT)
			edit:DockMargin(0, 0, 0, S(24))
			edit:SetWide(S(144))
			edit._font = "LDN.Small"
		end)
	end
	local center = ply:GetPos()
	local distance = 1360
	local angles = Angle(55, 38, 0)
	local selected
	local startGuide, endGuide
	if not editing then
		local controls = N.Card(view)
		controls:Dock(BOTTOM)
		controls:DockMargin(0, N.Pad("gap"), 0, 0)
		controls:DockPadding(S(14), S(10), S(10), S(10))
		controls:SetTall(S(64))

		endGuide = N.Button(controls, "Arrêter", "ghost", stop)
		endGuide:Dock(RIGHT)
		endGuide:SetWide(S(86))
		startGuide = N.Button(controls, "Démarrer", "primary", function()
			local point = byId[selected] or target
			if point then
				if target and point.id == target.id then recalculate() else guide(point) end
				center:Set(LocalPlayer():GetPos())
			end
		end)
		startGuide:Dock(RIGHT)
		startGuide:DockMargin(S(8), 0, S(8), 0)
		startGuide:SetWide(S(126))
		startGuide._font = "LDN.Small"

		local summary = vgui.Create("DPanel", controls)
		summary:Dock(FILL)
		summary.Paint = function(_, w)
			local point = byId[selected] or target
			local title = point and point.name or "Guidage"
			local status = "Sélectionne un lieu sur la carte ou dans la liste."
			if target and point.id == target.id then
				status = instruction or "Calcul de l’itinéraire…"
				if nextMeters then status = status .. " · " .. nextMeters .. " m" end
			elseif point then
				status = target and ("Trajet actif vers " .. target.name) or "Destination sélectionnée"
			end
			draw.SimpleText(N.Truncate(title, "LDN.Subhead", w), "LDN.Subhead", 0, S(2), C.text)
			draw.SimpleText(N.Truncate(status, "LDN.Small", w), "LDN.Small", 0, S(24), C.muted)
		end
	end
	local tools = vgui.Create("DScrollPanel", view)
	tools:Dock(RIGHT)
	tools:SetWide(S(230))
	tools:DockMargin(N.Pad("gap"), 0, 0, 0)
	N.StyleScroll(tools)
	local function button(parent, label, callback)
		local b = N.Button(parent, label, "secondary", callback)
		b:Dock(TOP)
		b:SetTall(S(34))
		b:DockMargin(0, 0, 0, S(3))
		b._font = "LDN.Small"
		return b
	end
	local focus
	button(tools, "Centrer sur ma position", function() focus(nil) end)
	local search = N.Input(tools, "Rechercher un lieu…")
	search:Dock(TOP)
	search:SetTall(S(36))
	search.Entry:SetUpdateOnType(true)
	local category = "all"
	local categoryFilter
	local function setCategory(key)
		category = key
		categoryFilter._label = key == "all" and "Toutes les catégories" or "Catégorie · " .. I.MapPointPalette[key].label
	end
	categoryFilter = button(tools, "Toutes les catégories", function(btn)
		openPaletteMenu(btn, category, function(key)
			setCategory(key)
			view.Refresh()
		end, true)
	end)
	categoryFilter:DockMargin(0, S(4), 0, S(4))
	local list = vgui.Create("DScrollPanel", tools)
	list:Dock(TOP)
	list:SetTall(S(176))
	N.StyleScroll(list)
	local visiblePoints, pointRows = {}, {}
	focus = function(point, revealInList)
		if point and not pointRows[point.id] then
			setCategory("all")
			search.Entry:SetText("")
		end
		selected = point and point.id
		center:Set(point and point.pos or LocalPlayer():GetPos())
		view.Refresh()
		local row = pointRows[selected]
		if revealInList and IsValid(row) then list:ScrollToChild(row) end
	end
	search.Entry.OnEnter = function() if visiblePoints[1] then focus(visiblePoints[1], true) end end
	local actions = vgui.Create("DPanel", tools)
	actions:Dock(TOP)
	actions.Paint = function() end
	local entry, create, liftName, liftSave, liftCancel
	if editing then
		N.Section(tools, "Ajouter un ascenseur")
		liftName = N.Input(tools, "Nom de l’ascenseur")
		liftName:Dock(TOP)
		liftName:SetTall(S(36))
		liftName.Entry:SetMaximumCharCount(60)
		liftSave = button(tools, "Enregistrer le premier arrêt", function(b)
			if RealTime() < linkingUntil then return end
			local name = string.Trim(liftName.Entry:GetValue())
			if not liftDraft and (#name == 0 or #name > 60) then
				N.Toast("Saisissez un nom d’ascenseur valide.")
				return
			end
			linkingUntil = RealTime() + 1.5
			b:SetEnabled(false)
			request(liftDraft and "lift_b" or "lift_a", 0, not liftDraft and name or nil)
		end)
		liftCancel = button(tools, "Annuler cet ascenseur", function() request("lift_cancel") end)
		N.Section(tools, "Configuration des lieux")
		entry = N.Input(tools, "Nom du lieu")
		entry:Dock(TOP)
		entry:SetTall(S(36))
		entry.Entry:SetMaximumCharCount(64)
		local picker = palettePicker(N, tools)
		picker:SetTall(S(34))
		picker:DockMargin(0, S(3), 0, S(3))
		picker._font = "LDN.Small"
		create = button(tools, "Ajouter à ma position", function(b)
			if busyUntil and busyUntil > RealTime() then return end
			local name = string.Trim(entry.Entry:GetValue())
			if #name < 1 or #name > 64 then N.Toast("Saisissez un nom de 1 à 64 octets.") return end
			busyUntil = RealTime() + 1.5
			b:SetEnabled(false)
			request("create_palette", 0, name, picker._palette)
		end)
	end
	local lastState, lastListState
	local previousDraft
	view.Refresh = function()
		local query = N.Upper(string.Trim(search.Entry:GetValue()))
		local listState = util.TableToJSON({points, query, category})
		local listChanged = listState ~= lastListState
		if listChanged then
			lastListState = listState
			visiblePoints, pointRows = {}, {}
			list:Clear()
			for _, point in ipairs(points) do
				local key = I.MapPointPalette[point.palette] and point.palette or "default"
				if (category == "all" or category == key) and (query == "" or N.Upper(point.name):find(query, 1, true)) then
					visiblePoints[#visiblePoints + 1] = point
					local preset = I.MapPointPalette[key]
					local row = N.ListRow(list, N.Truncate(point.name, "LDN.Body", S(168)), preset.label,
						function() focus(point) end)
					row:Dock(TOP)
					row:SetTall(S(42))
					row:SetTooltip(point.name)
					row.PaintOver = function(_, w, h)
						draw.RoundedBox(S(2), w - S(22), (h - S(10)) * 0.5, S(10), S(10), preset.color or C.tealBright)
					end
					pointRows[point.id] = row
				end
			end
			if #visiblePoints == 0 then
				N.Section(list, #points == 0 and "Aucun lieu enregistré" or "Aucun lieu trouvé")
			end
		end
		if not pointRows[selected] then selected = nil end
		for id, row in pairs(pointRows) do row._selected = selected == id end
		if IsValid(startGuide) then
			startGuide:SetEnabled(selected ~= nil or target ~= nil)
			endGuide:SetVisible(target ~= nil)
			if target then
				startGuide._label = selected and selected ~= target.id and "Changer de trajet" or "Recalculer"
			else
				startGuide._label = "Démarrer"
			end
		end
		if IsValid(liftSave) then
			if liftDraft then liftName.Entry:SetText(liftDraft) end
			if previousDraft and not liftDraft then liftName.Entry:SetText("") end
			previousDraft = liftDraft
			liftName.Entry:SetEditable(not liftDraft)
			liftSave._label = liftDraft and "Enregistrer le second arrêt" or "Enregistrer le premier arrêt"
			liftCancel:SetVisible(liftDraft ~= nil)
		end
		local state = util.TableToJSON({squads, selected or 0, target and target.id or 0, I.CanManageSquads(LocalPlayer()), agentRoster, liftLinks})
		if state == lastState and not listChanged then return end
		lastState = state
		actions:Clear()
		local point = byId[selected]
		local unitId
		if securityView and #agents > 0 then N.Section(actions, "Agents sur le terrain") end
		for _, agent in ipairs(securityView and agents or {}) do
			if unitId ~= agent.squad then
				unitId = agent.squad
				local heading = N.Section(actions, agent.unit)
				heading.PaintOver = function(_, w, h)
					surface.SetDrawColor(squadColor(agent.squad))
					surface.DrawRect(w-S(12), h/2-S(4), S(8), S(8))
				end
			end
			local uid = agent.uid
			local b = button(actions, agent.name, function()
				local current = agentsById[uid]
				if current then
					center:Set(current.pos)
					selected = nil
					view.Refresh()
				end
			end)
			b:SetTooltip("Centrer sur " .. agent.name .. " · " .. agent.unit)
		end
		if securityView and #squads > 0 then N.Section(actions, "Ralliements d’escouade") end
		for _, squad in ipairs(securityView and squads or {}) do
			local rally = byId[squad.point]
			N.Section(actions, squad.name)
			if rally then button(actions, "Ralliement · " .. rally.name, function() focus(rally, true) end) end
			if I.CanManageSquads(LocalPlayer()) then
				if point and point ~= rally then
					button(actions, "Rallier le lieu sélectionné", function() request("rally", point.id, squad.id) end)
				end
				if rally then button(actions, "Lever le ralliement", function() request("rally", 0, squad.id) end) end
			end
		end
		if point and IsValid(entry) then
			local listed = {}
			for _, pair in ipairs(liftLinks) do
				local other = pair[1] == point.id and pair[2] or (pair[2] == point.id and pair[1])
				local arrival = byId[other]
				if arrival and not listed[other] then
					listed[other] = true
					local b = button(actions, "Retirer → " .. arrival.name, function(btn)
						btn._label = "Confirmer le retrait"
						btn.DoClick = function() request("unlink", point.id, arrival.id) end
					end)
					b:SetTooltip("Supprimer la liaison de " .. point.name .. " vers " .. arrival.name)
					local label = N.Truncate("Supprimer l’ascenseur → " .. arrival.name, "LDN.Small", S(212))
					local remove = button(actions, label, function(btn)
						btn._label = "Confirmer les deux paliers"
						btn.DoClick = function()
							btn:SetEnabled(false)
							request("delete_lift", point.id, arrival.id)
							timer.Simple(1.5, function() if IsValid(btn) then btn:SetEnabled(true) end end)
						end
					end)
					remove:SetTooltip("Supprimer l’ascenseur et ses deux paliers : " .. point.name .. " et " .. arrival.name)
				end
			end
			N.Section(actions, "Modifier le lieu")
			local picker = palettePicker(N, actions, point.palette, function(palette)
				if palette ~= (point.palette or "default") then request("palette", point.id, palette) end
			end)
			picker:SetTall(S(34))
			picker:DockMargin(0, 0, 0, S(3))
			picker._font = "LDN.Small"
			button(actions, "Renommer avec le nom saisi", function() request("rename", point.id, entry.Entry:GetValue()) end)
			button(actions, "Déplacer à ma position", function() request("move", point.id) end)
			button(actions, "Supprimer ce lieu", function(b)
				b._label = "Confirmer la suppression"
				b.DoClick = function() request("delete", point.id) b:SetEnabled(false) end
			end)
		end
		actions:InvalidateLayout(true)
		actions:SizeToChildren(false, true)
	end
	search.Entry.OnValueChange = function() view.Refresh() end
	local canvas = vgui.Create("DPanel", view)
	canvas:Dock(FILL)
	canvas:SetCursor("sizeall")
	local dragX, dragY, moved, dragButton, camera
	local function screenPos(pos)
		if camera then return I.MapProject(camera, pos) end
	end
	-- Cherche le point d’intérêt visible le plus proche du curseur.
	-- @param x number  @param y number  @return table|nil
	local function pointAt(x, y)
		local best, radius = nil, S(16)^2
		for _, point in ipairs(visiblePoints) do
			if math.abs(point.pos.z - center.z) < 80 then
				local px, py = screenPos(point.pos)
				if px then
					local dist = (px - x)^2 + (py - y)^2
					if dist <= radius then best, radius = point, dist end
				end
			end
		end
		return best
	end
	canvas.OnMouseWheeled = function(_, delta)
		distance = math.Clamp(distance * 1.24^-delta, 340, 4200)
		return true
	end
	canvas.OnMousePressed = function(self, key)
		if key ~= MOUSE_LEFT and key ~= MOUSE_RIGHT then return end
		dragButton = key
		dragX, dragY = self:CursorPos()
		moved = 0
		self:MouseCapture(true)
	end
	canvas.OnCursorMoved = function(_, x, y)
		if not dragX then return end
		local dx, dy = x-dragX, y-dragY
		if dragButton == MOUSE_RIGHT then
			angles.y = math.NormalizeAngle(angles.y - dx*0.35)
			angles.p = math.Clamp(angles.p + dy*0.25, 42, 78)
		else
			local ground = Angle(0, angles.y, 0)
			local scale = distance / math.max(canvas:GetTall()*0.94, 1)
			center:Add((ground:Right()*-dx + ground:Forward()*dy/math.sin(math.rad(angles.p))) * scale)
		end
		moved = moved + math.abs(dx) + math.abs(dy)
		dragX, dragY = x, y
	end
	canvas.OnMouseReleased = function(self, key)
		if not dragX or key ~= dragButton then return end
		self:MouseCapture(false)
		dragX = nil
		if moved > 5 or key ~= MOUSE_LEFT then return end
		local point = pointAt(self:CursorPos())
		if point then focus(point, true) end
	end
	canvas.Paint = function(self, w, h)
		surface.SetDrawColor(C.inset)
		surface.DrawRect(0, 0, w, h)
		if w < 1 or h < 1 then return end
		local loading, hasGeometry, rendererStatus
		camera, loading, hasGeometry, rendererStatus = I.DrawMapVolume(center, angles, distance, w, h)
		if rendererStatus then
			draw.SimpleTextOutlined(rendererStatus, "LDN.Small", S(8), S(8), C.text,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, C.inset)
		end
		if route then
			surface.SetDrawColor(C.tealBright)
			for i = step, #route do
				local a, b = route[i-1], route[i]
				if i == step then a = LocalPlayer():GetPos() end
				if math.abs(a.z-center.z) < 80 and math.abs(b.z-center.z) < 80 then
					local x1, y1 = screenPos(a)
					local x2, y2 = screenPos(b)
					if x1 and x2 then surface.DrawLine(x1, y1, x2, y2) end
				end
			end
		end
		for _, point in ipairs(visiblePoints) do
			if math.abs(point.pos.z-center.z) < 80 then
				local x, y = screenPos(point.pos)
				if x then
					local active = point.id == selected
					local radius, border = S(active and 7 or 5), S(2)
					local preset = I.MapPointPalette[point.palette]
					surface.SetDrawColor(C.inset)
					surface.DrawRect(x - radius - border, y - radius - border, (radius + border) * 2, (radius + border) * 2)
					if active then
						surface.SetDrawColor(C.warn)
						surface.DrawRect(x - radius, y - radius, radius * 2, radius * 2)
						radius = radius - border
					end
					surface.SetDrawColor(preset and preset.color or C.tealBright)
					surface.DrawRect(x - radius, y - radius, radius * 2, radius * 2)
				end
			end
		end
		local me = LocalPlayer()
		for _, agent in ipairs(agents) do
			if agent.uid ~= me:UserID() and math.abs(agent.pos.z-center.z) < 80 then
				local x, y = screenPos(agent.pos)
				if x then
					local color = squadColor(agent.squad)
					draw.RoundedBox(S(5), x-S(5), y-S(5), S(10), S(10), color)
					draw.SimpleTextOutlined(agent.name, "LDN.Small", x+S(8), y, color,
						TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, C.inset)
				end
			end
		end
		local pos = me:GetPos()
		if math.abs(pos.z-center.z) < 80 then
			local x,y = screenPos(pos)
			local own = agentsById[me:UserID()]
			if x then draw.SimpleText("● Vous","LDN.Small",x,y,own and squadColor(own.squad) or C.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER) end
		end
		local point = byId[selected]
		if not dragX and self:IsHovered() then point = pointAt(self:CursorPos()) or point end
		if point and w > S(48) and h > S(28) and math.abs(point.pos.z - center.z) < 80 then
			local x, y = screenPos(point.pos)
			if x and x >= 0 and x <= w and y >= 0 and y <= h then
				local font, padding, labelHeight = "LDN.Small", S(8), S(24)
				local label = N.Truncate(point.name, font, math.min(S(240), w - padding * 4))
				local labelWidth = surface.GetTextSize(label) + padding * 2
				local labelX = x + S(12)
				if labelX + labelWidth > w - padding then labelX = x - labelWidth - S(12) end
				labelX = math.Clamp(labelX, padding, w - labelWidth - padding)
				local labelY = math.Clamp(y - labelHeight * 0.5, 0, h - labelHeight)
				draw.RoundedBox(S(4), labelX, labelY, labelWidth, labelHeight, C.inset)
				draw.SimpleText(label, font, labelX + padding, labelY + labelHeight * 0.5,
					point.id == selected and C.warn or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
		local legend = loading and "Chargement de la géométrie…" or (not hasGeometry and "Aucune surface dans cette vue" or "")
		draw.SimpleText(legend,"LDN.Small",S(8),h-S(8),C.muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
	end
	local nextRead = 0
	view.Think = function()
		if IsValid(liftSave) then liftSave:SetEnabled(RealTime() >= linkingUntil) end
		if #agents > 0 and (RealTime() >= agentsUntil or not LocalPlayer():Alive() or not I.IsSquadEligible(LocalPlayer())) then
			agents, agentsById, agentRoster = {}, {}, {}
			view.Refresh()
		end
		if IsValid(create) then create:SetEnabled(not busyUntil or RealTime() >= busyUntil) end
		if RealTime() < nextRead then return end
		nextRead = RealTime() + 4
		request(securityView and "read_security" or "read")
	end
	view.Refresh()
end

-- Page de consultation ouverte depuis la tablette.
function I.BuildMapTab(host, securityView)
	buildMap(host, false, securityView)
end

-- Ouvre la carte de gestion depuis le SWEP équipé.
-- @param weapon Weapon
function I.OpenMapToolMap(weapon)
	if not canUseMapTool(weapon) or IsValid(mapToolMap) then return end
	if IsValid(mapToolFrame) then mapToolFrame:Remove() end
	I.Close()
	local frame = N.Tablet({title = "Cartographie", record = false})
	mapToolMap = frame
	local think = frame.Think
	frame.Think = function(self)
		if not canUseMapTool(weapon) then self:Remove() return end
		if think then think(self) end
	end
	buildMap(frame._content, true)
end

local azertyCameraKeys = {
	[KEY_W] = KEY_Z,
	[KEY_A] = KEY_Q,
	[KEY_S] = KEY_S,
	[KEY_D] = KEY_D,
	[KEY_Q] = KEY_A,
	[KEY_E] = KEY_E,
}

-- Adapte la caméra et son aide sans réassigner les touches du joueur.
-- @param editor table  @param keycaps table
local function useAzertyCamera(editor, keycaps)
	local updateCamera = editor.UpdateCamera
	if updateCamera and updateCamera ~= I._azertyCameraUpdate then
		-- Seule la mise à jour de la caméra utilise cette table d’entrées.
		local cameraInput = setmetatable({IsKeyDown = function(key)
			local mapped = azertyCameraKeys[key]
			if mapped then return not input.IsControlDown() and input.IsKeyDown(mapped) end
			return input.IsKeyDown(key)
		end}, {__index = input})
		setfenv(updateCamera, setmetatable({input = cameraInput}, {__index = getfenv(updateCamera)}))
		I._azertyCameraUpdate = updateCamera
	end

	local groupWidth = keycaps and keycaps.GroupWidth
	if groupWidth and groupWidth ~= I._azertyHintWidth then
		keycaps.GroupWidth = function(group)
			local keys = group.keys
			-- Le dessin reprend le même groupe après le calcul de sa largeur.
			if group.text == "move" and #keys == 4 and keys[1] == "W" and keys[2] == "A"
				and keys[3] == "S" and keys[4] == "D" then
				keys[1], keys[2] = "Z", "Q"
			end
			return groupWidth(group)
		end
		I._azertyHintWidth = keycaps.GroupWidth
	end
end

-- L'éditeur Workshop garde son panneau privé. Récupère le panneau créé par son constructeur.
local function attachMapEditor()
	local minimap = _G.DynamicMinimap
	local editor = minimap and minimap.Editor
	if not editor then return end
	useAzertyCamera(editor, minimap.Keycaps)
	if not editor.CreateUI or editor.CreateUI == I._mapEditorConstructor then return end
	local create = editor.CreateUI
	I._mapEditorConstructor = function(...)
		local existing = {}
		local world = vgui.GetWorldPanel()
		for _, panel in ipairs(world:GetChildren()) do existing[panel] = true end
		create(...)
		if not I.CanManageMapLocations(LocalPlayer()) then return end
		for _, frame in ipairs(world:GetChildren()) do
			if not existing[frame] and frame:GetWide() == ScrW() and frame:GetTall() == ScrH() then
				local width, height = S(220), S(36)
				local open = N.Button(frame, "Lieux et ascenseurs A.R.O.S.", "primary", function()
					I.Close()
					local overlay = vgui.Create("EditablePanel", frame)
					overlay:Dock(FILL)
					overlay:SetZPos(101)
					overlay.Paint = function(_, w, h) draw.RoundedBox(0, 0, 0, w, h, C.screen) end
					overlay:MakePopup()
					local back = N.Button(overlay, "Retour à l’éditeur", "secondary", function() overlay:Remove() end)
					back:Dock(TOP)
					back:SetTall(S(40))
					buildMap(overlay, true)
				end)
				open:SetSize(width, height)
				open:SetPos((frame:GetWide()-width)/2, frame:GetTall()-S(90))
				open:SetZPos(100)
				return
			end
		end
	end
	editor.CreateUI = I._mapEditorConstructor
end

attachMapEditor()
hook.Add("InitPostEntity", "LD_Intranet.AttachMapEditor", attachMapEditor)
hook.Add("OnReloaded", "LD_Intranet.AttachMapEditor", attachMapEditor)

