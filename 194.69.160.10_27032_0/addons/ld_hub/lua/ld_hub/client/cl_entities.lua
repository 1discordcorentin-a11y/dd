-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_entities.lua
-- LD Hub : catalogue DarkRP des entites achetables pour le metier courant.
if not CLIENT then return end

local LDUI = rawget(_G, "LDUI")
if not LDUI then return end

local S = LDUI.S
local C = LDUI.C

local hiddenEntities = {
	medic_armorkit_25 = true,
	medic_armorkit_50 = true,
	medic_healthkit_25 = true,
	medic_healthkit_50 = true,
}

-- Retourne les entites visibles (Player -> table), dans l'ordre des categories DarkRP.
local function getCatalogue(ply)
	local items = {}
	if not IsValid(ply) or not DarkRP or not DarkRP.getCategories then return items end
	for _, category in ipairs(DarkRP.getCategories().entities or {}) do
		if not category.canSee or category.canSee(ply) then
			for _, item in ipairs(category.members or {}) do
				if not hiddenEntities[item.ent]
					and isstring(item.cmd) and item.cmd ~= ""
					and (not istable(item.allowed) or table.HasValue(item.allowed, ply:Team()))
					and (not item.customCheck or item.customCheck(ply)) then
					items[#items + 1] = { item = item, category = category.name }
				end
			end
		end
	end
	return items
end

-- Calcule le prix et le blocage indicatifs (Player, table -> number, string|nil).
-- DarkRP refait toutes les validations sur le serveur lors de l'achat.
local function purchaseState(ply, item)
	local canBuy, _, message, price = hook.Call("canBuyCustomEntity", nil, ply, item)
	local cost = price or (item.getPrice and item.getPrice(ply, item.price)) or item.price
	cost = tonumber(cost) or 0
	if not item.allowPurchaseWhileDead and not ply:Alive() then return cost, "Vous devez être en vie." end
	if ply.isArrested and ply:isArrested() then return cost, "Achat indisponible en détention." end
	if canBuy == false then return cost, isstring(message) and message or "Achat indisponible." end
	if ply.canAfford and not ply:canAfford(cost) then return cost, "Fonds insuffisants." end
	return cost
end

-- Construit la page d'achat (Panel -> Panel), sans nouvelle fenetre ni blur.
function LD_Hub.BuildEntities(parent)
	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function() end
	root:DockPadding(S(16), S(12), S(16), S(12))

	local title = vgui.Create("DLabel", root)
	title:Dock(TOP)
	title:SetTall(S(32))
	title:SetFont("LD.Headline")
	title:SetTextColor(C.text)
	title:SetText("Entités du métier")

	local subtitle = vgui.Create("DLabel", root)
	subtitle:Dock(TOP)
	subtitle:SetTall(S(44))
	subtitle:SetWrap(true)
	subtitle:SetFont("LD.Body")
	subtitle:SetTextColor(C.muted)
	subtitle:SetText("Achetez le matériel autorisé pour votre métier. Visez un emplacement libre avant l'achat.")
	subtitle:DockMargin(0, 0, 0, S(12))

	local scroll = vgui.Create("DScrollPanel", root)
	scroll:Dock(FILL)
	LDUI.StyleScroll(scroll)
	local rows, previous = {}, {}

	-- Reconstruit uniquement quand les droits ou le catalogue changent (table -> nil).
	local function rebuild(catalogue)
		scroll:Clear()
		rows = {}
		if #catalogue == 0 then
			local empty = vgui.Create("DLabel", scroll)
			empty:Dock(TOP)
			empty:SetTall(S(72))
			empty:SetWrap(true)
			empty:SetFont("LD.Body")
			empty:SetTextColor(C.muted)
			empty:SetText("Aucune entité achetable pour votre métier actuel.")
		end
		for _, entry in ipairs(catalogue) do
			local item = entry.item
			local card = LDUI.Card(scroll)
			card:Dock(TOP)
			card:SetTall(S(116))
			card:DockMargin(0, 0, S(4), S(8))
			card:DockPadding(S(12), S(10), S(12), S(10))

			local name = vgui.Create("DLabel", card)
			name:Dock(TOP)
			name:SetTall(S(24))
			name:SetFont("LD.Subhead")
			name:SetTextColor(C.text)
			name:SetText(item.name or item.ent or item.cmd)
			name:SetTooltip(item.name or item.ent or item.cmd)

			local details = vgui.Create("DLabel", card)
			details:Dock(TOP)
			details:SetTall(S(24))
			details:SetFont("LD.Caption")
			details:SetTextColor(C.muted)
			local limit = isnumber(item.max) and (" · Limite : " .. item.max) or ""
			details:SetText((entry.category or "Entités") .. limit)

			local buy = LDUI.Button(card, "Acheter", "primary", function()
				if (LD_Hub._entityBuyUntil or 0) > RealTime() then return end
				local ply = LocalPlayer()
				if not IsValid(ply) then return end
				-- Revalide les droits au clic, meme entre deux rafraichissements.
				if istable(item.allowed) and not table.HasValue(item.allowed, ply:Team()) then return end
				if item.customCheck and not item.customCheck(ply) then return end
				local _, reason = purchaseState(ply, item)
				if reason then return end
				LD_Hub._entityBuyUntil = RealTime() + 1
				RunConsoleCommand("DarkRP", item.cmd)
			end)
			buy:Dock(TOP)
			buy:SetTall(S(34))
			buy:DockMargin(0, S(6), 0, 0)
			rows[#rows + 1] = { item = item, button = buy }
		end
	end

	-- Actualise argent/prix/droits sans recreer les boutons sous le curseur (Panel -> nil).
	root.Think = function(self)
		if (self._nextRefresh or 0) > RealTime() then return end
		self._nextRefresh = RealTime() + 0.25
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local catalogue = getCatalogue(ply)
		local changed = not self._catalogueReady or #catalogue ~= #previous
		if not changed then
			for i, entry in ipairs(catalogue) do
				if entry.item ~= previous[i].item or entry.category ~= previous[i].category then changed = true break end
			end
		end
		if changed then
			rebuild(catalogue)
			previous = catalogue
			self._catalogueReady = true
		end
		for _, row in ipairs(rows) do
			local cost, reason = purchaseState(ply, row.item)
			local waiting = (LD_Hub._entityBuyUntil or 0) > RealTime()
			row.button:SetEnabled(not reason and not waiting)
			row.button._label = (waiting and "Veuillez patienter…" or "Acheter") .. " · " .. DarkRP.formatMoney(cost)
			row.button:SetTooltip(reason or "Les limites d'achat sont vérifiées par le serveur.")
		end
	end
	root:Think()
	return root
end

