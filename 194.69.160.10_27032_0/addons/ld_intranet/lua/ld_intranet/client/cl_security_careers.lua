-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/client/cl_security_careers.lua
local I = LD_Intranet
local LDNet = _G.LDNet
local channel = I.NET_SECURITY_CAREERS
local S, Pad, C = LDNet.S, LDNet.Pad, LDNet.C
local pending = {}
local requestID = 0
local nextChange = 0

-- Envoie une consultation (grade 0) ou une modification, puis attend la réponse.
local function request(grade, add, steamID64, callback)
	local changing = grade > 0
	local key = changing and "change" or "view"
	requestID = (requestID + 1) % 65536
	local id = requestID
	pending[key] = { id = id, callback = callback }
	if changing then nextChange = RealTime() + 1.1 end

	net.Start(channel)
	net.WriteUInt(id, 16)
	net.WriteUInt(grade, 3)
	if changing then
		net.WriteBool(add)
		net.WriteString(steamID64)
	end
	net.SendToServer()

	timer.Simple(2.5, function()
		if not pending[key] or pending[key].id ~= id then return end
		pending[key] = nil
		callback(false, "Le serveur n’a pas répondu.")
	end)
end

net.Receive(channel, function()
	local id = net.ReadUInt(16)
	local ok, message = net.ReadBool(), net.ReadString()
	local actions = {}
	for grade = 1, #I.SecurityCareerGrades do
		actions[grade] = { add = net.ReadBool(), remove = net.ReadBool() }
	end
	for key, req in pairs(pending) do
		if req.id == id then
			pending[key] = nil
			req.callback(ok, message, actions)
			return
		end
	end
end)

-- Construit l’onglet Carrières dans le panneau hôte de la tablette (Panel).
function I.BuildSecurityCareersTab(host)
	local page = LDNet.Page(host, {
		title = "Gestion des carrières",
		subtitle = "Accès individuels aux grades de la Sécurité",
	})
	LDNet.Section(page, "MEMBRE DU PERSONNEL")
	local field = LDNet.Input(LDNet.Row(page, 44), "Nom d’un joueur connecté ou SteamID64")
	field:Dock(FILL)

	local suggestions = vgui.Create("DPanel", page)
	suggestions:Dock(TOP)
	suggestions:SetTall(0)
	suggestions.Paint = function() end
	field.Entry:SetUpdateOnType(true)
	field.Entry.OnValueChange = function(entry, value)
		suggestions:Clear()
		suggestions:SetTall(0)
		local query = string.Trim(value):lower()
		if #query < 2 or query:match("^%d+$") then return end

		local count = 0
		for _, target in ipairs(player.GetHumans()) do
			local name, steamID64 = target:Nick(), target:SteamID64()
			if steamID64 and #steamID64 == 17 and name:lower():find(query, 1, true) then
				local row = LDNet.ListRow(suggestions, name, steamID64, function()
					entry:SetText(steamID64)
					entry:SetCaretPos(#steamID64)
					suggestions:Clear()
					suggestions:SetTall(0)
				end, {})
				row:Dock(TOP)
				row:SetTall(S(44))
				count = count + 1
				if count == 5 then break end
			end
		end
		suggestions:SetTall(S(count * 44))
	end

	LDNet.Section(page, "GRADES GÉRABLES")
	local list = vgui.Create("DPanel", page)
	list:Dock(TOP)
	list.Paint = function() end
	local buttons = {}

	-- Demande une confirmation pour le grade (number) et l’accès sélectionnés.
	local function confirmChange(grade, add)
		local steamID64 = string.Trim(field.Entry:GetValue())
		if #steamID64 ~= 17 or not steamID64:match("^%d+$") then
			LDNet.Toast("Sélectionnez un joueur ou saisissez son SteamID64.", "err")
			return
		end
		local title = add and "Attribuer l’accès" or "Retirer l’accès"
		LDNet.Confirm(host, title, I.SecurityCareerGrades[grade].label .. "\nCompte Steam " .. steamID64, function()
			if pending.change or RealTime() < nextChange then
				LDNet.Toast("Patientez avant de modifier un autre accès.", "err")
				return
			end
			for _, button in ipairs(buttons) do button:SetEnabled(false) end
			request(grade, add, steamID64, function(ok, message)
				for _, button in ipairs(buttons) do
					if IsValid(button) then button:SetEnabled(true) end
				end
				LDNet.Toast(message, ok and "ok" or "err")
			end)
		end, nil, add and "Attribuer" or "Retirer")
	end

	-- Affiche les permissions renvoyées par le serveur ou l’état de chargement.
	local function showActions(actions, message)
		if not IsValid(list) then return end
		list:Clear()
		local height = 0
		for grade, entry in ipairs(I.SecurityCareerGrades) do
			local access = actions and actions[grade]
			if access and (access.add or access.remove) then
				local card = LDNet.Card(list)
				card:Dock(TOP)
				card:DockMargin(0, 0, 0, Pad("tight"))
				card:SetTall(S(54))
				card.PaintOver = function(_, _, h)
					draw.SimpleText(entry.label, "LDN.Body", S(14), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				for _, add in ipairs({ false, true }) do
					if (add and access.add) or (not add and access.remove) then
						local button = LDNet.Button(card, add and "Attribuer" or "Retirer", add and "primary" or "secondary", function()
							confirmChange(grade, add)
						end)
						button:Dock(RIGHT)
						button:DockMargin(0, S(8), S(8), S(8))
						button:SetWide(S(106))
						buttons[#buttons + 1] = button
					end
				end
				height = height + S(54) + Pad("tight")
			end
		end
		if height == 0 then
			local empty = LDNet.Row(list, 32)
			empty.Paint = function(_, _, h)
				draw.SimpleText(message or "Aucun grade accessible avec vos permissions.", "LDN.Body",
					0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			height = S(32)
		end
		list:SetTall(height)
	end

	showActions(nil, "Chargement des permissions…")
	request(0, false, nil, function(ok, message, actions)
		if ok then
			showActions(actions)
		else
			showActions(nil, message)
		end
	end)
end

