-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/marnal_aa_fixe/cl_service.lua
local channel = "MRP_AAFixe_Service"
local function send(number)
	net.Start(channel)
	net.WriteUInt(number, 32)
	net.SendToServer()
end

-- Appelé par le terminal, le serveur revalide l'habilitation et la proximité.
function MarnalFixedAA.AddServiceButton(tab, S)
	if not MarnalFixedAA.Economy or not GetGlobalBool("MRP_AAFixeReady", false) then return end
	local button = MRPUI.LayoutButton(tab)
	button:Dock(TOP)
	button:SetTall(S(40))
	button:SetText("FORTIFICATIONS  ·  DÉFENSE ANTIAÉRIENNE")
	button.DoClick = function() send(0) end
end

net.Receive(channel, function()
	local key = net.ReadUInt(32)
	local site, side, status = net.ReadString(), net.ReadString(), net.ReadString()
	local level, ammo, hp = net.ReadUInt(4), net.ReadUInt(4), net.ReadUInt(10)
	local weekly, due, cost, nextWeekly = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(32)
	local function money(n)
		return ParadoxMRP.FormatMoney(n, side)
	end

	local t = MarnalFixedAA.Levels[level]
	local body = status .. "  ·  Niveau " .. level .. "/7  ·  Boîtier " .. hp .. "/250"
	if t then body = body .. "\nCharges " .. ammo .. "/" .. t.count .. "  ·  Entretien " .. money(weekly) .. "/sem. le " .. os.date("%d/%m/%Y", due) end
	if key == 0 then return Derma_Message(body, site .. " · Défense AA", "Fermer") end
	MRPUI.Confirm(site .. " · Niveau " .. (level + 1), body .. "\nDébiter la faction de " .. money(cost) .. " ? Entretien " .. money(nextWeekly) .. "/sem.", function() send(key) end)
end)

